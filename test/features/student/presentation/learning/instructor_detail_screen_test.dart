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
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/features/student/presentation/learning/instructor_courses_screen.dart';
import 'package:study/features/student/presentation/learning/instructor_detail_screen.dart';
import 'package:study/features/student/presentation/learning/instructor_reviews_screen.dart';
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
      GetIt.instance.registerFactory<InstructorProfileCubit>(
        () => InstructorProfileCubit(repo),
      );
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
      expect(find.text('Đánh giá từ học viên'), findsNothing);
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
      GetIt.instance.registerFactory<InstructorProfileCubit>(
        () => InstructorProfileCubit(repo),
      );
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
    testWidgets('should show no-data message instead of fake reviews', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const InstructorReviewsScreen(
            instructorId: teacher1Id,
            instructorName: 'Nguyễn Văn A',
          ),
        ),
      );

      expect(find.text('Đánh giá từ học viên'), findsOneWidget);
      expect(find.textContaining('Chưa có dữ liệu'), findsOneWidget);
    });
  });
}
