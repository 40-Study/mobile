import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/dto/create_review_dto.dart';
import 'package:study/features/course/data/models/course_review.dart';
import 'package:study/features/course/data/models/review_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/course_reviews/course_reviews_cubit.dart';

class _Repo extends Mock implements CourseRepository {}

const _other = ReviewModel(
  id: 'r1',
  userId: 'other',
  userName: 'An',
  rating: 5,
  helpfulCount: 2,
);
const _mine = ReviewModel(id: 'r2', userId: 'me', userName: 'Me', rating: 3);

CourseReviewPage _page(
  List<ReviewModel> reviews, {
  int total = 2,
  int page = 1,
  double avg = 4,
}) => CourseReviewPage(
  reviews: reviews,
  total: total,
  page: page,
  averageRating: avg,
);

void main() {
  setUpAll(() => registerFallbackValue(const CreateReviewDto(rating: 1)));

  group('CourseReviewsCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    void stubList(
      FutureOr<ApiResult<CourseReviewPage>> Function(int page) answer,
    ) {
      when(
        () => repo.getCourseReviews(
          'c1',
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
          userId: any(named: 'userId'),
        ),
      ).thenAnswer(
        (inv) async => answer(inv.namedArguments[#page] as int? ?? 1),
      );
    }

    CourseReviewsCubit build({String? viewer = 'me'}) =>
        CourseReviewsCubit(repo, courseId: 'c1', viewerId: viewer);

    blocTest<CourseReviewsCubit, CourseReviewsState>(
      'should load first page and detect own review',
      setUp: () => stubList((_) => Result.success(_page([_other, _mine]))),
      build: build,
      act: (c) => c.load(),
      verify: (c) {
        expect(c.state.status, CourseReviewsStatus.success);
        expect(c.state.ownReview, _mine);
        expect(c.state.averageRating, 4);
        verify(
          () => repo.getCourseReviews('c1', pageSize: 10, userId: 'me'),
        ).called(1);
      },
    );

    blocTest<CourseReviewsCubit, CourseReviewsState>(
      'should show failure when first load fails',
      setUp: () => stubList((_) => const Result.failure(NetworkFailure())),
      build: build,
      act: (c) => c.load(),
      expect: () => const [
        CourseReviewsState(status: CourseReviewsStatus.loading),
        CourseReviewsState(
          status: CourseReviewsStatus.failure,
          failure: NetworkFailure(),
        ),
      ],
    );

    blocTest<CourseReviewsCubit, CourseReviewsState>(
      'should append next page and stop when all loaded',
      setUp: () => stubList(
        (page) => Result.success(
          page == 1
              ? _page([_other], total: 2)
              : _page([_mine], total: 2, page: 2),
        ),
      ),
      build: build,
      act: (c) async {
        await c.load();
        await c.loadMore();
        await c.loadMore();
      },
      verify: (c) {
        expect(c.state.reviews, [_other, _mine]);
        expect(c.state.page, 2);
        expect(c.state.hasMore, isFalse);
        expect(c.state.ownReviewId, 'r2');
        verify(
          () =>
              repo.getCourseReviews('c1', page: 2, pageSize: 10, userId: 'me'),
        ).called(1);
      },
    );

    blocTest<CourseReviewsCubit, CourseReviewsState>(
      'should create only once when submitted twice',
      setUp: () {
        stubList((_) => Result.success(_page([_other], total: 1)));
        when(
          () => repo.createReview('c1', any()),
        ).thenAnswer((_) async => const Result.success(_mine));
      },
      build: build,
      act: (c) async {
        await c.load();
        unawaited(c.submit(rating: 3, comment: ' ok '));
        await c.submit(rating: 3, comment: 'ok');
      },
      verify: (c) {
        final dto =
            verify(() => repo.createReview('c1', captureAny())).captured.single
                as CreateReviewDto;
        expect(dto.toJson(), {'rating': 3, 'comment': 'ok'});
        expect(c.state.ownReviewId, 'r2');
        expect(c.state.lastAction, CourseReviewsAction.created);
        expect(c.state.isSubmitting, isFalse);
      },
    );

    blocTest<CourseReviewsCubit, CourseReviewsState>(
      'should update own review instead of creating',
      setUp: () {
        stubList((_) => Result.success(_page([_other, _mine])));
        when(
          () => repo.updateReview('r2', any()),
        ).thenAnswer((_) async => Result.success(_mine.copyWith(rating: 5)));
      },
      build: build,
      act: (c) async {
        await c.load();
        await c.submit(rating: 5);
      },
      verify: (c) {
        verifyNever(() => repo.createReview(any(), any()));
        expect(c.state.lastAction, CourseReviewsAction.updated);
      },
    );

    test('should keep editing own review from page 2 after refresh', () async {
      stubList(
        (page) => Result.success(
          page == 1
              ? _page([_other], total: 2)
              : _page([_mine], total: 2, page: 2),
        ),
      );
      when(
        () => repo.updateReview('r2', any()),
      ).thenAnswer((_) async => Result.success(_mine.copyWith(rating: 5)));
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.load();
      await cubit.loadMore();
      await cubit.submit(rating: 5);
      // Refresh ngầm chỉ trả trang 1 (không có review của mình)
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.reviews, [_other]);
      expect(cubit.state.ownReview?.rating, 5);
      await cubit.submit(rating: 4);
      verify(() => repo.updateReview('r2', any())).called(2);
      verifyNever(() => repo.createReview(any(), any()));
    });

    blocTest<CourseReviewsCubit, CourseReviewsState>(
      'should report 409 and refresh list when already reviewed',
      setUp: () {
        stubList((_) => Result.success(_page([_other], total: 1)));
        when(() => repo.createReview('c1', any())).thenAnswer(
          (_) async => const Result.failure(ServerFailure(statusCode: 409)),
        );
      },
      build: build,
      act: (c) async {
        await c.load();
        await c.submit(rating: 4);
        await Future<void>.delayed(Duration.zero);
      },
      verify: (c) {
        expect(c.state.actionFailure, const ServerFailure(statusCode: 409));
        verify(
          () => repo.getCourseReviews('c1', pageSize: 10, userId: 'me'),
        ).called(2);
      },
    );

    blocTest<CourseReviewsCubit, CourseReviewsState>(
      'should not submit for guests',
      build: () => build(viewer: null),
      act: (c) => c.submit(rating: 5),
      verify: (_) => verifyNever(() => repo.createReview(any(), any())),
    );

    blocTest<CourseReviewsCubit, CourseReviewsState>(
      'should delete own review and drop it from list',
      setUp: () {
        stubList((_) => Result.success(_page([_other, _mine])));
        when(
          () => repo.deleteReview('r2'),
        ).thenAnswer((_) async => const Result.success(null));
      },
      build: build,
      act: (c) async {
        await c.load();
        stubList((_) => Result.success(_page([_other], total: 1)));
        await c.deleteOwn();
        await Future<void>.delayed(Duration.zero);
      },
      verify: (c) {
        expect(c.state.reviews, [_other]);
        expect(c.state.ownReviewId, isNull);
        expect(c.state.lastAction, CourseReviewsAction.deleted);
      },
    );

    blocTest<CourseReviewsCubit, CourseReviewsState>(
      'should toggle helpful once and update count',
      setUp: () {
        stubList((_) => Result.success(_page([_other])));
        when(
          () => repo.reactToReview('r1', reactionType: 'helpful'),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repo.removeReviewReaction('r1'),
        ).thenAnswer((_) async => const Result.success(null));
      },
      build: build,
      act: (c) async {
        await c.load();
        unawaited(c.toggleHelpful('r1'));
        await c.toggleHelpful('r1');
        expect(c.state.reviews.single.helpfulCount, 3);
        expect(c.state.reviews.single.userReaction, 'helpful');
        await c.toggleHelpful('r1');
      },
      verify: (c) {
        verify(
          () => repo.reactToReview('r1', reactionType: 'helpful'),
        ).called(1);
        verify(() => repo.removeReviewReaction('r1')).called(1);
        expect(c.state.reviews.single.helpfulCount, 2);
        expect(c.state.reviews.single.userReaction, isNull);
      },
    );

    blocTest<CourseReviewsCubit, CourseReviewsState>(
      'should keep count when reaction fails',
      setUp: () {
        stubList((_) => Result.success(_page([_other])));
        when(
          () => repo.reactToReview('r1', reactionType: 'helpful'),
        ).thenAnswer((_) async => const Result.failure(UnauthorizedFailure()));
      },
      build: build,
      act: (c) async {
        await c.load();
        await c.toggleHelpful('r1');
      },
      verify: (c) {
        expect(c.state.reviews.single.helpfulCount, 2);
        expect(c.state.actionFailure, isA<UnauthorizedFailure>());
        expect(c.state.reactingIds, isEmpty);
      },
    );
  });
}
