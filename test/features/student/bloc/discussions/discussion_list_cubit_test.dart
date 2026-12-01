import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';

class _Repo extends Mock implements DiscussionsRepository {}

DiscussionPost _post(String id) =>
    DiscussionPost(id: id, slug: 's-$id', title: 'T $id', content: 'c');

ApiResult<DiscussionPage> _page(
  List<String> ids, {
  int total = 1,
  int page = 1,
}) => Result.success(
  DiscussionPage(
    posts: ids.map(_post).toList(),
    total: total,
    page: page,
    pageSize: 20,
  ),
);

void main() {
  group('DiscussionListCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    void stubForum(ApiResult<DiscussionPage> result, {String? category}) =>
        when(
          () => repo.listPosts(
            category: category,
            page: any(named: 'page'),
          ),
        ).thenAnswer((_) async => result);

    blocTest<DiscussionListCubit, DiscussionListState>(
      'should load first forum page',
      setUp: () => stubForum(_page(['a'], total: 1)),
      build: () => DiscussionListCubit(repo),
      act: (c) => c.load(),
      expect: () => [
        const DiscussionListState(status: DiscussionListStatus.loading),
        DiscussionListState(
          status: DiscussionListStatus.success,
          posts: [_post('a')],
          total: 1,
          page: 1,
        ),
      ],
      verify: (_) => verify(() => repo.listPosts(page: 1)).called(1),
    );

    blocTest<DiscussionListCubit, DiscussionListState>(
      'should use lesson endpoint when lessonId given',
      setUp: () => when(
        () => repo.listByLesson('l1', page: 1),
      ).thenAnswer((_) async => _page([])),
      build: () => DiscussionListCubit(repo, lessonId: 'l1'),
      act: (c) => c.load(),
      verify: (c) {
        verify(() => repo.listByLesson('l1', page: 1)).called(1);
        verifyNever(
          () => repo.listPosts(
            category: any(named: 'category'),
            page: any(named: 'page'),
          ),
        );
        expect(c.state.status, DiscussionListStatus.success);
      },
    );

    blocTest<DiscussionListCubit, DiscussionListState>(
      'should keep failure for UI mapping',
      setUp: () => stubForum(const Result.failure(NetworkFailure())),
      build: () => DiscussionListCubit(repo),
      act: (c) => c.load(),
      verify: (c) {
        expect(c.state.status, DiscussionListStatus.failure);
        expect(c.state.failure, const NetworkFailure());
      },
    );

    test('should drop stale response when category changes', () async {
      final slow = Completer<ApiResult<DiscussionPage>>();
      when(
        () => repo.listPosts(category: 'design', page: 1),
      ).thenAnswer((_) => slow.future);
      when(
        () => repo.listPosts(category: 'project', page: 1),
      ).thenAnswer((_) async => _page(['p']));
      final cubit = DiscussionListCubit(repo);

      final first = cubit.selectCategory('design');
      await cubit.selectCategory('project');
      slow.complete(_page(['d']));
      await first;

      expect(cubit.state.category, 'project');
      expect(cubit.state.posts.single.id, 'p');
      await cubit.close();
    });

    test('should append next page, dedupe and stop at total', () async {
      when(
        () => repo.listPosts(page: 1),
      ).thenAnswer((_) async => _page(['a', 'b'], total: 3));
      when(
        () => repo.listPosts(page: 2),
      ).thenAnswer((_) async => _page(['b', 'c'], total: 3, page: 2));
      final cubit = DiscussionListCubit(repo);
      await cubit.load();

      await cubit.loadMore();

      expect(cubit.state.posts.map((p) => p.id), ['a', 'b', 'c']);
      expect(cubit.state.hasMore, isFalse);
      await cubit.loadMore();
      verify(() => repo.listPosts(page: 2)).called(1);
      await cubit.close();
    });

    test('should block concurrent loadMore', () async {
      when(
        () => repo.listPosts(page: 1),
      ).thenAnswer((_) async => _page(['a'], total: 5));
      final next = Completer<ApiResult<DiscussionPage>>();
      when(() => repo.listPosts(page: 2)).thenAnswer((_) => next.future);
      final cubit = DiscussionListCubit(repo);
      await cubit.load();

      final f1 = cubit.loadMore();
      final f2 = cubit.loadMore();
      next.complete(_page(['b'], total: 5, page: 2));
      await Future.wait([f1, f2]);

      verify(() => repo.listPosts(page: 2)).called(1);
      expect(cubit.state.posts, hasLength(2));
      await cubit.close();
    });

    test('should block duplicate submit and send qna for lesson', () async {
      when(
        () => repo.listByLesson('l1', page: 1),
      ).thenAnswer((_) async => _page([]));
      final create = Completer<ApiResult<DiscussionPost>>();
      when(
        () => repo.createPost(
          title: any(named: 'title'),
          content: any(named: 'content'),
          category: any(named: 'category'),
          lessonId: any(named: 'lessonId'),
        ),
      ).thenAnswer((_) => create.future);
      final cubit = DiscussionListCubit(repo, lessonId: 'l1');
      await cubit.load();
      final statuses = <DiscussionSubmitStatus>[];
      final sub = cubit.stream.listen((s) => statuses.add(s.submitStatus));

      final f1 = cubit.createPost(title: 'Câu hỏi', content: 'Nội dung');
      final f2 = cubit.createPost(title: 'Câu hỏi', content: 'Nội dung');
      create.complete(Result.success(_post('new')));
      await Future.wait([f1, f2]);
      await sub.cancel();

      verify(
        () => repo.createPost(
          title: 'Câu hỏi',
          content: 'Nội dung',
          category: 'qna',
          lessonId: 'l1',
        ),
      ).called(1);
      expect(statuses, contains(DiscussionSubmitStatus.success));
      // Reload sau khi đăng
      verify(() => repo.listByLesson('l1', page: 1)).called(2);
      await cubit.close();
    });

    blocTest<DiscussionListCubit, DiscussionListState>(
      'should expose submit failure',
      setUp: () => when(
        () => repo.createPost(
          title: any(named: 'title'),
          content: any(named: 'content'),
          category: any(named: 'category'),
          lessonId: any(named: 'lessonId'),
        ),
      ).thenAnswer((_) async => const Result.failure(UnauthorizedFailure())),
      build: () => DiscussionListCubit(repo),
      act: (c) =>
          c.createPost(title: 'Tiêu đề', content: 'x', category: 'design'),
      verify: (c) {
        expect(c.state.submitStatus, DiscussionSubmitStatus.failure);
        expect(c.state.submitFailure, isA<UnauthorizedFailure>());
      },
    );
  });
}
