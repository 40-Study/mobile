import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_rooms.dart';

part 'teacher_schedule_inputs.freezed.dart';

/// Input lưu buổi học lẻ hoặc lịch cố định (payload BE viết tay ở [toMap]).
@freezed
sealed class TeacherScheduleInput with _$TeacherScheduleInput {
  const TeacherScheduleInput._();

  /// Buổi lẻ — POST/PUT /classes/:id/sessions.
  const factory TeacherScheduleInput.session({
    required DateTime date,

    /// "HH:mm" giờ VN.
    required String start,
    required String end,
    @Default('') String topic,
    @Default('') String notes,

    /// Người dùng đã đổi phòng (chỉ khi đó mới gửi room_id/clear_room).
    @Default(false) bool roomChanged,
    String? roomId,
  }) = TeacherSessionScheduleInput;

  /// Lịch cố định hằng tuần — POST/PUT /classes/:id/schedules.
  const factory TeacherScheduleInput.recurring({
    /// 0 = Chủ nhật … 6 = Thứ bảy (như BE).
    required int weekday,
    required DateTime from,
    DateTime? until,
    required String start,
    required String end,
    @Default('') String room,
  }) = TeacherRecurringScheduleInput;

  bool get recurring => this is TeacherRecurringScheduleInput;

  /// Payload BE; [creating] để không gửi clear_room khi tạo mới.
  Map<String, dynamic> toMap({required bool creating}) => switch (this) {
    TeacherRecurringScheduleInput(
      :final weekday,
      :final from,
      :final until,
      :final start,
      :final end,
      :final room,
    ) =>
      {
        'day_of_week': weekday,
        'start_time': start,
        'end_time': end,
        'room': room.trim(),
        'effective_from': teacherDate(from),
        if (until != null) 'effective_until': teacherDate(until),
      },
    TeacherSessionScheduleInput(
      :final date,
      :final start,
      :final end,
      :final topic,
      :final notes,
      :final roomChanged,
      :final roomId,
    ) =>
      {
        'date': teacherDate(date),
        'start_time': start,
        'end_time': end,
        'topic': topic.trim(),
        'notes': notes.trim(),
        ...teacherRoomUpdate(
          changed: roomChanged,
          roomId: roomId,
          creating: creating,
        ),
      },
  };
}

/// Input tạo/sửa buổi live — POST /livestream, PUT /livestream/:id.
/// Khi sửa: trường null = không đổi; [location] rỗng = xoá địa điểm.
@freezed
abstract class TeacherLiveSessionInput with _$TeacherLiveSessionInput {
  const TeacherLiveSessionInput._();

  const factory TeacherLiveSessionInput({
    String? title,
    String? classId,
    String? description,

    /// Mốc tuyệt đối (gửi RFC3339 UTC).
    DateTime? start,
    DateTime? end,
    String? location,
  }) = _TeacherLiveSessionInput;

  static String _rfc(DateTime d) =>
      DateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'").format(d.toUtc());

  /// Payload tạo mới (start/end null = bắt đầu ngay).
  Map<String, dynamic> toCreateMap() => {
    'title': title ?? '',
    'class_id': classId,
    'max_viewers': 100,
    'is_recorded': false,
    'scheduled_at': ?start == null ? null : _rfc(start!),
    'scheduled_end_at': ?end == null ? null : _rfc(end!),
    if ((location ?? '').isNotEmpty) 'location': location,
  };

  /// Payload sửa: chỉ trường khác null.
  Map<String, dynamic> toUpdateMap() => {
    'title': ?title,
    'description': ?description,
    'scheduled_at': ?start == null ? null : _rfc(start!),
    'scheduled_end_at': ?end == null ? null : _rfc(end!),
    'location': ?location,
  };

  /// Không có trường nào cần gửi khi sửa.
  bool get isEmptyUpdate => toUpdateMap().isEmpty;
}

/// Input đơn xin nghỉ — POST /me/leave-requests.
@freezed
abstract class TeacherLeaveRequestInput with _$TeacherLeaveRequestInput {
  const TeacherLeaveRequestInput._();

  const factory TeacherLeaveRequestInput({
    String? sessionId,
    @Default('') String reason,
    String? substituteTeacherId,
  }) = _TeacherLeaveRequestInput;

  bool get sessionMissing => sessionId == null;
  bool get reasonMissing => reason.trim().isEmpty;
  bool get isValid => !sessionMissing && !reasonMissing;

  Map<String, dynamic> toMap() => {
    'session_id': sessionId,
    'reason': reason.trim(),
    'substitute_teacher_id': ?substituteTeacherId,
  };
}
