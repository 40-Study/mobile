import 'package:equatable/equatable.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';

enum AbsenceRequestStatus { pending, approved, rejected, cancelled, unknown }

extension AbsenceRequestStatusApi on AbsenceRequestStatus {
  /// Giá trị gửi lên query `status`; null = không lọc.
  String? get apiValue => switch (this) {
    AbsenceRequestStatus.pending => 'pending',
    AbsenceRequestStatus.approved => 'approved',
    AbsenceRequestStatus.rejected => 'rejected',
    AbsenceRequestStatus.cancelled => 'cancelled',
    AbsenceRequestStatus.unknown => null,
  };
}

AbsenceRequestStatus parseAbsenceRequestStatus(Object? raw) => switch (raw) {
  'pending' => AbsenceRequestStatus.pending,
  'approved' => AbsenceRequestStatus.approved,
  'rejected' => AbsenceRequestStatus.rejected,
  'cancelled' => AbsenceRequestStatus.cancelled,
  _ => AbsenceRequestStatus.unknown,
};

/// Người gửi đơn (`requester_role`): phụ huynh hoặc con tự gửi.
enum AbsenceRequesterRole { parent, student, unknown }

AbsenceRequesterRole parseAbsenceRequesterRole(Object? raw) => switch (raw) {
  'PARENT' => AbsenceRequesterRole.parent,
  'STUDENT' => AbsenceRequesterRole.student,
  _ => AbsenceRequesterRole.unknown,
};

/// 422 khi xin phép buổi đã tới giờ bắt đầu.
const String kErrSessionAlreadyStarted = 'ERR_SESSION_ALREADY_STARTED';

/// Lý do tối đa theo backend (`max=1000`).
const int kAbsenceReasonMaxLength = 1000;

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

String _hhmm(Object? value) {
  final text = _text(value);
  if (text == null) return '';
  return text.length >= 5 ? text.substring(0, 5) : text;
}

class AbsenceRequest extends Equatable {
  const AbsenceRequest({
    required this.id,
    required this.sessionId,
    required this.status,
    this.classId,
    this.className,
    this.sessionNumber = 0,
    this.sessionDate,
    this.startTime = '',
    this.endTime = '',
    this.reason = '',
    this.reviewNote,
    this.createdAt,
    this.requesterId,
    this.requesterRole = AbsenceRequesterRole.unknown,
    this.requesterName,
  });

  final String id;
  final String sessionId;
  final AbsenceRequestStatus status;

  /// Khớp với bản ghi điểm danh (class_id + ngày).
  final String? classId;
  final String? className;
  final int sessionNumber;
  final DateTime? sessionDate;
  final String startTime;
  final String endTime;
  final String reason;
  final String? reviewNote;
  final DateTime? createdAt;
  final String? requesterId;
  final AbsenceRequesterRole requesterRole;
  final String? requesterName;

  bool get isPending => status == AbsenceRequestStatus.pending;

  /// Đơn con tự gửi: phụ huynh chỉ xem (huỷ → 403 ERR_ABSENCE_NOT_REQUESTER).
  bool get isFiledByStudent => requesterRole == AbsenceRequesterRole.student;

  /// Phụ huynh huỷ được: đơn còn chờ duyệt và không phải con tự gửi.
  bool get canParentCancel => isPending && !isFiledByStudent;

  /// Đơn còn hiệu lực chặn gửi đơn mới cho cùng buổi.
  bool get isActive =>
      status == AbsenceRequestStatus.pending ||
      status == AbsenceRequestStatus.approved;

  static AbsenceRequest? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final sessionId = _text(raw['session_id']);
    if (id == null || sessionId == null) return null;
    final number = raw['session_number'];
    return AbsenceRequest(
      id: id,
      sessionId: sessionId,
      status: parseAbsenceRequestStatus(raw['status']),
      classId: _text(raw['class_id']),
      className: _text(raw['class_name']),
      sessionNumber: number is num ? number.toInt() : 0,
      sessionDate: parseDayOnly(raw['session_date']),
      startTime: _hhmm(raw['start_time']),
      endTime: _hhmm(raw['end_time']),
      reason: _text(raw['reason']) ?? '',
      reviewNote: _text(raw['review_note']),
      createdAt: DateTime.tryParse('${raw['created_at']}'),
      requesterId: _text(raw['requester_id']),
      requesterRole: parseAbsenceRequesterRole(raw['requester_role']),
      requesterName: _text(raw['requester_name']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    sessionId,
    status,
    classId,
    className,
    sessionNumber,
    sessionDate,
    startTime,
    endTime,
    reason,
    reviewNote,
    createdAt,
    requesterId,
    requesterRole,
    requesterName,
  ];
}

class AbsenceRequestPage extends Equatable {
  AbsenceRequestPage({
    required List<AbsenceRequest> items,
    required this.total,
    required this.page,
    required this.pageSize,
  }) : items = List.unmodifiable(items);

  final List<AbsenceRequest> items;
  final int total;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => [items, total, page, pageSize];
}

/// Buổi có thể xin phép: `upcoming_sessions` của /schedule + buổi tuần này từ /timetable.
class AbsenceSessionOption extends Equatable {
  const AbsenceSessionOption({
    required this.id,
    required this.date,
    required this.startTime,
    this.endTime = '',
    this.className,
    this.sessionNumber = 0,
    this.topic,
    this.classId,
    this.isCancelled = false,
  });

  final String id;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String? className;
  final int sessionNumber;
  final String? topic;

  /// Khớp bản ghi điểm danh (class_id + ngày) → buổi.
  final String? classId;

  /// Buổi bị huỷ: backend trả ERR_SESSION_CANCELLED → khoá chọn.
  final bool isCancelled;

  /// Thời điểm bắt đầu (giờ VN, UTC+7) quy về UTC.
  DateTime? get startsAtUtc {
    final parts = startTime.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      h,
      m,
    ).subtract(const Duration(hours: 7));
  }

  /// Đã tới giờ bắt đầu theo giờ VN (backend 422 ERR_SESSION_ALREADY_STARTED).
  /// Thiếu giờ thì như backend: từ ngày của buổi trở đi coi là đã bắt đầu.
  bool hasStarted(DateTime now) {
    final start = startsAtUtc;
    if (start != null) return !start.isAfter(now.toUtc());
    final vn = now.toUtc().add(const Duration(hours: 7));
    final today = DateTime.utc(vn.year, vn.month, vn.day);
    return !DateTime.utc(date.year, date.month, date.day).isAfter(today);
  }

  /// Mục `entries[]` của /timetable; bỏ mục không có buổi cụ thể, giữ buổi huỷ để khoá.
  static AbsenceSessionOption? tryParseTimetable(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['session_id']);
    final date = parseDayOnly(raw['date']);
    if (id == null || date == null) return null;
    return AbsenceSessionOption(
      id: id,
      date: date,
      startTime: _hhmm(raw['start_time']),
      endTime: _hhmm(raw['end_time']),
      className: _text(raw['class_name']),
      topic: _text(raw['topic']),
      classId: _text(raw['class_id']),
      isCancelled: raw['status'] == 'cancelled',
    );
  }

  /// Mục `sessions[]` của /classes/:classId (start_time RFC3339) → giờ VN.
  static AbsenceSessionOption? tryParseClassSession(
    Object? raw, {
    required String classId,
    String? className,
  }) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final start = DateTime.tryParse(_text(raw['start_time']) ?? '');
    if (id == null || start == null) return null;
    final end = DateTime.tryParse(_text(raw['end_time']) ?? '');
    DateTime vn(DateTime t) => t.toUtc().add(const Duration(hours: 7));
    String two(int v) => v.toString().padLeft(2, '0');
    String hhmm(DateTime t) => '${two(t.hour)}:${two(t.minute)}';
    final s = vn(start);
    return AbsenceSessionOption(
      id: id,
      date: DateTime(s.year, s.month, s.day),
      startTime: hhmm(s),
      endTime: end == null ? '' : hhmm(vn(end)),
      className: className,
      topic: _text(raw['title']),
      classId: classId,
      isCancelled: raw['status'] == 'cancelled',
    );
  }

  static AbsenceSessionOption? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final date = parseDayOnly(raw['date']);
    if (id == null || date == null) return null;
    final number = raw['session_number'];
    return AbsenceSessionOption(
      id: id,
      date: date,
      startTime: _hhmm(raw['start_time']),
      endTime: _hhmm(raw['end_time']),
      className: _text(raw['class_name']),
      sessionNumber: number is num ? number.toInt() : 0,
      topic: _text(raw['topic']),
      classId: _text(raw['class_id']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    date,
    startTime,
    endTime,
    className,
    sessionNumber,
    topic,
    classId,
    isCancelled,
  ];
}
