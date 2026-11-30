import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/attendance/student_attendance_cubit.dart';
import 'package:study/features/student/bloc/grades/student_grades_cubit.dart';
import 'package:study/features/student/data/student_records_api_client.dart';
import 'package:study/features/student/presentation/attendance/student_attendance_screen.dart';
import 'package:study/features/student/presentation/grades/student_grades_screen.dart';
import 'package:study/features/student/repository/student_records_repository.dart';
import 'package:study/features/student/repository/student_records_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';

import '../support/student_it_harness.dart';

Map<String, Object?> _grade(int i) => {
  'id': 'g$i',
  'class_id': 'c1',
  'class_name': 'Lớp T2',
  'title': 'Điểm $i',
  'score': '8.25',
  'max_score': '10',
  'feedback': 'Tiếng Việt 🎓 <script>alert(1)</script>',
};
Map<String, Object?> _attendance(int i) => {
  'id': 'a$i',
  'session_id': 's$i',
  'class_name': 'Lớp T2',
  'session_title': 'Buổi $i',
  'status': 'late',
  'late_minutes': 5,
};

void main() {
  for (final grades in [true, false]) {
    final label = grades ? 'grades' : 'attendance';
    final path = grades ? '/api/me/grades' : '/api/me/attendances';
    group(grades ? 'StudentGradesScreen' : 'StudentAttendanceScreen', () {
      late FakeBackend backend;
      late StudentRecordsRepository repository;
      late StudentGradesCubit gradeCubit;
      late StudentAttendanceCubit attendanceCubit;
      setUp(() {
        backend = FakeBackend();
        repository = StudentRecordsRepositoryImpl(
          StudentRecordsApiClient(fakeDio(backend)),
        );
        gradeCubit = StudentGradesCubit(repository);
        attendanceCubit = StudentAttendanceCubit(repository);
      });
      tearDown(() async {
        await gradeCubit.close();
        await attendanceCubit.close();
      });
      void reply(int count) {
        backend.reply(
          'GET',
          path,
          200,
          grades
              ? ok([for (var i = 0; i < count; i++) _grade(i)])
              : ok({
                  'attendances': [
                    for (var i = 0; i < count; i++) _attendance(i),
                  ],
                  'total': count,
                  'page': 1,
                  'page_size': 20,
                }),
        );
      }

      Future<void> load() =>
          grades ? gradeCubit.load() : attendanceCubit.load();
      // Chờ request (chạy thật trong runAsync) xong để spinner dừng trước
      // pumpAndSettle.
      Future<void> settled() => grades
          ? gradeCubit.stream.firstWhere(
              (s) =>
                  s.status == StudentGradesStatus.success ||
                  s.status == StudentGradesStatus.failure,
            )
          : attendanceCubit.stream.firstWhere(
              (s) =>
                  s.status == StudentAttendanceLoadStatus.success ||
                  s.status == StudentAttendanceLoadStatus.failure,
            );
      Future<void> mount(
        WidgetTester tester, {
        Locale locale = const Locale('vi'),
        ThemeMode mode = ThemeMode.light,
      }) async {
        final child = grades
            ? RepositoryProvider.value(
                value: repository,
                child: BlocProvider.value(
                  value: gradeCubit,
                  child: const StudentGradesScreen(),
                ),
              )
            : BlocProvider.value(
                value: attendanceCubit,
                child: const StudentAttendanceScreen(),
              );
        await tester.pumpWidget(
          studentApp(child, locale: locale, themeMode: mode),
        );
      }

      for (final count in [0, 1, 20]) {
        testWidgets('should render $label HTTP count $count', (tester) async {
          reply(count);
          await mount(tester);
          await tester.runAsync(load);
          await tester.pumpAndSettle();
          final calls = backend.callsTo('GET', path);
          expect(calls, hasLength(1));
          expect(
            calls.single.queryParameters,
            grades ? isEmpty : {'page': 1, 'page_size': 20},
          );
          final l10n = lookupAppLocalizations(const Locale('vi'));
          if (count == 0) {
            expect(
              find.text(
                grades ? l10n.studentGradesEmpty : l10n.studentAttendanceEmpty,
              ),
              findsOneWidget,
            );
          } else {
            expect(find.text(grades ? 'Điểm 0' : 'Buổi 0'), findsOneWidget);
            if (grades) {
              expect(
                find.text(l10n.studentGradesScore('8,25', '10')),
                findsWidgets,
              );
            }
          }
          expectNoRenderErrors(tester);
        });
      }
      for (final status in [400, 401, 403, 404, 409, 422, 500]) {
        testWidgets(
          'should retry $label HTTP $status without exposing server details',
          (tester) async {
            backend.reply(
              'GET',
              path,
              status,
              err('T2', 'private-server-detail'),
            );
            await mount(tester);
            await tester.runAsync(load);
            await tester.pumpAndSettle();
            final l10n = lookupAppLocalizations(const Locale('vi'));
            expect(
              find.text(
                status == 401 ? l10n.studentSessionExpired : l10n.errorUnknown,
              ),
              findsOneWidget,
            );
            expect(find.textContaining('private-server-detail'), findsNothing);
            reply(1);
            await tester.runAsync(() async {
              final done = settled();
              await tester.tap(find.text(l10n.tryAgainButton));
              await done;
            });
            await tester.pumpAndSettle();
            expect(find.text(grades ? 'Điểm 0' : 'Buổi 0'), findsOneWidget);
            expect(backend.callsTo('GET', path), hasLength(2));
            expectNoRenderErrors(tester);
          },
        );
      }
      testWidgets('should preserve $label rows after refresh network failure', (
        tester,
      ) async {
        reply(1);
        await mount(tester);
        await tester.runAsync(load);
        await tester.pumpAndSettle();
        backend.failNetwork('GET', path);
        await tester.runAsync(
          tester
              .widget<RefreshIndicator>(find.byType(RefreshIndicator))
              .onRefresh,
        );
        await tester.pumpAndSettle();
        expect(find.text(grades ? 'Điểm 0' : 'Buổi 0'), findsOneWidget);
        expect(
          find.text(lookupAppLocalizations(const Locale('vi')).tryAgainButton),
          findsOneWidget,
        );
        expect(backend.callsTo('GET', path), hasLength(2));
      });
      for (final viewport in kStudentViewports.entries) {
        for (final scale in [1.0, 1.3, 2.0]) {
          for (final locale in const [Locale('vi'), Locale('en')]) {
            testWidgets('should fit $label ${viewport.key} scale $scale '
                '${locale.languageCode} dark', (tester) async {
              setViewport(tester, viewport.value, textScale: scale);
              reply(1);
              await mount(tester, locale: locale, mode: ThemeMode.dark);
              await tester.runAsync(load);
              await tester.pumpAndSettle();
              final l10n = lookupAppLocalizations(locale);
              expect(
                find.text(
                  grades
                      ? l10n.studentGradesTitle
                      : l10n.studentAttendanceTitle,
                ),
                findsOneWidget,
              );
              expect(find.text(grades ? 'Điểm 0' : 'Buổi 0'), findsOneWidget);
              expect(backend.callsTo('GET', path), hasLength(1));
              expectNoRenderErrors(tester);
            });
          }
        }
      }
    });
  }
  group('StudentAttendanceScreen', () {
    testWidgets('should append next HTTP page and stop at total', (
      tester,
    ) async {
      final backend = FakeBackend()
        ..on('GET', '/api/me/attendances', (request) {
          final page = request.queryParameters['page'] as int;
          return (
            200,
            ok({
              'attendances': [
                for (var i = (page - 1) * 20; i < (page == 1 ? 20 : 21); i++)
                  _attendance(i),
              ],
              'page': page,
              'page_size': 20,
              'total': 21,
            }),
          );
        });
      final repository = StudentRecordsRepositoryImpl(
        StudentRecordsApiClient(fakeDio(backend)),
      );
      final cubit = StudentAttendanceCubit(repository);
      addTearDown(cubit.close);
      await tester.pumpWidget(
        studentApp(
          BlocProvider.value(
            value: cubit,
            child: const StudentAttendanceScreen(),
          ),
        ),
      );
      await tester.runAsync(cubit.load);
      await tester.pumpAndSettle();
      final more = find.text(
        lookupAppLocalizations(const Locale('vi')).studentAttendanceLoadMore,
      );
      await tester.scrollUntilVisible(more, 400);
      await tester.runAsync(() async {
        final done = cubit.stream.firstWhere((s) => !s.loadingMore);
        await tester.tap(more);
        await done;
      });
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Buổi 20'), 400);
      expect(find.text('Buổi 20'), findsOneWidget);
      expect(cubit.state.items, hasLength(21));
      expect(cubit.state.hasMore, isFalse);
      expect(more, findsNothing);
      expect(
        backend
            .callsTo('GET', '/api/me/attendances')
            .map((r) => r.queryParameters),
        [
          {'page': 1, 'page_size': 20},
          {'page': 2, 'page_size': 20},
        ],
      );
      expectNoRenderErrors(tester);
    });
  });
}
