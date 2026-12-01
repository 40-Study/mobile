@Timeout(Duration(seconds: 60))
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/discussions/discussion_detail_cubit.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';

import '../../data/discussions/discussion_fixtures.dart';

class _Repository extends Mock implements DiscussionsRepository {}

void main() {
  group('DiscussionListCubit', () {
    test('should ignore pending list completion after close', () async {
      final repo = _Repository();
      final pending = Completer<ApiResult<DiscussionPage>>();
      when(repo.listPosts).thenAnswer((_) => pending.future);
      final cubit = DiscussionListCubit(repo);
      final load = cubit.load();
      await cubit.close();
      pending.complete(
        Result.success(DiscussionPage.tryParse(pageJson([postJson()]))!),
      );
      await load;
      expect(cubit.state.status, DiscussionListStatus.loading);
    });
    test(
      'should stop pagination on empty page even when total is huge',
      () async {
        final repo = _Repository();
        when(repo.listPosts).thenAnswer(
          (_) async => Result.success(
            DiscussionPage.tryParse(pageJson([postJson()], total: 1000000))!,
          ),
        );
        when(() => repo.listPosts(page: 2)).thenAnswer(
          (_) async => const Result.success(
            DiscussionPage(posts: [], total: 1000000, page: 2, pageSize: 20),
          ),
        );
        final cubit = DiscussionListCubit(repo);
        addTearDown(cubit.close);
        await cubit.load();
        await cubit.loadMore();
        await cubit.loadMore();
        expect(cubit.state.posts.single.id, postId);
        expect(cubit.state.hasMore, isFalse);
        verify(() => repo.listPosts(page: 2)).called(1);
      },
    );
  });
  group('DiscussionDetailCubit', () {
    test('should preserve loaded detail and expose refresh timeout', () async {
      final repo = _Repository();
      when(() => repo.getPost('slug')).thenAnswer(
        (_) async => Result.success(DiscussionDetail.tryParse(detailJson())!),
      );
      final cubit = DiscussionDetailCubit(repo, 'slug');
      addTearDown(cubit.close);
      await cubit.load();
      final initial = cubit.state.detail;
      when(
        () => repo.getPost('slug'),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure.timeout()));
      await cubit.refresh();
      expect(cubit.state.detail, initial);
      expect(cubit.state.status, DiscussionDetailStatus.success);
      expect(cubit.state.failure, isA<NetworkFailure>());
    });
    test('should ignore detail completion after close', () async {
      final repo = _Repository();
      final pending = Completer<ApiResult<DiscussionDetail>>();
      when(() => repo.getPost('slug')).thenAnswer((_) => pending.future);
      final cubit = DiscussionDetailCubit(repo, 'slug');
      final load = cubit.load();
      await cubit.close();
      pending.complete(
        Result.success(DiscussionDetail.tryParse(detailJson())!),
      );
      await load;
      expect(cubit.state.detail, isNull);
    });
  });
}
