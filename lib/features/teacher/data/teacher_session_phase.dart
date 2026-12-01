import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// Trạng thái buổi theo giờ (DONE-02/03). Mobile không ghi status lên server.
enum TeacherSessionPhase {
  unknown('Chưa rõ giờ'),
  projected('Dự kiến · chưa tạo buổi'),
  upcoming('Đã lên lịch'),
  soon('Sắp diễn ra'),
  live('Đang diễn ra'),
  done('Đã hoàn thành'),
  cancelled('Đã hủy');

  const TeacherSessionPhase(this.label);
  final String label;

  bool get started => this == live || this == done;
}

TeacherSessionPhase teacherSessionPhase({
  required Object? status,
  required Object? date,
  required Object? startTime,
  required Object? endTime,
  required DateTime now,
  bool projected = false,
}) {
  if (status == 'cancelled') return TeacherSessionPhase.cancelled;
  if (projected) return TeacherSessionPhase.projected;
  if (status == 'completed') return TeacherSessionPhase.done;
  final start = teacherSessionTime(date, startTime);
  final end = teacherSessionTime(date, endTime);
  if (start == null || end == null || !end.isAfter(start)) {
    return TeacherSessionPhase.unknown;
  }
  if (!now.isBefore(end)) return TeacherSessionPhase.done;
  if (!now.isBefore(start)) return TeacherSessionPhase.live;
  return start.difference(now) <= const Duration(hours: 24)
      ? TeacherSessionPhase.soon
      : TeacherSessionPhase.upcoming;
}

extension TeacherOccurrencePhase on TeacherOccurrence {
  TeacherSessionPhase phase(DateTime now) => teacherSessionPhase(
    status: json['status'],
    date: teacherDate(date),
    startTime: json['start_time'],
    endTime: json['end_time'],
    now: now,
    projected: projected,
  );
}

class TeacherAttendanceCounts {
  const TeacherAttendanceCounts({
    required this.total,
    this.present = 0,
    this.late = 0,
    this.excused = 0,
    this.absent = 0,
  });

  final int total;
  final int present;
  final int late;
  final int excused;
  final int absent;

  int get marked => present + late + excused + absent;
  int get missing => total - marked;
  bool get complete => missing <= 0;
}

/// Học viên vào lớp sau ngày học không bị tính là thiếu điểm danh.
TeacherAttendanceCounts teacherCountAttendance({
  required List<Map<String, dynamic>> roster,
  required List<Map<String, dynamic>> rows,
  required DateTime date,
}) {
  final statuses = {
    for (final row in rows) row['student_id']?.toString(): row['status'],
  };
  final day = DateTime(date.year, date.month, date.day);
  final ids = {
    for (final student in roster)
      if (student['student_id']?.toString() case final String id
          when statuses.containsKey(id) || !_joinedAfter(student, day))
        id,
  };
  int count(String status) => ids.where((id) => statuses[id] == status).length;
  return TeacherAttendanceCounts(
    total: ids.length,
    present: count('present'),
    late: count('late'),
    excused: count('excused'),
    absent: count('absent'),
  );
}

bool _joinedAfter(Map<String, dynamic> student, DateTime day) {
  final joined = DateTime.tryParse('${student['enrolled_at']}')?.toLocal();
  return joined != null &&
      DateTime(joined.year, joined.month, joined.day).isAfter(day);
}

Future<List<Map<String, dynamic>>> teacherClassRoster(
  TeacherApi api,
  String classId,
) => teacherAllPages(api, '/classes/$classId/students', 'students');
