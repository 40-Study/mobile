import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/teacher/data/teacher_session_phase.dart';

TeacherSessionPhase _at(
  DateTime now, {
  String status = 'scheduled',
  Object? start = '18:30:00',
  Object? end = '20:00:00',
  bool projected = false,
}) => teacherSessionPhase(
  status: status,
  date: '2026-11-27',
  startTime: start,
  endTime: end,
  now: now,
  projected: projected,
);

void main() {
  group('teacherSessionPhase', () {
    test('should switch exactly at 24 hours, start and end', () {
      expect(
        _at(DateTime(2026, 11, 26, 18, 29, 59)),
        TeacherSessionPhase.upcoming,
      );
      expect(_at(DateTime(2026, 11, 26, 18, 30)), TeacherSessionPhase.soon);
      expect(_at(DateTime(2026, 11, 27, 18, 29, 59)), TeacherSessionPhase.soon);
      expect(_at(DateTime(2026, 11, 27, 18, 30)), TeacherSessionPhase.live);
      expect(_at(DateTime(2026, 11, 27, 19, 59, 59)), TeacherSessionPhase.live);
      expect(_at(DateTime(2026, 11, 27, 20)), TeacherSessionPhase.done);
    });

    test('should keep cancelled and projected sessions after their end', () {
      final later = DateTime(2026, 12);
      expect(_at(later, status: 'cancelled'), TeacherSessionPhase.cancelled);
      expect(_at(later, projected: true), TeacherSessionPhase.projected);
    });

    test('should never infer completion from missing or invalid times', () {
      final later = DateTime(2026, 12);
      expect(_at(later, end: null), TeacherSessionPhase.unknown);
      expect(_at(later, start: '99:00'), TeacherSessionPhase.unknown);
      expect(_at(later, end: '18:00'), TeacherSessionPhase.unknown);
      expect(_at(later, end: null, status: 'completed').label, 'Đã hoàn thành');
    });
  });

  group('teacherCountAttendance', () {
    test('should count partial marks and ignore later enrolments', () {
      final counts = teacherCountAttendance(
        roster: [
          {'student_id': 'a', 'enrolled_at': '2026-01-01'},
          {'student_id': 'b'},
          {'student_id': 'c', 'enrolled_at': '2026-11-28'},
        ],
        rows: [
          {'student_id': 'a', 'status': 'late'},
        ],
        date: DateTime(2026, 11, 27),
      );
      expect(counts.total, 2);
      expect(counts.marked, 1);
      expect(counts.missing, 1);
      expect(counts.complete, isFalse);
    });

    test('should not treat an unknown status as marked', () {
      final counts = teacherCountAttendance(
        roster: [
          {'student_id': 'a'},
        ],
        rows: [
          {'student_id': 'a', 'status': 'other'},
        ],
        date: DateTime(2026, 11, 27),
      );
      expect(counts.missing, 1);
    });
  });
}
