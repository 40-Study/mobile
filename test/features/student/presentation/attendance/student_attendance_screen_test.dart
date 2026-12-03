import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/attendance/student_attendance_cubit.dart';
import 'package:study/features/student/data/models/student_attendance.dart';
import 'package:study/features/student/presentation/attendance/student_attendance_screen.dart';
import 'package:study/features/student/repository/student_records_repository.dart';
import 'package:study/l10n/app_localizations.dart';

class _Repository extends Mock implements StudentRecordsRepository {}

Future<void> _pump(
  WidgetTester tester,
  _Repository repository,
  StudentAttendanceCubit cubit,
  String locale,
) => tester.pumpWidget(
  MaterialApp(
    locale: Locale(locale),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: RepositoryProvider<StudentRecordsRepository>.value(
      value: repository,
      child: BlocProvider.value(
        value: cubit,
        child: const StudentAttendanceScreen(),
      ),
    ),
  ),
);

void main() {
  group('StudentAttendanceScreen', () {
    testWidgets('class summary should count late as attended, not excused', (
      tester,
    ) async {
      final repository = _Repository();
      StudentAttendance row(String id, StudentAttendanceStatus s) =>
          StudentAttendance(
            id: id,
            sessionId: id,
            className: 'Math',
            sessionTitle: 'S$id',
            status: s,
          );
      when(() => repository.getMyAttendances(page: 1)).thenAnswer(
        (_) async => Result.success(
          StudentAttendancePage(
            items: [
              row('1', StudentAttendanceStatus.present),
              row('2', StudentAttendanceStatus.late),
              row('3', StudentAttendanceStatus.excused),
              row('4', StudentAttendanceStatus.absent),
            ],
            page: 1,
            pageSize: 20,
            total: 4,
          ),
        ),
      );
      final cubit = StudentAttendanceCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      await _pump(tester, repository, cubit, 'vi');
      await tester.pumpAndSettle();
      expect(find.text('2/4'), findsOneWidget);
    });
    for (final locale in ['vi', 'en']) {
      testWidgets('should render $locale empty state and refresh', (
        tester,
      ) async {
        final repository = _Repository();
        when(() => repository.getMyAttendances(page: 1)).thenAnswer(
          (_) async => Result.success(
            StudentAttendancePage(items: [], page: 1, pageSize: 20, total: 0),
          ),
        );
        final cubit = StudentAttendanceCubit(repository);
        addTearDown(cubit.close);
        await cubit.load();
        await _pump(tester, repository, cubit, locale);
        await tester.pumpAndSettle();
        expect(
          find.text(locale == 'vi' ? 'Chuyên cần' : 'Attendance'),
          findsOneWidget,
        );
        expect(
          find.text(
            locale == 'vi'
                ? 'Chưa có buổi học nào được điểm danh.'
                : 'No attendance records yet.',
          ),
          findsOneWidget,
        );
        await tester.drag(find.byType(ListView), const Offset(0, 400));
        await tester.pumpAndSettle();
        verify(() => repository.getMyAttendances(page: 1)).called(2);
      });
      testWidgets('should render $locale failure and retry', (tester) async {
        final repository = _Repository();
        var calls = 0;
        when(() => repository.getMyAttendances(page: 1)).thenAnswer(
          (_) async => ++calls == 1
              ? const Result.failure(
                  UnauthorizedFailure('secret backend error'),
                )
              : Result.success(
                  StudentAttendancePage(
                    items: [],
                    page: 1,
                    pageSize: 20,
                    total: 0,
                  ),
                ),
        );
        final cubit = StudentAttendanceCubit(repository);
        addTearDown(cubit.close);
        await cubit.load();
        await _pump(tester, repository, cubit, locale);
        await tester.pumpAndSettle();
        expect(find.text('secret backend error'), findsNothing);
        expect(cubit.state.status, StudentAttendanceLoadStatus.failure);
        final l10n = AppLocalizations.of(
          tester.element(find.byType(StudentAttendanceScreen)),
        )!;
        expect(find.text(l10n.studentSessionExpired), findsOneWidget);
        await tester.tap(find.text(l10n.tryAgainButton));
        await tester.pumpAndSettle();
        expect(cubit.state.status, StudentAttendanceLoadStatus.success);
        expect(
          find.text(
            locale == 'vi'
                ? 'Chưa có buổi học nào được điểm danh.'
                : 'No attendance records yet.',
          ),
          findsOneWidget,
        );
      });
      testWidgets('should render $locale server records', (tester) async {
        final repository = _Repository();
        when(() => repository.getMyAttendances(page: 1)).thenAnswer(
          (_) async => Result.success(
            StudentAttendancePage(
              items: [
                const StudentAttendance(
                  id: 'a',
                  sessionId: 's',
                  className: 'Math',
                  sessionTitle: 'Algebra',
                  status: StudentAttendanceStatus.excused,
                ),
              ],
              page: 1,
              pageSize: 20,
              total: 1,
            ),
          ),
        );
        final cubit = StudentAttendanceCubit(repository);
        addTearDown(cubit.close);
        await cubit.load();
        await _pump(tester, repository, cubit, locale);
        await tester.pumpAndSettle();
        expect(find.text('Math'), findsOneWidget);
        expect(find.text('Algebra'), findsOneWidget);
        expect(
          find.text(locale == 'vi' ? 'Có phép' : 'Excused'),
          findsOneWidget,
        );
      });
    }
  });
}
