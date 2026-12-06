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

/// Học viên / giáo viên: nhắc lịch riêng [eventId] (event_reminder, ref
/// personal_event). Thông báo chỉ có id → mở lịch rồi tìm ngày quanh
/// [notifiedAt] (BE nhắc trước tối đa 7 ngày).
final class NotificationPersonalEventDestination
    extends NotificationDestination {
  const NotificationPersonalEventDestination(
    this.eventId,
    this.notifiedAt, {
    this.teacher = false,
  });

  final String eventId;
  final DateTime notifiedAt;

  /// true = lịch dạy giáo viên, false = lịch học học viên.
  final bool teacher;

  @override
  bool operator ==(Object other) =>
      other is NotificationPersonalEventDestination &&
      other.eventId == eventId &&
      other.teacher == teacher;

  @override
  int get hashCode => Object.hash('personal_event', eventId, teacher);
}

/// Phụ huynh: lịch học của con [childId] (lesson_reminder ref child_schedule,
/// gồm cả "Buổi học đã huỷ").
final class NotificationParentScheduleDestination
    extends NotificationDestination {
  const NotificationParentScheduleDestination(this.childId);

  final String childId;

  @override
  bool operator ==(Object other) =>
      other is NotificationParentScheduleDestination &&
      other.childId == childId;

  @override
  int get hashCode => Object.hash('parent_schedule', childId);
}

/// The substitution notice identifies a session, but does not identify a child.
/// Open the existing family schedule without borrowing the current child scope.
final class NotificationParentFamilyScheduleDestination
    extends NotificationDestination {
  const NotificationParentFamilyScheduleDestination();

  @override
  bool operator ==(Object other) =>
      other is NotificationParentFamilyScheduleDestination;

  @override
  int get hashCode => 'parent_family_schedule'.hashCode;
}

/// Phụ huynh: chi tiết đơn [orderId] mua cho con [childId] (payment_success
/// ref order, data {order_id, child_id}).
final class NotificationParentOrderDestination extends NotificationDestination {
  const NotificationParentOrderDestination(this.childId, this.orderId);

  final String childId;
  final String orderId;

  @override
  bool operator ==(Object other) =>
      other is NotificationParentOrderDestination &&
      other.childId == childId &&
      other.orderId == orderId;

  @override
  int get hashCode => Object.hash('parent_order', childId, orderId);
}

/// Học viên: mở hội thoại [conversationId] (new_message ref conversation).
final class NotificationConversationDestination
    extends NotificationDestination {
  const NotificationConversationDestination(this.conversationId);

  final String conversationId;

  @override
  bool operator ==(Object other) =>
      other is NotificationConversationDestination &&
      other.conversationId == conversationId;

  @override
  int get hashCode => Object.hash('conversation', conversationId);
}

/// Học viên: chi tiết đánh giá buổi [evaluationId] (session_evaluated).
final class NotificationStudentEvaluationDestination
    extends NotificationDestination {
  const NotificationStudentEvaluationDestination(this.evaluationId);

  final String evaluationId;

  @override
  bool operator ==(Object other) =>
      other is NotificationStudentEvaluationDestination &&
      other.evaluationId == evaluationId;

  @override
  int get hashCode => Object.hash('student_evaluation', evaluationId);
}

/// Học viên: màn Bạn bè; [requests] = mở tab Lời mời (friend_request).
final class NotificationFriendsDestination extends NotificationDestination {
  const NotificationFriendsDestination({this.requests = false});

  final bool requests;

  @override
  bool operator ==(Object other) =>
      other is NotificationFriendsDestination && other.requests == requests;

  @override
  int get hashCode => Object.hash('friends', requests);
}

/// Học viên: màn Nhóm (group_added ref group không kèm slug, như web /groups).
final class NotificationGroupsDestination extends NotificationDestination {
  const NotificationGroupsDestination();

  @override
  bool operator ==(Object other) => other is NotificationGroupsDestination;

  @override
  int get hashCode => 4;
}

/// Giáo viên: chi tiết buổi theo reference_id của lesson_reminder
/// (ref teacher_schedule = id buổi/lịch lặp; thông báo huỷ buổi = id lớp).
final class NotificationTeacherSessionDestination
    extends NotificationDestination {
  const NotificationTeacherSessionDestination(this.referenceId);

  final String referenceId;

  @override
  bool operator ==(Object other) =>
      other is NotificationTeacherSessionDestination &&
      other.referenceId == referenceId;

  @override
  int get hashCode => Object.hash('teacher_session', referenceId);
}

/// Giáo viên: phí nền tảng (ref platform_subscription / platform_fee_invoice);
/// mobile chưa có màn phí sàn → mở ví giáo viên.
final class NotificationTeacherWalletDestination
    extends NotificationDestination {
  const NotificationTeacherWalletDestination();

  @override
  bool operator ==(Object other) =>
      other is NotificationTeacherWalletDestination;

  @override
  int get hashCode => 5;
}

/// Giáo viên: danh sách đơn xin nghỉ của mình (teacher_leave_approved /
/// teacher_leave_rejected).
final class NotificationTeacherLeaveDestination
    extends NotificationDestination {
  const NotificationTeacherLeaveDestination();

  @override
  bool operator ==(Object other) =>
      other is NotificationTeacherLeaveDestination;

  @override
  int get hashCode => 6;
}

/// Học viên: sheet chuỗi ngày học (streak).
final class NotificationStreakDestination extends NotificationDestination {
  const NotificationStreakDestination();

  @override
  bool operator ==(Object other) => other is NotificationStreakDestination;

  @override
  int get hashCode => 7;
}

/// Học viên: danh sách bài tập lớp (assignment_*); mobile chưa có màn chi
/// tiết tải theo id nên mở danh sách, chạm bài để xem chi tiết.
final class NotificationStudentAssignmentsDestination
    extends NotificationDestination {
  const NotificationStudentAssignmentsDestination([this.assignmentId]);

  final String? assignmentId;

  @override
  bool operator ==(Object other) =>
      other is NotificationStudentAssignmentsDestination &&
      other.assignmentId == assignmentId;

  @override
  int get hashCode => Object.hash('student_assignments', assignmentId);
}

/// Phụ huynh: chi tiết bài tập [assignmentId] của con [childId]
/// (child_assignment_overdue, ref assignment = id bài).
final class NotificationParentHomeworkDestination
    extends NotificationDestination {
  const NotificationParentHomeworkDestination(this.childId, this.assignmentId);

  final String childId;
  final String assignmentId;

  @override
  bool operator ==(Object other) =>
      other is NotificationParentHomeworkDestination &&
      other.childId == childId &&
      other.assignmentId == assignmentId;

  @override
  int get hashCode => Object.hash('parent_homework', childId, assignmentId);
}

/// Học viên: đơn xin phép vắng của mình (absence_request_approved/rejected);
/// [requestId] có thì mở thẳng chi tiết đơn đó trong danh sách.
final class NotificationStudentAbsenceDestination
    extends NotificationDestination {
  const NotificationStudentAbsenceDestination([this.requestId]);

  final String? requestId;

  @override
  bool operator ==(Object other) =>
      other is NotificationStudentAbsenceDestination &&
      other.requestId == requestId;

  @override
  int get hashCode => Object.hash('student_absence', requestId);
}

final class NotificationStudentGradesDestination
    extends NotificationDestination {
  const NotificationStudentGradesDestination(this.classId);
  final String classId;
  @override
  bool operator ==(Object other) =>
      other is NotificationStudentGradesDestination && other.classId == classId;
  @override
  int get hashCode => Object.hash('student_grades', classId);
}

final class NotificationParentGradesDestination
    extends NotificationDestination {
  const NotificationParentGradesDestination(this.childId);
  final String childId;
  @override
  bool operator ==(Object other) =>
      other is NotificationParentGradesDestination && other.childId == childId;
  @override
  int get hashCode => Object.hash('parent_grades', childId);
}

/// Phụ huynh: Phân tích của con [childId], tab Thời gian (biểu đồ tập trung)
/// — child_distracted.
final class NotificationParentFocusDestination extends NotificationDestination {
  const NotificationParentFocusDestination(this.childId);
  final String childId;
  @override
  bool operator ==(Object other) =>
      other is NotificationParentFocusDestination && other.childId == childId;
  @override
  int get hashCode => Object.hash('parent_focus', childId);
}

final class NotificationTeacherExtensionDestination
    extends NotificationDestination {
  const NotificationTeacherExtensionDestination(this.assignmentId);
  final String assignmentId;
  @override
  bool operator ==(Object other) =>
      other is NotificationTeacherExtensionDestination &&
      other.assignmentId == assignmentId;
  @override
  int get hashCode => Object.hash('teacher_extension', assignmentId);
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

  switch (n.type) {
    case NotificationType.sessionSubstituteChanged:
      return _isClassSessionRef(n)
          ? const NotificationScheduleDestination()
          : null;
    case NotificationType.assignmentPublished:
      final assignmentId =
          n.data?.assignmentId ?? (refType == 'assignment' ? refId : null);
      return refType == 'assignment' && _isUuid(refId) && _isUuid(assignmentId)
          ? NotificationStudentAssignmentsDestination(assignmentId)
          : null;
    case NotificationType.gradePublished:
      return refType == 'grade' && _isUuid(refId) && _isUuid(n.data?.classId)
          ? NotificationStudentGradesDestination(n.data!.classId!)
          : null;
    case NotificationType.newMessage:
      return refType == 'conversation' && _isUuid(refId)
          ? NotificationConversationDestination(refId!)
          : null;
    case NotificationType.sessionEvaluated:
      return refType == 'session_evaluation' && _isUuid(refId)
          ? NotificationStudentEvaluationDestination(refId!)
          : null;
    // friend_request ref friendship (lời mời đang chờ); accepted ref user
    case NotificationType.friendRequest:
      return const NotificationFriendsDestination(requests: true);
    case NotificationType.friendAccepted:
      return const NotificationFriendsDestination();
    case NotificationType.groupAdded:
      return const NotificationGroupsDestination();
    // Nhắc giữ chuỗi (ref learning_streak) → sheet chuỗi ngày học
    case NotificationType.streak:
      return const NotificationStreakDestination();
    // Nhắc nộp / đổi hạn / kết quả gia hạn → danh sách bài tập lớp
    case NotificationType.assignmentReminder ||
        NotificationType.assignmentDeadlineChanged ||
        NotificationType.assignmentExtensionDecided:
      return const NotificationStudentAssignmentsDestination();
    // Kết quả đơn xin phép (ref absence_request, data.request_id) → chi
    // tiết đơn trong danh sách đơn của học viên
    case NotificationType.absenceRequestApproved ||
        NotificationType.absenceRequestRejected:
      return NotificationStudentAbsenceDestination(_absenceRequestIdOf(n));
    // Nhắc lịch riêng → lịch học mở đúng ngày của sự kiện
    case NotificationType.eventReminder:
      return _personalEventDestination(n);
    default:
      break;
  }

  if (_parentInvitationTypes.contains(n.type)) {
    return refType == 'parent_invitation'
        ? const NotificationFamilyLinkDestination()
        : null;
  }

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
    case NotificationType.childSubstituteChanged:
      return _isClassSessionRef(n)
          ? const NotificationParentFamilyScheduleDestination()
          : null;
    case NotificationType.childGradePublished:
      return childId != null &&
              _isUuid(n.data?.gradeId) &&
              _isUuid(n.data?.classId)
          ? NotificationParentGradesDestination(childId)
          : null;
    case NotificationType.childAbsent || NotificationType.childLate:
      return childId == null
          ? null
          : NotificationParentAttendanceDestination(childId);
    case NotificationType.childDistracted:
      return childId == null
          ? null
          : NotificationParentFocusDestination(childId);
    // Có id phiếu (ref session_evaluation) → mở chi tiết đánh giá
    case NotificationType.childSessionEvaluated
        when childId != null &&
            n.referenceType == 'session_evaluation' &&
            _isUuid(n.referenceId):
      return NotificationParentEvaluationDestination(childId, n.referenceId!);
    case NotificationType.childAchievement ||
        NotificationType.childSessionEvaluated ||
        NotificationType.childInactive:
      return childId == null
          ? null
          : NotificationParentProgressDestination(childId);
    case NotificationType.absenceRequestApproved ||
        NotificationType.absenceRequestRejected ||
        NotificationType.childAbsenceRequested:
      return NotificationParentAbsenceDestination(childId);
    // Con quá hạn bài: ref assignment = id bài, data.child_id
    case NotificationType.childAssignmentOverdue:
      final refId = n.referenceId;
      return n.referenceType == 'assignment' &&
              childId != null &&
              _isUuid(refId)
          ? NotificationParentHomeworkDestination(childId, refId!)
          : null;
    // Nhắc giờ học / buổi đã huỷ: ref child_schedule = id con
    case NotificationType.lessonReminder:
      final refId = n.referenceId;
      return n.referenceType == 'child_schedule' && _isUuid(refId)
          ? NotificationParentScheduleDestination(refId!)
          : null;
    // Đơn mua cho con: ref order = id đơn, data {order_id, child_id}
    case NotificationType.paymentSuccess:
      final orderId = _isUuid(n.data?.orderId)
          ? n.data!.orderId!
          : n.referenceId;
      return n.referenceType == 'order' && childId != null && _isUuid(orderId)
          ? NotificationParentOrderDestination(childId, orderId!)
          : null;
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

String? _absenceRequestIdOf(NotificationModel n) {
  final fromData = n.data?.requestId;
  if (_isUuid(fromData)) return fromData;
  return n.referenceType == 'absence_request' && _isUuid(n.referenceId)
      ? n.referenceId
      : null;
}

// event_reminder chỉ hợp lệ khi ref personal_event có id
NotificationDestination? _personalEventDestination(
  NotificationModel n, {
  bool teacher = false,
}) => n.referenceType == 'personal_event' && _isUuid(n.referenceId)
    ? NotificationPersonalEventDestination(
        n.referenceId!,
        n.createdAt,
        teacher: teacher,
      )
    : null;

bool _isUuid(String? id) => id != null && _uuidPattern.hasMatch(id);

bool _isClassSessionRef(NotificationModel n) =>
    n.referenceType == 'class_session' &&
    _isUuid(n.referenceId) &&
    (n.data?.sessionId == null || n.data!.sessionId == n.referenceId);

// live_room_opened / lesson_reminder trỏ tới phiên live (ref livestream)
bool _isLiveRef(NotificationModel n) =>
    (n.type == NotificationType.liveRoomOpened ||
        n.type == NotificationType.lessonReminder) &&
    n.referenceType == 'livestream' &&
    _isUuid(n.referenceId);

// Giáo viên: đơn xin vắng mới (ref absence_request), kết quả duyệt khoá
// (course_update + ref course_review = id khoá), phòng live đã mở / nhắc lịch,
// phí nền tảng, đơn xin nghỉ / dạy thay
NotificationDestination? _teacherDestination(NotificationModel n) {
  if (n.type == NotificationType.assignmentExtensionRequested &&
      n.referenceType == 'extension_request' &&
      _isUuid(n.referenceId) &&
      _isUuid(n.data?.assignmentId)) {
    return NotificationTeacherExtensionDestination(n.data!.assignmentId!);
  }
  if (_isLiveRef(n)) return NotificationTeacherLiveDestination(n.referenceId!);
  if (n.type == NotificationType.eventReminder) {
    return _personalEventDestination(n, teacher: true);
  }
  if (n.type == NotificationType.lessonReminder &&
      n.referenceType == 'teacher_schedule') {
    // Có id → tìm buổi trong lịch để mở thẳng chi tiết buổi
    return _isUuid(n.referenceId)
        ? NotificationTeacherSessionDestination(n.referenceId!)
        : const NotificationTeacherScheduleDestination();
  }
  // Phí nền tảng (type system/payment_success tuỳ sự kiện)
  if (n.referenceType == 'platform_subscription' ||
      n.referenceType == 'platform_fee_invoice') {
    return const NotificationTeacherWalletDestination();
  }
  // Đơn xin nghỉ: kết quả → danh sách đơn; dạy thay → buổi (data.session_id),
  // không khớp buổi gần hôm nay thì _TeacherReminderPage mở lịch dạy
  if (n.referenceType == 'teacher_leave_request') {
    switch (n.type) {
      case NotificationType.teacherLeaveApproved ||
          NotificationType.teacherLeaveRejected:
        return const NotificationTeacherLeaveDestination();
      case NotificationType.substituteAssigned:
        final sessionId = n.data?.sessionId;
        return _isUuid(sessionId)
            ? NotificationTeacherSessionDestination(sessionId!)
            : const NotificationTeacherScheduleDestination();
      default:
        break;
    }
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
