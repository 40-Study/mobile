import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/session_detail/student_session_cubit.dart';
import 'package:study/features/student/data/models/schedule_item_model.dart';
import 'package:study/features/student/data/sessions/session_attendance_record.dart';
import 'package:study/features/student/presentation/schedule/student_session_detail_screen.dart';
import 'package:study/features/student/repository/session_checkin_repository.dart';

class _Repo implements SessionCheckInRepository {
  _Repo({this.record, this.checkInResult});

  SessionAttendanceRecord? record;
  ApiResult<SessionAttendanceRecord>? checkInResult;
  int checkIns = 0;

  @override
  Future<ApiResult<SessionAttendanceRecord?>> getMyAttendance(
    String sessionId, {
    DateTime? sessionDate,
  }) async => Result.success(record);

  @override
  Future<ApiResult<SessionAttendanceRecord>> checkIn(String sessionId) async {
    checkIns++;
    return checkInResult ??
        Result.success(
          SessionAttendanceRecord(
            sessionId: sessionId,
            checkInTime: DateTime(2026, 12, 3, 19, 3),
          ),
        );
  }

  @override
  Future<ApiResult<SessionAttendanceRecord>> checkOut(String sessionId) async =>
      Result.success(
        SessionAttendanceRecord(
          sessionId: sessionId,
          checkInTime: DateTime(2026, 12, 3, 19, 3),
          checkOutTime: DateTime(2026, 12, 3, 20, 28),
        ),
      );
}

final _item = ScheduleItemModel(
  id: 's1',
  sessionId: 's1',
  title: 'PY-12',
  type: 'class',
  startTime: DateTime(2026, 12, 3, 19),
  endTime: DateTime(2026, 12, 3, 20, 30),
  instructorName: 'Cô Thu Hà',
  location: '203',
);

void main() {
  setUpAll(() => initializeDateFormatting('vi'));

  group('StudentSessionDetailScreen', () {
    Future<void> pump(WidgetTester tester, _Repo repo, DateTime now) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: BlocProvider(
            create: (_) => StudentSessionCubit(repo, 's1')..load(),
            child: StudentSessionDetailScreen(item: _item, clock: () => now),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should check in and show the check-in time', (tester) async {
      final repo = _Repo();
      await pump(tester, repo, DateTime(2026, 12, 3, 19, 2));

      expect(find.text('Chưa điểm danh'), findsOneWidget);
      await tester.tap(find.byKey(const Key('session_check_in')));
      await tester.pumpAndSettle();

      expect(repo.checkIns, 1);
      expect(find.text('Đã check-in 19:03'), findsOneWidget);
      // Chưa gần hết giờ → chưa có nút check-out
      expect(find.byKey(const Key('session_check_out')), findsNothing);
    });

    testWidgets('should offer check-out near the end', (tester) async {
      final repo = _Repo(
        record: SessionAttendanceRecord(
          sessionId: 's1',
          checkInTime: DateTime(2026, 12, 3, 19, 3),
        ),
      );
      await pump(tester, repo, DateTime(2026, 12, 3, 20, 20));

      expect(find.byKey(const Key('session_check_out')), findsOneWidget);
    });

    testWidgets('should hide actions outside the session day', (tester) async {
      await pump(tester, _Repo(), DateTime(2026, 12, 4, 19));

      expect(find.byKey(const Key('session_check_in')), findsNothing);
      expect(find.byKey(const Key('session_check_out')), findsNothing);
    });

    testWidgets('should report closed session on 409', (tester) async {
      final repo = _Repo(
        checkInResult: const Result.failure(
          ServerFailure(statusCode: 409, message: 'x'),
        ),
      );
      await pump(tester, repo, DateTime(2026, 12, 3, 19));

      await tester.tap(find.byKey(const Key('session_check_in')));
      await tester.pumpAndSettle();

      expect(find.text('Buổi này đã đóng điểm danh'), findsOneWidget);
      expect(find.text('Chưa điểm danh'), findsOneWidget);
    });
  });
}
