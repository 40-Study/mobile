import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/instructor/instructor_reviews_cubit.dart';
import 'package:study/features/student/data/models/teacher_review.dart';
import 'package:study/features/student/repository/teacher_profile_repository.dart';

class _Repo extends Mock implements TeacherProfileRepository {}

TeacherReview _r(String id) => TeacherReview(id: id, rating: 5);

TeacherReviewPage _page(List<TeacherReview> reviews, {int total = 3}) =>
    TeacherReviewPage(
      reviews: reviews,
      total: total,
      page: 1,
      pageSize: 10,
      averageRating: 4.5,
    );

void main() {
  group('InstructorReviewsCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    blocTest<InstructorReviewsCubit, InstructorReviewsState>(
      'should load first page then append next page once',
      setUp: () {
        when(
          () => repo.getReviews('t1', pageSize: 10),
        ).thenAnswer((_) async => Result.success(_page([_r('a'), _r('b')])));
        when(
          () => repo.getReviews('t1', page: 2, pageSize: 10),
        ).thenAnswer((_) async => Result.success(_page([_r('b'), _r('c')])));
      },
      build: () => InstructorReviewsCubit(repo),
      act: (c) async {
        await c.load('t1');
        await Future.wait([c.loadMore(), c.loadMore()]);
        await c.loadMore();
      },
      verify: (c) {
        expect(c.state.reviews.map((r) => r.id), ['a', 'b', 'c']);
        expect(c.state.page, 2);
        expect(c.state.averageRating, 4.5);
        expect(c.state.hasMore, isFalse);
        verify(() => repo.getReviews('t1', page: 2, pageSize: 10)).called(1);
      },
    );

    blocTest<InstructorReviewsCubit, InstructorReviewsState>(
      'should store failure and retry',
      setUp: () {
        var n = 0;
        when(() => repo.getReviews('t1', pageSize: 10)).thenAnswer(
          (_) async => n++ == 0
              ? const Result.failure(NetworkFailure())
              : Result.success(_page(const [], total: 0)),
        );
      },
      build: () => InstructorReviewsCubit(repo),
      act: (c) async {
        await c.load('t1');
        await c.retry();
      },
      expect: () => [
        const InstructorReviewsState(status: InstructorReviewsStatus.loading),
        const InstructorReviewsState(
          status: InstructorReviewsStatus.failure,
          failure: NetworkFailure(),
        ),
        const InstructorReviewsState(status: InstructorReviewsStatus.loading),
        const InstructorReviewsState(
          status: InstructorReviewsStatus.success,
          page: 1,
          averageRating: 4.5,
        ),
      ],
    );

    test('should drop stale load more after reload', () async {
      final slow = Completer<ApiResult<TeacherReviewPage>>();
      when(
        () => repo.getReviews('t1', pageSize: 10),
      ).thenAnswer((_) async => Result.success(_page([_r('a')])));
      when(
        () => repo.getReviews('t1', page: 2, pageSize: 10),
      ).thenAnswer((_) => slow.future);
      final cubit = InstructorReviewsCubit(repo);
      addTearDown(cubit.close);
      await cubit.load('t1');
      final more = cubit.loadMore();
      await cubit.load('t1');
      slow.complete(Result.success(_page([_r('old')])));
      await more;

      expect(cubit.state.reviews.map((r) => r.id), ['a']);
      expect(cubit.state.isLoadingMore, isFalse);
    });
  });
}
