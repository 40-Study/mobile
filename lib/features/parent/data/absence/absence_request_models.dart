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
    this.className,
    this.sessionNumber = 0,
    this.sessionDate,
    this.startTime = '',
    this.endTime = '',
    this.reason = '',
    this.reviewNote,
    this.createdAt,
  });

  final String id;
  final String sessionId;
  final AbsenceRequestStatus status;
  final String? className;
  final int sessionNumber;
  final DateTime? sessionDate;
  final String startTime;
  final String endTime;
  final String reason;
  final String? reviewNote;
  final DateTime? createdAt;

  bool get isPending => status == AbsenceRequestStatus.pending;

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
      className: _text(raw['class_name']),
      sessionNumber: number is num ? number.toInt() : 0,
      sessionDate: parseDayOnly(raw['session_date']),
      startTime: _hhmm(raw['start_time']),
      endTime: _hhmm(raw['end_time']),
      reason: _text(raw['reason']) ?? '',
      reviewNote: _text(raw['review_note']),
      createdAt: DateTime.tryParse('${raw['created_at']}'),
    );
  }

  @override
  List<Object?> get props => [
    id,
    sessionId,
    status,
    className,
    sessionNumber,
    sessionDate,
    startTime,
    endTime,
    reason,
    reviewNote,
    createdAt,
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
    this.isPast = false,
  });

  final String id;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String? className;
  final int sessionNumber;
  final String? topic;

  /// Buổi đã bắt đầu (vẫn cho chọn, gắn nhãn "đã diễn ra" như web).
  final bool isPast;

  AbsenceSessionOption copyWith({bool? isPast}) => AbsenceSessionOption(
    id: id,
    date: date,
    startTime: startTime,
    endTime: endTime,
    className: className,
    sessionNumber: sessionNumber,
    topic: topic,
    isPast: isPast ?? this.isPast,
  );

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

  /// Đã bắt đầu theo giờ VN; thiếu giờ thì không coi là đã qua.
  bool hasStarted(DateTime now) {
    final start = startsAtUtc;
    return start != null && !start.isAfter(now.toUtc());
  }

  /// Mục `entries[]` của /timetable; bỏ mục không có buổi cụ thể hoặc đã huỷ.
  static AbsenceSessionOption? tryParseTimetable(Object? raw) {
    if (raw is! Map || raw['status'] == 'cancelled') return null;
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
    isPast,
  ];
}
