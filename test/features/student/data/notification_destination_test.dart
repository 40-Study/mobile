import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/notification_destination.dart';
import 'package:study/features/student/data/models/notification_model.dart';

const _courseId = '0d7c2a52-1f3b-4a77-8c55-3e2f1a9b6c40';
const _childId = '7b1e4c2a-9d3f-4e8a-b5c6-2f1a0e9d8c7b';
const _sessionId = '3c9a1f7e-2b4d-4c6e-8a0f-1e2d3c4b5a69';

NotificationModel _n(
  NotificationType type, {
  String? refType,
  String? refId,
  NotificationData? data,
}) => NotificationModel(
  id: 'n1',
  title: 't',
  type: type,
  createdAt: DateTime(2026, 11, 27),
  referenceType: refType,
  referenceId: refId,
  data: data,
);

void main() {
  group('resolveNotificationDestination', () {
    test(
      'substitute notice opens student schedule only for valid session ref',
      () {
        final valid = _n(
          NotificationType.sessionSubstituteChanged,
          refType: 'class_session',
          refId: _sessionId,
          data: const NotificationData(sessionId: _sessionId),
        );
        expect(
          resolveNotificationDestination(valid, role: 'STUDENT'),
          const NotificationScheduleDestination(),
        );
        for (final role in ['PARENT', 'TEACHER', null]) {
          expect(resolveNotificationDestination(valid, role: role), isNull);
        }
        for (final notice in [
          _n(
            NotificationType.sessionSubstituteChanged,
            refType: 'class_session',
            refId: 'invalid',
          ),
          _n(
            NotificationType.sessionSubstituteChanged,
            refType: 'livestream',
            refId: _sessionId,
          ),
          _n(
            NotificationType.sessionSubstituteChanged,
            refType: 'class_session',
            refId: _sessionId,
            data: const NotificationData(sessionId: _childId),
          ),
        ]) {
          expect(
            resolveNotificationDestination(notice, role: 'STUDENT'),
            isNull,
          );
        }
      },
    );

    test('should open course detail for student course notifications', () {
      for (final type in [
        NotificationType.courseUpdate,
        NotificationType.newLesson,
        NotificationType.quizReminder,
        NotificationType.certificateEarned,
        NotificationType.promotion,
      ]) {
        expect(
          resolveNotificationDestination(
            _n(type, refType: 'course', refId: _courseId),
            role: 'STUDENT',
          ),
          const NotificationCourseDestination(_courseId),
          reason: type.name,
        );
      }
    });

    test('should return null when reference_id is missing or not a UUID', () {
      expect(
        resolveNotificationDestination(
          _n(NotificationType.newLesson, refType: 'course'),
          role: 'STUDENT',
        ),
        isNull,
      );
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.newLesson,
            refType: 'course',
            refId: 'https://evil.example/x',
          ),
          role: 'STUDENT',
        ),
        isNull,
      );
    });

    test('should not open course for course_review or other roles', () {
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.courseUpdate,
            refType: 'course_review',
            refId: _courseId,
          ),
          role: 'STUDENT',
        ),
        isNull,
      );
      for (final role in ['PARENT', 'TEACHER', null]) {
        expect(
          resolveNotificationDestination(
            _n(
              NotificationType.certificateEarned,
              refType: 'course',
              refId: _courseId,
            ),
            role: role,
          ),
          isNull,
          reason: '$role',
        );
      }
    });

    test('should open live room for live reminders and opened rooms', () {
      for (final type in [
        NotificationType.lessonReminder,
        NotificationType.liveRoomOpened,
      ]) {
        expect(
          resolveNotificationDestination(
            _n(type, refType: 'livestream', refId: _courseId),
            role: 'STUDENT',
          ),
          const NotificationStudentLiveDestination(_courseId),
        );
      }
    });

    test('should open schedule for student lesson reminders only', () {
      for (final refType in ['student_schedule']) {
        expect(
          resolveNotificationDestination(
            _n(
              NotificationType.lessonReminder,
              refType: refType,
              refId: _courseId,
            ),
            role: 'STUDENT',
          ),
          const NotificationScheduleDestination(),
        );
      }
      for (final refType in ['teacher_schedule', 'child_schedule']) {
        expect(
          resolveNotificationDestination(
            _n(
              NotificationType.lessonReminder,
              refType: refType,
              refId: _courseId,
            ),
            role: 'STUDENT',
          ),
          isNull,
        );
      }
    });

    test('should return null for types without mobile screen', () {
      // friend_* / group_added giờ có màn (Bạn bè, Nhóm) nên không còn trong list
      for (final type in [
        NotificationType.eventReminder,
        NotificationType.achievement,
        NotificationType.paymentSuccess,
        NotificationType.system,
        NotificationType.unknown,
      ]) {
        expect(
          resolveNotificationDestination(
            _n(type, refType: 'course', refId: _courseId),
            role: 'STUDENT',
          ),
          isNull,
          reason: type.name,
        );
      }
    });

    test('should open family link for student parent invitations', () {
      for (final type in [
        NotificationType.parentInvitationSent,
        NotificationType.parentInvitationAccepted,
        NotificationType.parentInvitationRejected,
      ]) {
        expect(
          resolveNotificationDestination(
            _n(type, refType: 'parent_invitation', refId: _courseId),
            role: 'STUDENT',
          ),
          const NotificationFamilyLinkDestination(),
          reason: type.name,
        );
      }
    });

    test('should not open family link for other roles or reference types', () {
      for (final role in ['PARENT', 'TEACHER', null]) {
        expect(
          resolveNotificationDestination(
            _n(
              NotificationType.parentInvitationAccepted,
              refType: 'parent_invitation',
              refId: _courseId,
            ),
            role: role,
          ),
          isNull,
          reason: '$role',
        );
      }
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.parentInvitationSent,
            refType: 'course',
            refId: _courseId,
          ),
          role: 'STUDENT',
        ),
        isNull,
      );
    });

    test('should parse new backend notification types', () {
      // Khớp model.NotificationTypes backend (origin/main 7b58832)
      const types = {
        'teacher_leave_approved': NotificationType.teacherLeaveApproved,
        'teacher_leave_rejected': NotificationType.teacherLeaveRejected,
        'substitute_assigned': NotificationType.substituteAssigned,
        'child_absence_requested': NotificationType.childAbsenceRequested,
        'child_inactive': NotificationType.childInactive,
        'child_distracted': NotificationType.childDistracted,
        'streak': NotificationType.streak,
        'assignment_reminder': NotificationType.assignmentReminder,
        'assignment_deadline_changed':
            NotificationType.assignmentDeadlineChanged,
        'assignment_extension_decided':
            NotificationType.assignmentExtensionDecided,
        'child_assignment_overdue': NotificationType.childAssignmentOverdue,
      };
      for (final e in types.entries) {
        final n = NotificationModel.fromJson({
          'id': 'n1',
          'title': 't',
          'notification_type': e.key,
          'created_at': '2026-12-04T00:00:00Z',
        });
        expect(n.type, e.value, reason: e.key);
      }
    });

    test('should open streak sheet for student streak reminder', () {
      expect(
        resolveNotificationDestination(
          _n(NotificationType.streak, refType: 'learning_streak'),
          role: 'STUDENT',
        ),
        const NotificationStreakDestination(),
      );
    });

    test('should open assignments for student assignment notices', () {
      for (final (type, refType) in [
        (NotificationType.assignmentReminder, 'assignment'),
        (NotificationType.assignmentDeadlineChanged, 'assignment'),
        (NotificationType.assignmentExtensionDecided, 'extension_request'),
      ]) {
        expect(
          resolveNotificationDestination(
            _n(type, refType: refType, refId: _courseId),
            role: 'STUDENT',
          ),
          const NotificationStudentAssignmentsDestination(),
          reason: type.name,
        );
      }
    });

    test('should open own absence request for student results', () {
      const requestId = '9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d';
      for (final type in [
        NotificationType.absenceRequestApproved,
        NotificationType.absenceRequestRejected,
      ]) {
        // data.request_id ưu tiên hơn ref
        expect(
          resolveNotificationDestination(
            _n(
              type,
              refType: 'absence_request',
              refId: _courseId,
              data: const NotificationData(
                childId: _childId,
                requestId: requestId,
              ),
            ),
            role: 'STUDENT',
          ),
          const NotificationStudentAbsenceDestination(requestId),
          reason: type.name,
        );
        // Thiếu data → id từ ref absence_request
        expect(
          resolveNotificationDestination(
            _n(type, refType: 'absence_request', refId: _courseId),
            role: 'STUDENT',
          ),
          const NotificationStudentAbsenceDestination(_courseId),
          reason: type.name,
        );
        // Không có id hợp lệ → vẫn mở danh sách đơn
        expect(
          resolveNotificationDestination(_n(type), role: 'STUDENT'),
          const NotificationStudentAbsenceDestination(),
          reason: type.name,
        );
      }
    });

    test('should open teacher leave requests for leave decisions', () {
      for (final type in [
        NotificationType.teacherLeaveApproved,
        NotificationType.teacherLeaveRejected,
      ]) {
        expect(
          resolveNotificationDestination(
            _n(type, refType: 'teacher_leave_request', refId: _courseId),
            role: 'TEACHER',
          ),
          const NotificationTeacherLeaveDestination(),
          reason: type.name,
        );
      }
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.teacherLeaveApproved,
            refType: 'teacher_leave_request',
            refId: _courseId,
          ),
          role: 'STUDENT',
        ),
        isNull,
      );
    });

    test('should open substitute session by data.session_id', () {
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.substituteAssigned,
            refType: 'teacher_leave_request',
            refId: _courseId,
            data: const NotificationData(sessionId: _sessionId),
          ),
          role: 'TEACHER',
        ),
        const NotificationTeacherSessionDestination(_sessionId),
      );
      // Thiếu session_id → lịch dạy
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.substituteAssigned,
            refType: 'teacher_leave_request',
            refId: _courseId,
          ),
          role: 'TEACHER',
        ),
        const NotificationTeacherScheduleDestination(),
      );
    });

    test('should open child absence list for child_absence_requested', () {
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.childAbsenceRequested,
            refType: 'absence_request',
            refId: _courseId,
            data: const NotificationData(childId: _childId),
          ),
          role: 'PARENT',
        ),
        const NotificationParentAbsenceDestination(_childId),
      );
    });

    test('should open child progress for child_inactive', () {
      expect(
        resolveNotificationDestination(
          _n(NotificationType.childInactive, refType: 'user', refId: _childId),
          role: 'PARENT',
        ),
        const NotificationParentProgressDestination(_childId),
      );
    });

    test('should open child focus insights for child_distracted', () {
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.childDistracted,
            refType: 'user',
            refId: _childId,
          ),
          role: 'PARENT',
        ),
        const NotificationParentFocusDestination(_childId),
      );
      // Không đọc được id con → chỉ đọc nội dung
      expect(
        resolveNotificationDestination(
          _n(NotificationType.childDistracted),
          role: 'PARENT',
        ),
        isNull,
      );
    });

    test('should open child homework for child_assignment_overdue', () {
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.childAssignmentOverdue,
            refType: 'assignment',
            refId: _courseId,
            data: const NotificationData(childId: _childId),
          ),
          role: 'PARENT',
        ),
        const NotificationParentHomeworkDestination(_childId, _courseId),
      );
      // Thiếu child_id → chỉ đọc nội dung
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.childAssignmentOverdue,
            refType: 'assignment',
            refId: _courseId,
          ),
          role: 'PARENT',
        ),
        isNull,
      );
    });

    // Lịch riêng giờ đã hiện trên lịch → mở lịch đúng ngày (trước: null)
    test('should open schedule for event reminder of personal event', () {
      for (final (role, teacher) in [('STUDENT', false), ('TEACHER', true)]) {
        final destination = resolveNotificationDestination(
          _n(
            NotificationType.eventReminder,
            refType: 'personal_event',
            refId: _courseId,
          ),
          role: role,
        );
        expect(destination, isA<NotificationPersonalEventDestination>());
        destination as NotificationPersonalEventDestination;
        expect(destination.eventId, _courseId);
        expect(destination.teacher, teacher);
      }
      expect(
        resolveNotificationDestination(
          _n(NotificationType.eventReminder, refType: 'personal_event'),
          role: 'STUDENT',
        ),
        isNull,
      );
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.eventReminder,
            refType: 'personal_event',
            refId: _courseId,
          ),
          role: 'PARENT',
        ),
        isNull,
      );
    });
  });
}
