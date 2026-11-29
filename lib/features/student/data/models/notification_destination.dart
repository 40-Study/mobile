import 'package:study/features/student/data/models/notification_model.dart';

// Đích mobile thật của một thông báo; null = chỉ đọc nội dung
sealed class NotificationDestination {
  const NotificationDestination();
}

final class NotificationCourseDestination extends NotificationDestination {
  const NotificationCourseDestination(this.courseId);

  final String courseId;

  @override
  bool operator ==(Object other) =>
      other is NotificationCourseDestination && other.courseId == courseId;

  @override
  int get hashCode => courseId.hashCode;
}

final class NotificationScheduleDestination extends NotificationDestination {
  const NotificationScheduleDestination();

  @override
  bool operator ==(Object other) => other is NotificationScheduleDestination;

  @override
  int get hashCode => 0;
}

final class NotificationFamilyLinkDestination extends NotificationDestination {
  const NotificationFamilyLinkDestination();

  @override
  bool operator ==(Object other) => other is NotificationFamilyLinkDestination;

  @override
  int get hashCode => 1;
}

final _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

// Loại học viên mang reference_type "course" = khoá đang học (web Q4-T12)
const _studentCourseTypes = {
  NotificationType.courseUpdate,
  NotificationType.newLesson,
  NotificationType.quizReminder,
  NotificationType.certificateEarned,
  NotificationType.promotion,
};

// Lời mời phụ huynh: backend chỉ gửi cho học sinh, ref = parent_invitation
const _parentInvitationTypes = {
  NotificationType.parentInvitationSent,
  NotificationType.parentInvitationAccepted,
  NotificationType.parentInvitationRejected,
};

// Chỉ dựng đích từ notification_type + reference_type + reference_id, không đọc URL từ payload
NotificationDestination? resolveNotificationDestination(
  NotificationModel n, {
  required String? role,
}) {
  // Màn đích hiện chỉ có ở shell học viên; parent/teacher chưa có màn tương ứng
  if (role?.toUpperCase() != 'STUDENT') return null;

  final refType = n.referenceType;
  final refId = n.referenceId;

  if (n.type == NotificationType.lessonReminder) {
    // Mobile chưa có phòng livestream học viên → mở lịch học chứa buổi đó
    if (refType == 'student_schedule' || refType == 'livestream') {
      return const NotificationScheduleDestination();
    }
    return null;
  }

  if (_parentInvitationTypes.contains(n.type)) {
    return refType == 'parent_invitation'
        ? const NotificationFamilyLinkDestination()
        : null;
  }

  // event_reminder (ref personal_event): mobile chưa hiển thị sự kiện cá nhân
  // trên lịch → mở nội dung thay vì lịch trống
  if (refType == 'course' &&
      _studentCourseTypes.contains(n.type) &&
      refId != null &&
      _uuidPattern.hasMatch(refId)) {
    return NotificationCourseDestination(refId);
  }
  return null;
}
