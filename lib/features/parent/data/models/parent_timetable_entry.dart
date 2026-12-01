import 'package:equatable/equatable.dart';

/// Một dòng lịch lặp tuần từ `GET /parent/children/:id/timetable`.
class ParentTimetableEntry extends Equatable {
  const ParentTimetableEntry({
    required this.scheduleId,
    required this.className,
    required this.weekday,
    required this.startTime,
    required this.endTime,
    this.room,
    this.teacherName,
    this.organizationName,
    this.effectiveFrom,
    this.effectiveUntil,
  });

  /// null khi không phải lịch lặp (buổi livestream cụ thể) hoặc thiếu field.
  static ParentTimetableEntry? fromJson(Map<String, dynamic> json) {
    final scheduleId = json['schedule_id'];
    final dow = json['day_of_week'];
    final start = _hhmm(json['start_time']);
    final end = _hhmm(json['end_time']);
    // Buổi livestream (session_id) => [ParentTimetableLiveSession.fromJson]
    if (scheduleId is! String || json['session_id'] != null) return null;
    if (dow is! num || dow < 0 || dow > 6 || start == null || end == null) {
      return null;
    }
    return ParentTimetableEntry(
      scheduleId: scheduleId,
      className: _text(json['class_name']) ?? '',
      // Backend 0=CN..6=T7 => DateTime.weekday 1=T2..7=CN
      weekday: dow == 0 ? DateTime.sunday : dow.toInt(),
      startTime: start,
      endTime: end,
      room: _text(json['room']),
      teacherName: _text(json['teacher_name']),
      organizationName: _text(json['organization_name']),
      effectiveFrom: _day(json['effective_from']),
      effectiveUntil: _day(json['effective_until']),
    );
  }

  final String scheduleId;
  final String className;
  final int weekday;
  // "HH:mm"
  final String startTime;
  final String endTime;
  final String? room;
  final String? teacherName;
  final String? organizationName;
  final DateTime? effectiveFrom;
  // Ngày cuối còn hiệu lực (gồm cả ngày đó)
  final DateTime? effectiveUntil;

  /// Lịch đã hết hạn trước [today] (ngày VN) thì không hiện.
  bool isActiveOn(DateTime today) {
    final until = effectiveUntil;
    if (until == null) return true;
    return !DateTime(
      until.year,
      until.month,
      until.day,
    ).isBefore(DateTime(today.year, today.month, today.day));
  }

  static String? _text(Object? v) =>
      v is String && v.trim().isNotEmpty ? v.trim() : null;

  static String? _hhmm(Object? v) {
    if (v is! String) return null;
    final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(v.trim());
    if (m == null) return null;
    return '${m.group(1)!.padLeft(2, '0')}:${m.group(2)}';
  }

  static DateTime? _day(Object? v) {
    if (v is! String) return null;
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(v);
    if (m == null) return null;
    return DateTime(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }

  @override
  List<Object?> get props => [
    scheduleId,
    className,
    weekday,
    startTime,
    endTime,
    room,
    teacherName,
    organizationName,
    effectiveFrom,
    effectiveUntil,
  ];
}

/// Buổi livestream của lớp có ngày cụ thể; `/schedule` không trả loại này.
class ParentTimetableLiveSession extends Equatable {
  const ParentTimetableLiveSession({
    required this.sessionId,
    required this.className,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.topic,
    this.status = 'scheduled',
  });

  static ParentTimetableLiveSession? fromJson(Map<String, dynamic> json) {
    final id = json['session_id'];
    final date = ParentTimetableEntry._day(json['date']);
    final start = ParentTimetableEntry._hhmm(json['start_time']);
    final end = ParentTimetableEntry._hhmm(json['end_time']);
    if (id is! String || date == null || start == null || end == null) {
      return null;
    }
    return ParentTimetableLiveSession(
      sessionId: id,
      className: ParentTimetableEntry._text(json['class_name']) ?? '',
      date: date,
      startTime: start,
      endTime: end,
      topic: ParentTimetableEntry._text(json['topic']),
      status: ParentTimetableEntry._text(json['status']) ?? 'scheduled',
    );
  }

  final String sessionId;
  final String className;
  // Ngày VN (backend đã đổi sang +7)
  final DateTime date;
  final String startTime;
  final String endTime;
  final String? topic;
  // scheduled | in_progress | completed
  final String status;

  bool isUpcomingOn(DateTime today) =>
      status != 'completed' &&
      !date.isBefore(DateTime(today.year, today.month, today.day));

  @override
  List<Object?> get props => [
    sessionId,
    className,
    date,
    startTime,
    endTime,
    topic,
    status,
  ];
}

/// Quyền xem TKB của 1 con (403 phân theo `code` backend).
enum ParentTimetableAccess { allowed, permissionDenied, notLinked }

/// Kết quả thời khoá biểu của 1 con.
class ParentChildTimetable extends Equatable {
  const ParentChildTimetable({
    required this.childId,
    this.entries = const [],
    this.liveSessions = const [],
    this.access = ParentTimetableAccess.allowed,
  });

  final String childId;
  final List<ParentTimetableEntry> entries;
  final List<ParentTimetableLiveSession> liveSessions;
  final ParentTimetableAccess access;

  bool get denied => access != ParentTimetableAccess.allowed;

  @override
  List<Object?> get props => [childId, entries, liveSessions, access];
}
