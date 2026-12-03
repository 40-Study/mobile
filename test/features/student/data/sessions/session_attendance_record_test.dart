import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/sessions/session_attendance_record.dart';

void main() {
  group('sessionCheckAction', () {
    final start = DateTime(2026, 12, 3, 19);
    final end = DateTime(2026, 12, 3, 20, 30);

    SessionCheckAction at(DateTime now, [SessionAttendanceRecord? record]) =>
        sessionCheckAction(start: start, end: end, now: now, record: record);

    test('should offer check-in from 15 minutes before start', () {
      expect(at(DateTime(2026, 12, 3, 18, 44)), SessionCheckAction.none);
      expect(at(DateTime(2026, 12, 3, 18, 45)), SessionCheckAction.checkIn);
      expect(at(DateTime(2026, 12, 3, 20, 31)), SessionCheckAction.none);
    });

    test('should offer check-out only near the end after check-in', () {
      final record = SessionAttendanceRecord(
        sessionId: 's',
        checkInTime: DateTime(2026, 12, 3, 19, 3),
      );
      expect(
        at(DateTime(2026, 12, 3, 19, 30), record),
        SessionCheckAction.none,
      );
      expect(
        at(DateTime(2026, 12, 3, 20, 15), record),
        SessionCheckAction.checkOut,
      );
      expect(at(DateTime(2026, 12, 3, 21, 1), record), SessionCheckAction.none);
    });

    test('should hide actions on another day or when cancelled', () {
      expect(at(DateTime(2026, 12, 4, 19)), SessionCheckAction.none);
      expect(
        sessionCheckAction(
          start: start,
          end: end,
          now: DateTime(2026, 12, 3, 19),
          record: null,
          cancelled: true,
        ),
        SessionCheckAction.none,
      );
    });

    test('tryParse should read backend check-in/out times', () {
      final record = SessionAttendanceRecord.tryParse({
        'session_id': 's1',
        'status': 'present',
        'check_in_time': '2026-12-03T12:03:00Z',
        'check_out_time': null,
      })!;
      expect(record.checkInTime, DateTime.utc(2026, 12, 3, 12, 3).toLocal());
      expect(record.checkOutTime, isNull);
    });
  });
}
