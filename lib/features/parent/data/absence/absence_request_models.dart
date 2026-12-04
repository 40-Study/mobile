import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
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

/// 409 khi có cảnh báo nghỉ nhiều mà người gửi chưa xác nhận (kèm
/// absence_stats).
const String kErrAbsenceConfirmRequired = 'ERR_ABSENCE_CONFIRM_REQUIRED';

/// Lý do tối đa theo backend (`max=1000`).
const int kAbsenceReasonMaxLength = 1000;

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

String _hhmm(Object? value) {
  final text = _text(value);
  if (text == null) return '';
  return text.length >= 5 ? text.substring(0, 5) : text;
}

int _int(Object? value) => value is num ? value.toInt() : 0;

/// Mã cảnh báo nghỉ nhiều (`warnings[].code`).
enum AbsenceWarningCode { monthly, classRate, consecutive, unknown }

AbsenceWarningCode parseAbsenceWarningCode(Object? raw) => switch (raw) {
  'MONTHLY_ABSENCES' => AbsenceWarningCode.monthly,
  'CLASS_ABSENCE_RATE' => AbsenceWarningCode.classRate,
  'CONSECUTIVE_ABSENCES' => AbsenceWarningCode.consecutive,
  _ => AbsenceWarningCode.unknown,
};

/// Một cảnh báo; [message] là câu tiếng Việt của backend (dự phòng mã lạ).
class AbsenceWarning extends Equatable {
  const AbsenceWarning({required this.code, this.message = ''});

  final AbsenceWarningCode code;
  final String message;

  @override
  List<Object?> get props => [code, message];
}

/// Thống kê vắng tính CẢ buổi đang xin (`absence_stats`); chỉ cảnh báo,
/// không chặn.
class AbsenceStats extends Equatable {
  const AbsenceStats({
    this.month = '',
    this.monthAbsences = 0,
    this.classSessions = 0,
    this.classAbsences = 0,
    this.classAbsenceRate = 0,
    this.consecutiveAbsences = 0,
    this.warnings = const [],
  });

  /// `YYYY-MM` của buổi đang xin.
  final String month;
  final int monthAbsences;
  final int classSessions;
  final int classAbsences;

  /// 0..1.
  final double classAbsenceRate;
  final int consecutiveAbsences;
  final List<AbsenceWarning> warnings;

  bool get hasWarnings => warnings.isNotEmpty;

  /// Số tháng (1..12) từ [month]; 0 nếu sai định dạng.
  int get monthNumber {
    final parts = month.split('-');
    return parts.length == 2 ? int.tryParse(parts[1]) ?? 0 : 0;
  }

  static AbsenceStats? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final rate = raw['class_absence_rate'];
    final warnings = raw['warnings'];
    return AbsenceStats(
      month: _text(raw['month']) ?? '',
      monthAbsences: _int(raw['month_absences']),
      classSessions: _int(raw['class_sessions']),
      classAbsences: _int(raw['class_absences']),
      classAbsenceRate: rate is num ? rate.toDouble() : 0,
      consecutiveAbsences: _int(raw['consecutive_absences']),
      warnings: List.unmodifiable(<AbsenceWarning>[
        if (warnings is List)
          for (final w in warnings)
            if (w is Map)
              AbsenceWarning(
                code: parseAbsenceWarningCode(w['code']),
                message: _text(w['message']) ?? '',
              ),
      ]),
    );
  }

  @override
  List<Object?> get props => [
    month,
    monthAbsences,
    classSessions,
    classAbsences,
    classAbsenceRate,
    consecutiveAbsences,
    warnings,
  ];
}

/// GET .../absence-requests/preview: buổi định xin + thống kê nếu gửi.
class AbsencePreview extends Equatable {
  const AbsencePreview({
    required this.sessionId,
    required this.stats,
    this.className,
    this.sessionNumber = 0,
    this.sessionDate,
    this.startTime = '',
    this.endTime = '',
  });

  final String sessionId;
  final AbsenceStats stats;
  final String? className;
  final int sessionNumber;
  final DateTime? sessionDate;
  final String startTime;
  final String endTime;

  static AbsencePreview? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['session_id']);
    final stats = AbsenceStats.tryParse(raw['absence_stats']);
    if (id == null || stats == null) return null;
    return AbsencePreview(
      sessionId: id,
      stats: stats,
      className: _text(raw['class_name']),
      sessionNumber: _int(raw['session_number']),
      sessionDate: parseDayOnly(raw['session_date']),
      startTime: _hhmm(raw['start_time']),
      endTime: _hhmm(raw['end_time']),
    );
  }

  @override
  List<Object?> get props => [
    sessionId,
    stats,
    className,
    sessionNumber,
    sessionDate,
    startTime,
    endTime,
  ];
}

/// Lỗi gửi đơn; [stats] chỉ có ở 409 ERR_ABSENCE_CONFIRM_REQUIRED.
class AbsenceSubmitError extends Equatable {
  const AbsenceSubmitError(this.failure, {this.stats});

  final Failure failure;
  final AbsenceStats? stats;

  /// Cảnh báo cần hiện lại khi 409 ERR_ABSENCE_CONFIRM_REQUIRED (thiếu
  /// absence_stats thì dùng câu của server); null với lỗi khác.
  AbsenceStats? get confirmStats {
    if (failure.code != kErrAbsenceConfirmRequired) return null;
    return stats ??
        AbsenceStats(
          warnings: [
            AbsenceWarning(
              code: AbsenceWarningCode.unknown,
              message: failure.message ?? '',
            ),
          ],
        );
  }

  @override
  List<Object?> get props => [failure, stats];
}

typedef AbsenceSubmitResult = Result<AbsenceRequest, AbsenceSubmitError>;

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
    this.parentName,
    this.absenceStats,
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

  /// Rỗng khi học sinh tự gửi.
  final String? parentName;

  /// Chỉ có ở đơn pending.
  final AbsenceStats? absenceStats;

  bool get isPending => status == AbsenceRequestStatus.pending;

  /// Đơn con tự gửi: phụ huynh chỉ xem (huỷ → 403 ERR_ABSENCE_NOT_REQUESTER).
  bool get isFiledByStudent => requesterRole == AbsenceRequesterRole.student;

  /// Phụ huynh huỷ được: đơn còn chờ duyệt và không phải con tự gửi.
  bool get canParentCancel => isPending && !isFiledByStudent;

  /// Học sinh chỉ huỷ được đơn mình gửi còn chờ duyệt (đơn phụ huynh → 403).
  bool get canStudentCancel => isPending && isFiledByStudent;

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
      parentName: _text(raw['parent_name']),
      absenceStats: AbsenceStats.tryParse(raw['absence_stats']),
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
    parentName,
    absenceStats,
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
