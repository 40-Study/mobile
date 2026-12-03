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

/// Phụ huynh: danh sách đơn xin phép của con [childId]; null = con đang xem
/// (thông báo cũ không kèm `data.child_id`).
final class NotificationParentAbsenceDestination
    extends NotificationDestination {
  const NotificationParentAbsenceDestination([this.childId]);

  final String? childId;

  @override
  bool operator ==(Object other) =>
      other is NotificationParentAbsenceDestination && other.childId == childId;

  @override
  int get hashCode => Object.hash('absence', childId);
}

/// Phụ huynh: tiến độ học của con [childId] (child_achievement).
final class NotificationParentProgressDestination
    extends NotificationDestination {
  const NotificationParentProgressDestination(this.childId);

  final String childId;

  @override
  bool operator ==(Object other) =>
      other is NotificationParentProgressDestination &&
      other.childId == childId;

  @override
  int get hashCode => Object.hash('progress', childId);
}

/// Phụ huynh: chi tiết đánh giá buổi [evaluationId] của con [childId]
/// (child_session_evaluated, ref session_evaluation).
final class NotificationParentEvaluationDestination
    extends NotificationDestination {
  const NotificationParentEvaluationDestination(
    this.childId,
    this.evaluationId,
  );

  final String childId;
  final String evaluationId;

  @override
  bool operator ==(Object other) =>
      other is NotificationParentEvaluationDestination &&
      other.childId == childId &&
      other.evaluationId == evaluationId;

  @override
  int get hashCode => Object.hash('evaluation', childId, evaluationId);
}

/// Giáo viên: đơn xin vắng mới (absence_request_created) → màn Duyệt đơn.
final class NotificationTeacherAbsenceDestination
    extends NotificationDestination {
  const NotificationTeacherAbsenceDestination();

  @override
  bool operator ==(Object other) =>
      other is NotificationTeacherAbsenceDestination;

  @override
  int get hashCode => 2;
}

/// Giáo viên: kết quả duyệt khoá (course_update, ref course_review) → khoá.
final class NotificationTeacherCourseDestination
    extends NotificationDestination {
  const NotificationTeacherCourseDestination(this.courseId);

  final String courseId;

  @override
  bool operator ==(Object other) =>
      other is NotificationTeacherCourseDestination &&
      other.courseId == courseId;

  @override
  int get hashCode => Object.hash('teacher_course', courseId);
}

/// Học sinh: vào phòng live [sessionId] (live_room_opened, buổi đang live).
final class NotificationStudentLiveDestination extends NotificationDestination {
  const NotificationStudentLiveDestination(this.sessionId);

  final String sessionId;

  @override
  bool operator ==(Object other) =>
      other is NotificationStudentLiveDestination &&
      other.sessionId == sessionId;

  @override
  int get hashCode => Object.hash('student_live', sessionId);
}

/// Giáo viên: chi tiết buổi live [sessionId] (vào phòng / bắt đầu).
final class NotificationTeacherLiveDestination extends NotificationDestination {
  const NotificationTeacherLiveDestination(this.sessionId);

  final String sessionId;

  @override
  bool operator ==(Object other) =>
      other is NotificationTeacherLiveDestination &&
      other.sessionId == sessionId;

  @override
  int get hashCode => Object.hash('teacher_live', sessionId);
}

/// Giáo viên: lịch dạy (lesson_reminder, ref teacher_schedule).
final class NotificationTeacherScheduleDestination
    extends NotificationDestination {
  const NotificationTeacherScheduleDestination();

  @override
  bool operator ==(Object other) =>
      other is NotificationTeacherScheduleDestination;

  @override
  int get hashCode => 3;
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
  if (upperRole == 'TEACHER') return _teacherDestination(n);
  if (upperRole != 'STUDENT') return null;

  final refType = n.referenceType;
  final refId = n.referenceId;

  // BE chỉ gắn ref livestream khi phòng đã mở → vào thẳng phòng live
  if (_isLiveRef(n)) return NotificationStudentLiveDestination(refId!);

  if (n.type == NotificationType.lessonReminder) {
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
// = id con) và absence_request_approved/rejected (ref "absence_request");
// cả hai kèm data.child_id. Id con lấy từ data, thiếu thì từ ref "user".
NotificationDestination? _parentDestination(NotificationModel n) {
  final childId = _childIdOf(n);
  switch (n.type) {
    case NotificationType.childAbsent || NotificationType.childLate:
      return childId == null
          ? null
          : NotificationParentAttendanceDestination(childId);
    // Có id phiếu (ref session_evaluation) → mở chi tiết đánh giá
    case NotificationType.childSessionEvaluated
        when childId != null &&
            n.referenceType == 'session_evaluation' &&
            _isUuid(n.referenceId):
      return NotificationParentEvaluationDestination(childId, n.referenceId!);
    case NotificationType.childAchievement ||
        NotificationType.childSessionEvaluated:
      return childId == null
          ? null
          : NotificationParentProgressDestination(childId);
    case NotificationType.absenceRequestApproved ||
        NotificationType.absenceRequestRejected:
      return NotificationParentAbsenceDestination(childId);
    case NotificationType.unknown:
      // Type mới chưa có trong enum: suy theo reference_type như trước
      return switch (n.referenceType) {
        'user' when childId != null => NotificationParentAttendanceDestination(
          childId,
        ),
        'absence_request' when _isUuid(n.referenceId) =>
          NotificationParentAbsenceDestination(childId),
        _ => null,
      };
    default:
      return null;
  }
}

String? _childIdOf(NotificationModel n) {
  final fromData = n.data?.childId;
  if (_isUuid(fromData)) return fromData;
  final refId = n.referenceId;
  return n.referenceType == 'user' && _isUuid(refId) ? refId : null;
}

bool _isUuid(String? id) => id != null && _uuidPattern.hasMatch(id);

// live_room_opened / lesson_reminder trỏ tới phiên live (ref livestream)
bool _isLiveRef(NotificationModel n) =>
    (n.type == NotificationType.liveRoomOpened ||
        n.type == NotificationType.lessonReminder) &&
    n.referenceType == 'livestream' &&
    _isUuid(n.referenceId);

// Giáo viên: đơn xin vắng mới (ref absence_request), kết quả duyệt khoá
// (course_update + ref course_review = id khoá), phòng live đã mở / nhắc lịch
NotificationDestination? _teacherDestination(NotificationModel n) {
  if (_isLiveRef(n)) return NotificationTeacherLiveDestination(n.referenceId!);
  if (n.type == NotificationType.lessonReminder &&
      n.referenceType == 'teacher_schedule') {
    return const NotificationTeacherScheduleDestination();
  }
  if (n.type == NotificationType.absenceRequestCreated ||
      (n.type == NotificationType.unknown &&
          n.referenceType == 'absence_request')) {
    return const NotificationTeacherAbsenceDestination();
  }
  if (n.type == NotificationType.courseUpdate &&
      n.referenceType == 'course_review' &&
      _isUuid(n.referenceId)) {
    return NotificationTeacherCourseDestination(n.referenceId!);
  }
  return null;
}
