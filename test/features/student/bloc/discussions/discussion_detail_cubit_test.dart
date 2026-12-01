import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/discussions/discussion_detail_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';

class _Repo extends Mock implements DiscussionsRepository {}

DiscussionDetail _detail({String? vote, int upvotes = 0}) => DiscussionDetail(
  post: DiscussionPost(
    id: 'p1',
    slug: 'slug',
    title: 'T',
    content: 'c',
    authorId: 'me',
    upvoteCount: upvotes,
    userVote: vote,
  ),
  comments: const [
    DiscussionComment(
      id: 'c1',
      content: 'x',
      replies: [DiscussionComment(id: 'r1', content: 'y')],
    ),
  ],
);

void main() {
  group('DiscussionDetailCubit', () {
    late _Repo repo;
    late DiscussionDetailCubit cubit;

    setUp(() {
      repo = _Repo();
      cubit = DiscussionDetailCubit(repo, 'slug');
    });

    tearDown(() => cubit.close());

    test('should load detail', () async {
      when(
        () => repo.getPost('slug'),
      ).thenAnswer((_) async => Result.success(_detail()));

      await cubit.load();

      expect(cubit.state.status, DiscussionDetailStatus.success);
      expect(cubit.state.detail, _detail());
    });

    test('should expose 404 failure when nothing loaded', () async {
      when(() => repo.getPost('slug')).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 404)),
      );

      await cubit.load();

      expect(cubit.state.status, DiscussionDetailStatus.failure);
      expect(cubit.state.failure, const ServerFailure(statusCode: 404));
    });

    test('should drop stale refresh response', () async {
      final old = Completer<ApiResult<DiscussionDetail>>();
      final responses = [
        () => old.future,
        () async =>
            Result<DiscussionDetail, Failure>.success(_detail(upvotes: 9)),
      ];
      var i = 0;
      when(() => repo.getPost('slug')).thenAnswer((_) => responses[i++]());

      final first = cubit.refresh();
      await cubit.refresh();
      old.complete(Result.success(_detail(upvotes: 1)));
      await first;

      expect(cubit.state.detail!.post.upvoteCount, 9);
    });

    test('should upvote once while pending and take server count', () async {
      var calls = 0;
      when(() => repo.getPost('slug')).thenAnswer(
        (_) async => Result.success(
          calls++ == 0 ? _detail() : _detail(vote: 'upvote', upvotes: 1),
        ),
      );
      await cubit.load();
      final vote = Completer<ApiResult<void>>();
      when(() => repo.upvote('p1')).thenAnswer((_) => vote.future);

      final f1 = cubit.toggleUpvote('p1');
      expect(cubit.state.votingIds, {'p1'});
      final f2 = cubit.toggleUpvote('p1');
      vote.complete(const Result.success(null));
      await Future.wait([f1, f2]);

      verify(() => repo.upvote('p1')).called(1);
      verifyNever(() => repo.removeVote(any()));
      expect(cubit.state.votingIds, isEmpty);
      expect(cubit.state.detail!.post.upvoteCount, 1);
      expect(cubit.state.detail!.post.hasUpvoted, isTrue);
    });

    test('should remove vote on reply already upvoted', () async {
      when(() => repo.getPost('slug')).thenAnswer(
        (_) async => Result.success(
          DiscussionDetail(
            post: _detail().post,
            comments: const [
              DiscussionComment(
                id: 'c1',
                content: 'x',
                replies: [
                  DiscussionComment(id: 'r1', content: 'y', userVote: 'upvote'),
                ],
              ),
            ],
          ),
        ),
      );
      when(
        () => repo.removeVote('r1'),
      ).thenAnswer((_) async => const Result.success(null));
      await cubit.load();

      await cubit.toggleUpvote('r1');

      verify(() => repo.removeVote('r1')).called(1);
    });

    test('should report vote failure and still resync', () async {
      when(
        () => repo.getPost('slug'),
      ).thenAnswer((_) async => Result.success(_detail()));
      when(() => repo.upvote('c1')).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 400)),
      );
      await cubit.load();

      await cubit.toggleUpvote('c1');

      expect(cubit.state.actionFailure, const ServerFailure(statusCode: 400));
      expect(cubit.state.actionSerial, 1);
      verify(() => repo.getPost('slug')).called(2);
    });

    test('should ignore vote for unknown id', () async {
      when(
        () => repo.getPost('slug'),
      ).thenAnswer((_) async => Result.success(_detail()));
      await cubit.load();

      await cubit.toggleUpvote('zzz');

      verifyNever(() => repo.upvote(any()));
    });

    test('should mark post deleted after deleting root post', () async {
      when(
        () => repo.getPost('slug'),
      ).thenAnswer((_) async => Result.success(_detail()));
      when(
        () => repo.delete('p1'),
      ).thenAnswer((_) async => const Result.success(null));
      await cubit.load();

      await cubit.delete('p1');

      expect(cubit.state.postDeleted, isTrue);
      expect(cubit.state.deletingIds, isEmpty);
    });

    test('should keep post and report 403 on delete', () async {
      when(
        () => repo.getPost('slug'),
      ).thenAnswer((_) async => Result.success(_detail()));
      when(() => repo.delete('p1')).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 403)),
      );
      await cubit.load();

      await cubit.delete('p1');

      expect(cubit.state.postDeleted, isFalse);
      expect(cubit.state.actionFailure, const ServerFailure(statusCode: 403));
    });

    test('should block duplicate comment and refresh on success', () async {
      when(
        () => repo.getPost('slug'),
      ).thenAnswer((_) async => Result.success(_detail()));
      await cubit.load();
      final add = Completer<ApiResult<DiscussionComment>>();
      when(
        () => repo.addComment('slug', content: 'Hay'),
      ).thenAnswer((_) => add.future);

      final f1 = cubit.addComment(' Hay ');
      final f2 = cubit.addComment('Hay');
      add.complete(
        const Result.success(DiscussionComment(id: 'c2', content: 'Hay')),
      );
      await Future.wait([f1, f2]);

      verify(() => repo.addComment('slug', content: 'Hay')).called(1);
      expect(cubit.state.commentStatus, DiscussionCommentStatus.success);
      verify(() => repo.getPost('slug')).called(2);
    });

    test('should not send blank comment', () async {
      when(
        () => repo.getPost('slug'),
      ).thenAnswer((_) async => Result.success(_detail()));
      await cubit.load();

      await cubit.addComment('   ');

      verifyNever(() => repo.addComment(any(), content: any(named: 'content')));
    });
  });
}
