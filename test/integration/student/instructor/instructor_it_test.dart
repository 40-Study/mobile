// IT giảng viên: TeacherProfileApiClient thật → TeacherProfileRepositoryImpl →
// InstructorProfileCubit (GetIt) → InstructorDetailScreen / InstructorCoursesScreen.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/features/student/bloc/instructor/instructor_reviews_cubit.dart';
import 'package:study/features/student/data/teacher_profile_api_client.dart';
import 'package:study/features/student/presentation/learning/instructor_courses_screen.dart';
import 'package:study/features/student/presentation/learning/instructor_detail_screen.dart';
import 'package:study/features/student/repository/teacher_profile_repository_impl.dart';

import '../../../features/student/fixtures/public_teacher_profile_fixture.dart';
import '../course_detail/t3_fixtures.dart';
import '../support/student_it_harness.dart';

const _path = '/api/teachers/:id/public-profile';

void main() {
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend();
    final repo = TeacherProfileRepositoryImpl(
      TeacherProfileApiClient(fakeDio(backend)),
    );
    GetIt.instance
      ..registerFactory<InstructorProfileCubit>(
        () => InstructorProfileCubit(repo),
      )
      ..registerFactory<InstructorReviewsCubit>(
        () => InstructorReviewsCubit(repo),
      );
    backend.reply(
      'GET',
      '/api/teachers/:id/reviews',
      200,
      ok({
        'data': <Object?>[],
        'total': 0,
        'page': 1,
        'page_size': 10,
        'average_rating': 0,
      }),
    );
  });

  tearDown(() => GetIt.instance.reset());

  void profile(Map<String, dynamic> json) =>
      backend.reply('GET', _path, 200, ok(json));

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Locale locale = const Locale('vi'),
    ThemeMode themeMode = ThemeMode.light,
  }) => mockNetworkImagesFor(() async {
    await tester.pumpWidget(
      studentApp(screen, locale: locale, themeMode: themeMode),
    );
    await tester.pumpAndSettle();
  });

  const detail = InstructorDetailScreen(
    instructorId: teacher1Id,
    instructorName: 'Tên tạm',
  );
  const courses = InstructorCoursesScreen(
    instructorId: teacher1Id,
    instructorName: 'Tên tạm',
  );

  group('InstructorDetailScreen', () {
    testWidgets('should GET public profile by id and render real name', (
      tester,
    ) async {
      profile(teacher1Json());
      await pump(tester, detail);
      expect(
        backend.callsTo('GET', _path).single.uri.path,
        '/api/teachers/$teacher1Id/public-profile',
      );
      expect(find.text('Nguyễn Văn A'), findsWidgets);
      expect(find.text('Tên tạm'), findsNothing);
      expect(find.text('Flutter Mobile Development'), findsWidgets);
    });

    testWidgets('should show hidden notice without stats/bio', (tester) async {
      profile(teacher1Json(hidden: true));
      await pump(tester, detail);
      expect(find.text(vi.studentInstructorProfileHidden), findsOneWidget);
      expect(find.textContaining('8 năm kinh nghiệm'), findsNothing);
    });

    for (final (label, setup) in <(String, void Function(FakeBackend))>[
      ('404', (b) => b.reply('GET', _path, 404, err('NOT_FOUND'))),
      ('400', (b) => b.reply('GET', _path, 400, err('BAD_ID'))),
      ('401', (b) => b.reply('GET', _path, 401, err('UNAUTHORIZED'))),
      ('500', (b) => b.reply('GET', _path, 500, err('INTERNAL'))),
      ('network', (b) => b.failNetwork('GET', _path)),
      ('malformed', (b) => b.reply('GET', _path, 200, ok('oops'))),
    ]) {
      testWidgets('should show error then recover on retry ($label)', (
        tester,
      ) async {
        setup(backend);
        await pump(tester, detail);
        expect(find.text(vi.studentInstructorLoadFailed), findsOneWidget);
        // Không hiển thị tên tạm như dữ liệu thật của giảng viên khác
        expect(find.text('Flutter Mobile Development'), findsNothing);

        profile(teacher1Json());
        await tester.tap(find.byKey(const Key('instructor_retry')));
        await tester.pumpAndSettle();
        expect(find.text('Nguyễn Văn A'), findsWidgets);
        expect(backend.callsTo('GET', _path), hasLength(2));
      });
    }

    testWidgets('should render English strings', (tester) async {
      profile(teacher1Json(hidden: true));
      await pump(tester, detail, locale: const Locale('en'));
      expect(find.text(en.studentInstructorProfileTitle), findsOneWidget);
      expect(find.text(en.studentInstructorProfileHidden), findsOneWidget);
    });

    testWidgets('should render at all viewports, scales and dark mode', (
      tester,
    ) async {
      final json = teacher1Json()
        ..['full_name'] = 'Giảng viên ${'Nguyễn Thị Hồng ' * 10}'
        ..['bio'] = '<script>alert(1)</script> ${'Giới thiệu 😀 ' * 200}'
        ..['stats'] = {
          'course_count': 9999999,
          'student_count': 123456789,
          'review_count': 987654321,
          'average_rating': 4.999,
        };
      profile(json);
      expect(
        await layoutIssues(
          tester,
          (mode) => pump(tester, detail, themeMode: mode),
        ),
        isEmpty,
      );
    });
  });

  group('InstructorCoursesScreen', () {
    testWidgets('should list every published course (100+)', (tester) async {
      final json = teacher1Json()
        ..['courses'] = [
          for (var i = 0; i < 120; i++)
            {
              'id': 'c$i',
              'title': 'Khoá số $i',
              'price': i == 0 ? 0 : 100000 + i,
              'is_free': i == 0,
            },
        ];
      profile(json);
      await pump(tester, courses);
      expect(find.text('Khoá số 0'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Khoá số 119'), 500);
      expect(find.text('Khoá số 119'), findsOneWidget);
    });

    testWidgets('should show no-courses message for empty list', (
      tester,
    ) async {
      profile(teacher1Json()..['courses'] = <Object>[]);
      await pump(tester, courses);
      expect(find.text(vi.studentInstructorNoCourses), findsOneWidget);
    });

    testWidgets('should show error and retry', (tester) async {
      backend.failNetwork('GET', _path);
      await pump(tester, courses);
      expect(find.text(vi.studentInstructorLoadFailed), findsOneWidget);
      profile(teacher1Json());
      await tester.tap(find.byKey(const Key('instructor_retry')));
      await tester.pumpAndSettle();
      expect(find.text('Flutter Mobile Development'), findsOneWidget);
    });

    testWidgets('should render at all viewports with text scale 2.0', (
      tester,
    ) async {
      profile(teacher1Json());
      expect(
        await layoutIssues(
          tester,
          (mode) => pump(tester, courses, themeMode: mode),
        ),
        isEmpty,
      );
    });
  });
}
