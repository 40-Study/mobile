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

/// Phụ huynh: chuyên cần của con [childId] (child_absent / child_late).
final class NotificationParentAttendanceDestination
    extends NotificationDestination {
  const NotificationParentAttendanceDestination(this.childId);

  final String childId;

  @override
  bool operator ==(Object other) =>
      other is NotificationParentAttendanceDestination &&
      other.childId == childId;

  @override
  int get hashCode => Object.hash('attendance', childId);
}

/// Phụ huynh: danh sách đơn xin phép (ref chỉ có id đơn, không có id con).
final class NotificationParentAbsenceDestination
    extends NotificationDestination {
  const NotificationParentAbsenceDestination();

  @override
  bool operator ==(Object other) =>
      other is NotificationParentAbsenceDestination;

  @override
  int get hashCode => 2;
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
  final upperRole = role?.toUpperCase();
  if (upperRole == 'PARENT') return _parentDestination(n);
  // Teacher chưa có màn đích tương ứng
  if (upperRole != 'STUDENT') return null;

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

// Phụ huynh: backend gửi child_absent/child_late/child_achievement (ref "user"
// = id con) và absence_request_approved/rejected (ref "absence_request").
// Enum mobile chưa có các type này (→ unknown) nên chọn theo reference_type.
NotificationDestination? _parentDestination(NotificationModel n) {
  final refId = n.referenceId;
  if (refId == null || !_uuidPattern.hasMatch(refId)) return null;
  return switch (n.referenceType) {
    'user' => NotificationParentAttendanceDestination(refId),
    'absence_request' => const NotificationParentAbsenceDestination(),
    _ => null,
  };
}
