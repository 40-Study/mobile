import 'package:equatable/equatable.dart';

enum StudentAttendanceStatus { present, absent, late, excused, unknown }

class StudentAttendance extends Equatable {
  const StudentAttendance({
    required this.id,
    required this.sessionId,
    required this.status,
    this.className,
    this.sessionTitle,
    this.sessionStartTime,
    this.lateMinutes,
    this.note,
  });

  final String id;
  final String sessionId;
  final StudentAttendanceStatus status;
  final String? className;
  final String? sessionTitle;
  final DateTime? sessionStartTime;
  final int? lateMinutes;
  final String? note;

  static StudentAttendance? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final sessionId = _text(raw['session_id']);
    if (id == null || sessionId == null) return null;
    return StudentAttendance(
      id: id,
      sessionId: sessionId,
      status: switch (raw['status']) {
        'present' => StudentAttendanceStatus.present,
        'absent' => StudentAttendanceStatus.absent,
        'late' => StudentAttendanceStatus.late,
        'excused' => StudentAttendanceStatus.excused,
        _ => StudentAttendanceStatus.unknown,
      },
      className: _text(raw['class_name']),
      sessionTitle: _text(raw['session_title']),
      sessionStartTime: DateTime.tryParse('${raw['session_start_time']}'),
      lateMinutes: raw['late_minutes'] is int
          ? raw['late_minutes'] as int
          : null,
      note: _text(raw['note']),
    );
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [
    id,
    sessionId,
    status,
    className,
    sessionTitle,
    sessionStartTime,
    lateMinutes,
    note,
  ];
}

class StudentAttendancePage extends Equatable {
  StudentAttendancePage({
    required List<StudentAttendance> items,
    required this.page,
    required this.pageSize,
    required this.total,
  }) : items = List.unmodifiable(items);

  final List<StudentAttendance> items;
  final int page;
  final int pageSize;
  final int total;
  bool get hasMore => page * pageSize < total;

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [items, page, pageSize, total];
}
