import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/course/data/dto/create_review_dto.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/course_review.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/course/data/models/review_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/course_reviews/course_reviews_cubit.dart';
import 'package:study/features/student/presentation/learning/course_detail/widgets/course_reviews_tab.dart';

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Repo extends Mock implements CourseRepository {}

const _course = CourseModel(
  id: 'c1',
  title: 'Khoá',
  averageRating: 4.5,
  totalRatings: 2,
);

const _enrolled = CourseDetailSuccess(
  enrollment: EnrollmentModel(
    id: 'e1',
    courseId: 'c1',
    course: _course,
    status: 'active',
  ),
);

const _preview = CourseDetailSuccess(
  enrollment: EnrollmentModel(
    id: '',
    courseId: 'c1',
    course: _course,
    status: 'preview',
  ),
);

const _other = ReviewModel(
  id: 'r1',
  userId: 'other',
  userName: 'Bình',
  rating: 4,
  comment: 'Rất hay',
  helpfulCount: 2,
);

const _mine = ReviewModel(id: 'r2', userId: 'me', userName: 'Tôi', rating: 3);

AuthState _student() => const AuthAuthenticated(
  user: UserModel(id: 'me'),
  activeProfile: ProfileModel(id: 'p', roleName: 'STUDENT'),
);

AuthState _parent() => const AuthAuthenticated(
  user: UserModel(id: 'me'),
  activeProfile: ProfileModel(id: 'p', roleName: 'PARENT'),
);

void main() {
  setUpAll(() => registerFallbackValue(const CreateReviewDto(rating: 1)));

  group('CourseReviewsTab', () {
    late _Repo repo;
    late _AuthBloc auth;

    setUp(() {
      repo = _Repo();
      auth = _AuthBloc();
      when(() => auth.state).thenReturn(_student());
    });

    void stubList(ApiResult<CourseReviewPage> Function() answer) {
      when(
        () => repo.getCourseReviews(
          'c1',
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
          userId: any(named: 'userId'),
        ),
      ).thenAnswer((_) async => answer());
    }

    Future<void> pump(
      WidgetTester tester, {
      CourseDetailSuccess state = _enrolled,
      Locale locale = const Locale('vi'),
      String? viewer = 'me',
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: auth),
                BlocProvider(
                  create: (_) =>
                      CourseReviewsCubit(repo, courseId: 'c1', viewerId: viewer)
                        ..load(),
                ),
              ],
              child: CourseReviewsTab(state: state),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should list server reviews with average and total (vi)', (
      tester,
    ) async {
      stubList(
        () => const Result.success(
          CourseReviewPage(reviews: [_other], total: 7, averageRating: 4.2),
        ),
      );

      await pump(tester);

      expect(find.text('4.2'), findsOneWidget);
      expect(find.text('7 đánh giá'), findsOneWidget);
      expect(find.text('Bình'), findsOneWidget);
      expect(find.text('Rất hay'), findsOneWidget);
      expect(find.text('Hữu ích (2)'), findsOneWidget);
      expect(find.text('Viết đánh giá của bạn'), findsOneWidget);
      expect(find.text('Xem thêm đánh giá'), findsOneWidget);
    });

    testWidgets('should show empty state in English', (tester) async {
      stubList(() => const Result.success(CourseReviewPage()));

      await pump(tester, locale: const Locale('en'));

      expect(find.text('This course has no reviews yet.'), findsOneWidget);
      expect(find.text('Write your review'), findsOneWidget);
    });

    testWidgets('should show error with retry', (tester) async {
      var calls = 0;
      when(
        () => repo.getCourseReviews(
          'c1',
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
          userId: any(named: 'userId'),
        ),
      ).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? const Result.failure(UnknownFailure())
            : const Result.success(
                CourseReviewPage(reviews: [_other], total: 1),
              );
      });

      await pump(tester);
      expect(find.text('Không tải được đánh giá.'), findsOneWidget);
      // Lỗi thì dùng số lưu sẵn trên course
      expect(find.text('4.5'), findsOneWidget);

      await tester.tap(find.byKey(const Key('course_reviews_retry')));
      await tester.pumpAndSettle();

      expect(find.text('Bình'), findsOneWidget);
    });

    testWidgets('should hide composer for guests and parents', (tester) async {
      stubList(
        () =>
            const Result.success(CourseReviewPage(reviews: [_other], total: 1)),
      );
      when(() => auth.state).thenReturn(AuthUnauthenticated());
      await pump(tester, viewer: null);
      expect(find.byKey(const Key('course_review_submit')), findsNothing);
      final helpful = tester.widget<TextButton>(
        find.byKey(const Key('course_review_helpful_r1')),
      );
      expect(helpful.onPressed, isNull);

      when(() => auth.state).thenReturn(_parent());
      await pump(tester);
      expect(find.byKey(const Key('course_review_submit')), findsNothing);
    });

    testWidgets('should ask non-enrolled learner to enroll', (tester) async {
      stubList(() => const Result.success(CourseReviewPage()));

      await pump(tester, state: _preview);

      expect(find.byKey(const Key('course_review_submit')), findsNothing);
      expect(find.text('Ghi danh khoá học để viết đánh giá.'), findsOneWidget);
    });

    testWidgets('should submit rating once and keep text on 403', (
      tester,
    ) async {
      stubList(() => const Result.success(CourseReviewPage()));
      final pending = Completer<ApiResult<ReviewModel>>();
      when(
        () => repo.createReview('c1', any()),
      ).thenAnswer((_) => pending.future);

      await pump(tester);
      final submit = find.byKey(const Key('course_review_submit'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);

      await tester.tap(find.byKey(const Key('course_review_star_4')));
      await tester.enterText(
        find.byKey(const Key('course_review_comment')),
        'Ổn',
      );
      await tester.pump();
      await tester.tap(submit);
      await tester.tap(submit, warnIfMissed: false);
      await tester.pump();
      pending.complete(const Result.failure(ServerFailure(statusCode: 403)));
      await tester.pumpAndSettle();

      final dto =
          verify(() => repo.createReview('c1', captureAny())).captured.single
              as CreateReviewDto;
      expect(dto.toJson(), {'rating': 4, 'comment': 'Ổn'});
      expect(find.text('Ổn'), findsOneWidget);
      expect(
        find.text(
          'Chỉ học viên đã ghi danh (không phải giảng viên của khoá) mới đánh giá được.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('should edit and delete own review', (tester) async {
      stubList(
        () => const Result.success(
          CourseReviewPage(reviews: [_other, _mine], total: 2),
        ),
      );
      when(
        () => repo.updateReview('r2', any()),
      ).thenAnswer((_) async => Result.success(_mine.copyWith(rating: 5)));
      when(
        () => repo.deleteReview('r2'),
      ).thenAnswer((_) async => const Result.success(null));

      await pump(tester);
      // Đã có review thì không hiện form tạo mới
      expect(find.text('Viết đánh giá của bạn'), findsNothing);

      await tester.tap(find.byKey(const Key('course_review_edit')));
      await tester.pumpAndSettle();
      expect(find.text('Sửa đánh giá của bạn'), findsOneWidget);
      await tester.tap(find.byKey(const Key('course_review_star_5')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('course_review_submit')));
      await tester.pumpAndSettle();
      verify(() => repo.updateReview('r2', any())).called(1);
      expect(find.text('Đã cập nhật đánh giá'), findsOneWidget);

      await tester.tap(find.byKey(const Key('course_review_delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('course_review_delete_confirm')));
      await tester.pumpAndSettle();
      verify(() => repo.deleteReview('r2')).called(1);
    });

    testWidgets('should send helpful reaction for others review', (
      tester,
    ) async {
      stubList(
        () =>
            const Result.success(CourseReviewPage(reviews: [_other], total: 1)),
      );
      when(
        () => repo.reactToReview('r1', reactionType: 'helpful'),
      ).thenAnswer((_) async => const Result.success(null));

      await pump(tester);
      await tester.tap(find.byKey(const Key('course_review_helpful_r1')));
      await tester.pumpAndSettle();

      verify(() => repo.reactToReview('r1', reactionType: 'helpful')).called(1);
      expect(find.text('Hữu ích (3)'), findsOneWidget);
    });
  });
}
