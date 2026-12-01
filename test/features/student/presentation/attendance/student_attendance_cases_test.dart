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

import '../../../../integration/student/support/student_it_harness.dart';

class _Repository extends Mock implements StudentRecordsRepository {}

void main() {
  group(
    'StudentAttendanceScreen',
    () {
      testWidgets(
        'should retry failed refresh from page one when all pages were loaded',
        (tester) async {
          final repository = _Repository();
          var calls = 0;
          when(() => repository.getMyAttendances(page: 1)).thenAnswer((
            _,
          ) async {
            calls++;
            if (calls == 2) return const Result.failure(NetworkFailure());
            return Result.success(
              StudentAttendancePage(
                items: const [
                  StudentAttendance(
                    id: 'a',
                    sessionId: 's',
                    status: StudentAttendanceStatus.present,
                  ),
                ],
                page: 1,
                pageSize: 20,
                total: 1,
              ),
            );
          });
          final cubit = StudentAttendanceCubit(repository);
          addTearDown(cubit.close);
          await cubit.load();
          await tester.pumpWidget(
            studentApp(
              BlocProvider.value(
                value: cubit,
                child: const StudentAttendanceScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester
              .widget<RefreshIndicator>(find.byType(RefreshIndicator))
              .onRefresh();
          await tester.pumpAndSettle();
          await tester.tap(
            find.text(
              lookupAppLocalizations(const Locale('vi')).tryAgainButton,
            ),
          );
          await tester.pumpAndSettle();
          expect(calls, 3);
          expect(cubit.state.failure, isNull);
        },
      );
    },
  );
}
