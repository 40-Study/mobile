import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/models.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/features/student/presentation/learning/course_detail/widgets/course_instructor_tab.dart';
import 'package:study/features/student/repository/teacher_profile_repository.dart';

import '../../../../fixtures/public_teacher_profile_fixture.dart';

class _Repo extends Mock implements TeacherProfileRepository {}

CourseDetailSuccess _state({String? instructorId = teacher1Id}) =>
    CourseDetailSuccess(
      enrollment: EnrollmentModel(
        id: 'enrollment',
        courseId: flutterCourseId,
        course: CourseModel(
          id: flutterCourseId,
          title: 'Flutter Mobile Development',
          instructorId: instructorId,
          instructorName: 'Nguyễn Văn A',
        ),
      ),
    );

Widget _app(Widget child, {Locale locale = const Locale('vi')}) => MaterialApp(
  locale: locale,
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: Scaffold(body: child),
);

void main() {
  group('CourseInstructorTab', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      GetIt.instance.registerFactory<InstructorProfileCubit>(
        () => InstructorProfileCubit(repo),
      );
    });
    tearDown(() => GetIt.instance.reset());

    testWidgets('should show real stats from public profile', (tester) async {
      when(() => repo.getPublicProfile(teacher1Id)).thenAnswer(
        (_) async =>
            Result.success(PublicTeacherProfile.tryParse(teacher1Json())!),
      );
      await tester.pumpWidget(_app(CourseInstructorTab(state: _state())));
      await tester.pumpAndSettle();

      expect(find.text('4 khoá học • 1 học viên'), findsOneWidget);
      expect(find.text('4,7'), findsOneWidget);
      expect(find.text('Lập trình Web (React, Next.js)'), findsOneWidget);
      expect(find.textContaining('15k'), findsNothing);
      expect(find.text('12'), findsNothing);
      expect(find.text('Xem trang giảng viên'), findsOneWidget);
    });

    testWidgets('should hide stats when profile fails to load', (tester) async {
      when(
        () => repo.getPublicProfile(teacher1Id),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      await tester.pumpWidget(
        _app(CourseInstructorTab(state: _state()), locale: const Locale('en')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nguyễn Văn A'), findsOneWidget);
      expect(find.text('Courses'), findsNothing);
      expect(find.text('View instructor page'), findsOneWidget);
    });

    testWidgets('should not fetch or link when course has no instructor id', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(CourseInstructorTab(state: _state(instructorId: null))),
      );
      await tester.pumpAndSettle();

      verifyNever(() => repo.getPublicProfile(any()));
      expect(find.text('Xem trang giảng viên'), findsNothing);
      expect(find.text('Khoá học'), findsNothing);
    });
  });
}
