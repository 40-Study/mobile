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
  }) = _NotificationModel;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);
}
