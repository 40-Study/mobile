import 'package:equatable/equatable.dart';

enum ChildAttendanceStatus { present, absent, late, excused, unknown }

ChildAttendanceStatus parseChildAttendanceStatus(Object? raw) => switch (raw) {
  'present' => ChildAttendanceStatus.present,
  'absent' => ChildAttendanceStatus.absent,
  'late' => ChildAttendanceStatus.late,
  'excused' => ChildAttendanceStatus.excused,
  _ => ChildAttendanceStatus.unknown,
};

/// Đọc phần `YYYY-MM-DD` (date RFC3339 0h UTC) → DateTime local không giờ.
DateTime? parseDayOnly(Object? raw) {
  if (raw is! String || raw.length < 10) return null;
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(raw);
  if (match == null) return null;
  final y = int.parse(match.group(1)!);
  final m = int.parse(match.group(2)!);
  final d = int.parse(match.group(3)!);
  if (m < 1 || m > 12 || d < 1 || d > 31) return null;
  return DateTime(y, m, d);
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

int _int(Object? value) => value is num ? value.toInt() : 0;

class ChildAttendanceRecord extends Equatable {
  const ChildAttendanceRecord({
    required this.id,
    required this.status,
    this.classId,
    this.className,
    this.sessionNumber = 0,
    this.date,
    this.checkInTime,
    this.lateMinutes = 0,
  });

  final String id;
  final ChildAttendanceStatus status;
  final String? classId;
  final String? className;
  final int sessionNumber;
  final DateTime? date;

  /// `HH:mm` giờ VN, backend đã đổi sẵn.
  final String? checkInTime;
  final int lateMinutes;

  static ChildAttendanceRecord? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    if (id == null) return null;
    return ChildAttendanceRecord(
      id: id,
      status: parseChildAttendanceStatus(raw['status']),
      classId: _text(raw['class_id']),
      className: _text(raw['class_name']),
      sessionNumber: _int(raw['session_number']),
      date: parseDayOnly(raw['date']),
      checkInTime: _text(raw['check_in_time']),
      lateMinutes: _int(raw['late_minutes']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    status,
    classId,
    className,
    sessionNumber,
    date,
    checkInTime,
    lateMinutes,
  ];
}

class ChildAttendanceStats extends Equatable {
  const ChildAttendanceStats({
    this.totalSessions = 0,
    this.presentCount = 0,
    this.absentCount = 0,
    this.lateCount = 0,
    this.excusedCount = 0,
    this.attendanceRate = 0,
  });

  final int totalSessions;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final int excusedCount;

  /// Phần trăm 0–100 (có mặt + trễ) / tổng.
  final double attendanceRate;

  static ChildAttendanceStats fromJson(Object? raw) {
    if (raw is! Map) return const ChildAttendanceStats();
    final rate = raw['attendance_rate'];
    return ChildAttendanceStats(
      totalSessions: _int(raw['total_sessions']),
      presentCount: _int(raw['present_count']),
      absentCount: _int(raw['absent_count']),
      lateCount: _int(raw['late_count']),
      excusedCount: _int(raw['excused_count']),
      attendanceRate: rate is num ? rate.toDouble().clamp(0, 100) : 0,
    );
  }

  @override
  List<Object?> get props => [
    totalSessions,
    presentCount,
    absentCount,
    lateCount,
    excusedCount,
    attendanceRate,
  ];
}

class ChildAttendancePage extends Equatable {
  ChildAttendancePage({
    required List<ChildAttendanceRecord> records,
    required this.stats,
    required this.total,
    required this.page,
    required this.pageSize,
  }) : records = List.unmodifiable(records);

  final List<ChildAttendanceRecord> records;
  final ChildAttendanceStats stats;
  final int total;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => [records, stats, total, page, pageSize];
}
