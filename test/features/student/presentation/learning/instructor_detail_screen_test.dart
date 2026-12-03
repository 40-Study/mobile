import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/features/student/bloc/instructor/instructor_reviews_cubit.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/features/student/data/models/teacher_review.dart';
import 'package:study/features/student/presentation/learning/instructor_courses_screen.dart';
import 'package:study/features/student/presentation/learning/instructor_detail_screen.dart';
import 'package:study/features/student/presentation/learning/instructor_reviews_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/instructor_review_item.dart';
import 'package:study/features/student/repository/teacher_profile_repository.dart';

import '../../fixtures/public_teacher_profile_fixture.dart';

class _Repo extends Mock implements TeacherProfileRepository {}

class _CourseDetailBloc extends Mock implements CourseDetailBloc {}

Widget _app(Widget home, {Locale locale = const Locale('vi')}) => MaterialApp(
  locale: locale,
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

TeacherReviewPage _reviewPage({
  List<Map<String, Object?>> rows = const [],
  int? total,
  int page = 1,
}) => TeacherReviewPage.tryParse({
  'data': rows,
  'total': total ?? rows.length,
  'page': page,
  'page_size': 10,
  'average_rating': rows.isEmpty ? 0 : 4.5,
})!;

Map<String, Object?> _reviewRow(String id, {bool anonymous = false}) => {
  'id': id,
  'user_id': anonymous ? anonymousAuthorId : 'u-$id',
  'user_name': anonymous ? 'Học viên ẩn danh' : 'Người $id',
  if (!anonymous) 'avatar_url': 'https://cdn.example.com/$id.png',
  'course_id': 'c-$id',
  'rating': 4,
  'comment': 'Nhận xét $id',
  'created_at': '2026-11-01T00:00:00Z',
  'course': {'id': 'c-$id', 'title': 'Khoá $id', 'slug': 'khoa-$id'},
};

const _screen = InstructorDetailScreen(
  instructorId: teacher1Id,
  instructorName: 'Tên tạm',
);

void main() {
  setUpAll(() => registerFallbackValue(const CourseDetailRefreshed()));

  group('InstructorDetailScreen', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      GetIt.instance
        ..registerFactory<InstructorProfileCubit>(
          () => InstructorProfileCubit(repo),
        )
        ..registerFactory<InstructorReviewsCubit>(
          () => InstructorReviewsCubit(repo),
        );
      when(
        () => repo.getReviews(
          any(),
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer((_) async => Result.success(_reviewPage()));
    });
    tearDown(() => GetIt.instance.reset());

    void answer(Map<String, dynamic> json) =>
        when(() => repo.getPublicProfile(teacher1Id)).thenAnswer(
          (_) async => Result.success(PublicTeacherProfile.tryParse(json)!),
        );

    testWidgets('should render real profile data in Vietnamese', (
      tester,
    ) async {
      answer(teacher1Json());
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(_app(_screen));
        await tester.pumpAndSettle();
      });

      expect(find.text('Hồ sơ giảng viên'), findsOneWidget);
      expect(find.text('Nguyễn Văn A'), findsOneWidget);
      expect(find.text('Tên tạm'), findsNothing);
      expect(find.text('Đã xác minh'), findsOneWidget);
      expect(find.text('4,7'), findsOneWidget);
      expect(find.text('Lượt đánh giá'), findsOneWidget);
      expect(find.text('8 năm kinh nghiệm'), findsOneWidget);
      expect(find.text('Khoá học của Nguyễn Văn A'), findsOneWidget);
      expect(find.text('Flutter Mobile Development'), findsOneWidget);
      expect(find.text('599.000 ₫'), findsOneWidget);
      // Không còn dữ liệu cứng cũ
      expect(find.text('Hà Nội, Việt Nam'), findsNothing);
      expect(find.text('Nhắn tin cho giảng viên'), findsNothing);
      // Đánh giá lấy từ API thật; trang rỗng → không bịa review
      expect(find.text('Giảng viên chưa có đánh giá nào.'), findsOneWidget);
    });

    testWidgets('should render English strings', (tester) async {
      answer(teacher1Json());
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(_app(_screen, locale: const Locale('en')));
        await tester.pumpAndSettle();
      });

      expect(find.text('Instructor profile'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('4.7'), findsOneWidget);
      expect(find.text('8 years of experience'), findsOneWidget);
      expect(find.text('Courses by Nguyễn Văn A'), findsOneWidget);
      expect(find.text('4 lessons • 1h 41m'), findsOneWidget);
    });

    testWidgets('should show only name, notice and courses when hidden', (
      tester,
    ) async {
      answer(teacher1Json(hidden: true));
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(_app(_screen));
        await tester.pumpAndSettle();
      });

      expect(find.text('Nguyễn Văn A'), findsOneWidget);
      expect(
        find.textContaining('Giảng viên đã ẩn thông tin cá nhân'),
        findsOneWidget,
      );
      expect(find.text('Đã xác minh'), findsNothing);
      expect(find.text('Lượt đánh giá'), findsNothing);
      expect(find.text('Giới thiệu'), findsNothing);
      expect(find.text('Flutter Mobile Development'), findsOneWidget);
    });

    testWidgets('should show empty courses message', (tester) async {
      answer(teacher1Json()..['courses'] = <Object>[]);
      await tester.pumpWidget(_app(_screen));
      await tester.pumpAndSettle();

      expect(
        find.text('Giảng viên này chưa có khoá học nào được xuất bản.'),
        findsOneWidget,
      );
      expect(find.text('Xem tất cả'), findsNothing);
    });

    testWidgets('should show error then reload on retry', (tester) async {
      var calls = 0;
      when(() => repo.getPublicProfile(teacher1Id)).thenAnswer(
        (_) async => calls++ == 0
            ? const Result.failure(ServerFailure(statusCode: 404))
            : Result.success(PublicTeacherProfile.tryParse(teacher1Json())!),
      );
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(_app(_screen));
        await tester.pumpAndSettle();

        expect(find.text('Không tải được hồ sơ giảng viên'), findsOneWidget);
        expect(find.text('Không tìm thấy giảng viên này.'), findsOneWidget);

        await tester.tap(find.byKey(const Key('instructor_retry')));
        await tester.pumpAndSettle();
      });

      expect(find.text('Flutter Mobile Development'), findsOneWidget);
      verify(() => repo.getPublicProfile(teacher1Id)).called(2);
    });

    testWidgets('should open course detail with real course id', (
      tester,
    ) async {
      answer(teacher1Json());
      final courseBloc = _CourseDetailBloc();
      when(() => courseBloc.state).thenReturn(const CourseDetailInitial());
      when(
        () => courseBloc.stream,
      ).thenAnswer((_) => const Stream<CourseDetailState>.empty());
      when(courseBloc.close).thenAnswer((_) async {});
      GetIt.instance.registerFactory<CourseDetailBloc>(() => courseBloc);

      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(_app(_screen));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Flutter Mobile Development'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Flutter Mobile Development'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      });

      verify(
        () => courseBloc.add(
          const CourseDetailStarted(flutterCourseId, isEnrollment: false),
        ),
      ).called(1);
    });
  });

  group('InstructorCoursesScreen', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      GetIt.instance
        ..registerFactory<InstructorProfileCubit>(
          () => InstructorProfileCubit(repo),
        )
        ..registerFactory<InstructorReviewsCubit>(
          () => InstructorReviewsCubit(repo),
        );
      when(
        () => repo.getReviews(
          any(),
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer((_) async => Result.success(_reviewPage()));
    });
    tearDown(() => GetIt.instance.reset());

    testWidgets('should list all published courses with price', (tester) async {
      when(() => repo.getPublicProfile(teacher1Id)).thenAnswer(
        (_) async =>
            Result.success(PublicTeacherProfile.tryParse(teacher1Json())!),
      );
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          _app(
            const InstructorCoursesScreen(
              instructorId: teacher1Id,
              instructorName: 'Nguyễn Văn A',
            ),
          ),
        );
        await tester.pumpAndSettle();
      });

      expect(find.text('Khoá học của giảng viên'), findsOneWidget);
      expect(find.text('Flutter Mobile Development'), findsOneWidget);
      expect(
        find.text('React + Next.js từ cơ bản đến nâng cao'),
        findsOneWidget,
      );
      // Discount thấp hơn giá gốc → hiện giá discount
      expect(find.text('499.000 ₫'), findsOneWidget);
      expect(find.text('Trung cấp'), findsOneWidget);
    });

    testWidgets('should show error with retry', (tester) async {
      when(
        () => repo.getPublicProfile(teacher1Id),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      await tester.pumpWidget(
        _app(
          const InstructorCoursesScreen(
            instructorId: teacher1Id,
            instructorName: 'Nguyễn Văn A',
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load the instructor profile"), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
    });
  });

  group('InstructorReviewsScreen', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      GetIt.instance.registerFactory<InstructorReviewsCubit>(
        () => InstructorReviewsCubit(repo),
      );
    });
    tearDown(() => GetIt.instance.reset());

    testWidgets('should list all reviews of the instructor', (tester) async {
      when(() => repo.getReviews(teacher1Id, pageSize: 10)).thenAnswer(
        (_) async =>
            Result.success(_reviewPage(rows: [_reviewRow('r1')], total: 1)),
      );
      await tester.pumpWidget(
        _app(
          const InstructorReviewsScreen(
            instructorId: teacher1Id,
            instructorName: 'Nguyễn Văn A',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Đánh giá từ học viên'), findsOneWidget);
      expect(find.text('Nguyễn Văn A'), findsOneWidget);
      expect(find.text('Người r1'), findsOneWidget);
      expect(
        find.byKey(const Key('instructor_reviews_load_more')),
        findsNothing,
      );
    });

    testWidgets('should show empty state when there is no review', (
      tester,
    ) async {
      when(() => repo.getReviews(teacher1Id, pageSize: 10)).thenAnswer(
        (_) async => Result.success(_reviewPage(rows: [], total: 0)),
      );
      await tester.pumpWidget(
        _app(
          const InstructorReviewsScreen(
            instructorId: teacher1Id,
            instructorName: 'Nguyễn Văn A',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Người r1'), findsNothing);
      expect(find.text('Giảng viên chưa có đánh giá nào.'), findsOneWidget);
    });
  });

  group('InstructorDetailScreen reviews', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      GetIt.instance
        ..registerFactory<InstructorProfileCubit>(
          () => InstructorProfileCubit(repo),
        )
        ..registerFactory<InstructorReviewsCubit>(
          () => InstructorReviewsCubit(repo),
        );
      when(() => repo.getPublicProfile(teacher1Id)).thenAnswer(
        (_) async =>
            Result.success(PublicTeacherProfile.tryParse(teacher1Json())!),
      );
    });
    tearDown(() => GetIt.instance.reset());

    // Màn cao để cả section đánh giá nằm trong viewport
    void tall(WidgetTester tester) {
      tester.view
        ..physicalSize = const Size(800, 4000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('should show teacher reviews with course and load more', (
      tester,
    ) async {
      when(() => repo.getReviews(teacher1Id, pageSize: 10)).thenAnswer(
        (_) async => Result.success(
          _reviewPage(
            rows: [_reviewRow('r1'), _reviewRow('r2', anonymous: true)],
            total: 3,
          ),
        ),
      );
      when(() => repo.getReviews(teacher1Id, page: 2, pageSize: 10)).thenAnswer(
        (_) async => Result.success(
          _reviewPage(rows: [_reviewRow('r3')], total: 3, page: 2),
        ),
      );
      tall(tester);
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(_app(_screen));
        await tester.pumpAndSettle();
      });
      expect(find.text('Đánh giá từ học viên'), findsOneWidget);
      expect(find.text('Người r1'), findsOneWidget);
      expect(find.text('Khoá học: Khoá r1'), findsOneWidget);
      expect(find.text('Học viên ẩn danh'), findsOneWidget);
      final anon = tester.widget<InstructorReviewItem>(
        find.byKey(const ValueKey('instructor-review-r2')),
      );
      expect(anon.avatar, isNull);

      await mockNetworkImagesFor(() async {
        await tester.tap(find.byKey(const Key('instructor_reviews_load_more')));
        await tester.pumpAndSettle();
      });
      expect(find.text('Người r3'), findsOneWidget);
      expect(
        find.byKey(const Key('instructor_reviews_load_more')),
        findsNothing,
      );
      verify(
        () => repo.getReviews(teacher1Id, page: 2, pageSize: 10),
      ).called(1);
    });

    testWidgets('should show empty and retry error for reviews', (
      tester,
    ) async {
      var calls = 0;
      when(() => repo.getReviews(teacher1Id, pageSize: 10)).thenAnswer((
        _,
      ) async {
        calls++;
        return calls == 1
            ? const Result.failure(NetworkFailure())
            : Result.success(_reviewPage());
      });
      tall(tester);
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(_app(_screen));
        await tester.pumpAndSettle();
      });
      expect(find.text('Không tải được đánh giá.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('instructor_reviews_retry')));
      await tester.pumpAndSettle();
      expect(find.text('Giảng viên chưa có đánh giá nào.'), findsOneWidget);
    });
  });
}
