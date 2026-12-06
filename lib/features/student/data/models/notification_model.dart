import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

// Khớp backend model.NotificationTypes (internal/model/notification.go)
enum NotificationType {
  @JsonValue('course_update')
  courseUpdate,
  @JsonValue('new_lesson')
  newLesson,
  @JsonValue('quiz_reminder')
  quizReminder,
  @JsonValue('lesson_reminder')
  lessonReminder,
  @JsonValue('certificate_earned')
  certificateEarned,
  @JsonValue('payment_success')
  paymentSuccess,
  @JsonValue('payment_failed')
  paymentFailed,
  @JsonValue('promotion')
  promotion,
  @JsonValue('system')
  system,
  @JsonValue('achievement')
  achievement,
  @JsonValue('streak')
  streak,
  @JsonValue('point_earned')
  pointEarned,
  @JsonValue('friend_request')
  friendRequest,
  @JsonValue('friend_accepted')
  friendAccepted,
  @JsonValue('group_added')
  groupAdded,
  @JsonValue('event_reminder')
  eventReminder,
  @JsonValue('parent_invitation_sent')
  parentInvitationSent,
  @JsonValue('parent_invitation_accepted')
  parentInvitationAccepted,
  @JsonValue('parent_invitation_rejected')
  parentInvitationRejected,
  // Đơn xin phép vắng: created → giảng viên; approved/rejected → phụ huynh
  @JsonValue('absence_request_created')
  absenceRequestCreated,
  @JsonValue('absence_request_approved')
  absenceRequestApproved,
  @JsonValue('absence_request_rejected')
  absenceRequestRejected,
  // Phụ huynh: con vắng / đi muộn / nhận huy hiệu (kèm `data`)
  @JsonValue('child_absent')
  childAbsent,
  @JsonValue('child_late')
  childLate,
  @JsonValue('child_achievement')
  childAchievement,
  // Phòng live của buổi học đã tự mở (ref livestream = id phiên live)
  @JsonValue('live_room_opened')
  liveRoomOpened,
  // AI đánh giá buổi học: gửi học sinh / phụ huynh (ref session_evaluation)
  @JsonValue('session_evaluated')
  sessionEvaluated,
  @JsonValue('child_session_evaluated')
  childSessionEvaluated,
  // Tin nhắn mới khi offline (ref conversation = id hội thoại)
  @JsonValue('new_message')
  newMessage,
  // Đơn xin nghỉ giảng viên: kết quả duyệt → người xin; dạy thay → người được
  // giao (ref teacher_leave_request, data {request_id, session_id, class_id})
  @JsonValue('teacher_leave_approved')
  teacherLeaveApproved,
  @JsonValue('teacher_leave_rejected')
  teacherLeaveRejected,
  @JsonValue('substitute_assigned')
  substituteAssigned,
  @JsonValue('session_substitute_changed')
  sessionSubstituteChanged,
  @JsonValue('child_substitute_changed')
  childSubstituteChanged,
  // Phụ huynh: con tự gửi đơn xin phép (ref absence_request, chỉ báo)
  @JsonValue('child_absence_requested')
  childAbsenceRequested,
  // Phụ huynh: con không học nhiều ngày (ref user = id con)
  @JsonValue('child_inactive')
  childInactive,
  // Phụ huynh: con mất tập trung khi học video (ref user = id con, data
  // {child_id, focus_score, tab_switches, away_minutes...})
  @JsonValue('child_distracted')
  childDistracted,
  // Bài tập: nhắc nộp / đổi hạn (ref assignment), kết quả gia hạn
  // (ref extension_request) → học viên; con quá hạn → phụ huynh
  @JsonValue('assignment_reminder')
  assignmentReminder,
  @JsonValue('assignment_deadline_changed')
  assignmentDeadlineChanged,
  @JsonValue('assignment_extension_decided')
  assignmentExtensionDecided,
  @JsonValue('child_assignment_overdue')
  childAssignmentOverdue,
  @JsonValue('assignment_published')
  assignmentPublished,
  @JsonValue('grade_published')
  gradePublished,
  @JsonValue('child_grade_published')
  childGradePublished,
  @JsonValue('assignment_extension_requested')
  assignmentExtensionRequested,
  unknown, // Fallback cho type mới từ backend
}

@freezed
abstract class NotificationModel with _$NotificationModel {
  const factory NotificationModel({
    required String id,
    required String title,
    @JsonKey(name: 'content') @Default('') String body, // Backend gửi content
    @JsonKey(
      name: 'notification_type',
      unknownEnumValue: NotificationType.unknown,
    )
    @Default(NotificationType.unknown)
    NotificationType type,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'reference_type') String? referenceType,
    @JsonKey(name: 'reference_id') String? referenceId,
    // Dữ liệu kèm (child_*, absence_request_*); vắng với loại cũ
    @JsonKey(fromJson: _notificationDataFromJson) NotificationData? data,
  }) = _NotificationModel;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);
}

/// Payload `data` của thông báo (backend childNoticeData / absenceNoticeData).
@freezed
abstract class NotificationData with _$NotificationData {
  const factory NotificationData({
    @JsonKey(name: 'assignment_id') String? assignmentId,
    @JsonKey(name: 'class_id') String? classId,
    @JsonKey(name: 'grade_id') String? gradeId,
    @JsonKey(name: 'student_id') String? studentId,
    @JsonKey(name: 'child_id') String? childId,
    @JsonKey(name: 'child_name') String? childName,
    @JsonKey(name: 'session_id') String? sessionId,
    @JsonKey(name: 'request_id') String? requestId,
    @JsonKey(name: 'late_minutes') int? lateMinutes,
    @JsonKey(name: 'achievement_id') String? achievementId,
    @JsonKey(name: 'achievement_name') String? achievementName,
    // payment_success đơn phụ huynh mua cho con: {order_id, child_id}
    @JsonKey(name: 'order_id') String? orderId,
  }) = _NotificationData;

  factory NotificationData.fromJson(Map<String, dynamic> json) =>
      _$NotificationDataFromJson(json);
}

// `data` sai kiểu không được làm hỏng cả thông báo → bỏ qua
NotificationData? _notificationDataFromJson(Object? json) {
  if (json is! Map<String, dynamic>) return null;
  try {
    return NotificationData.fromJson(json);
  } catch (_) {
    return null;
  }
}
