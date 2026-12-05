import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/notification_model.dart';

// Payload theo dto.NotificationResponseDTO (backend internal/dto/notificationDTO.go)
Map<String, dynamic> _payload({
  String type = 'new_lesson',
  bool isRead = false,
  bool withReference = true,
}) => {
  'id': '5b0c1f7e-6f7a-4c3e-9d8e-0f1a2b3c4d5e',
  'title': 'Bài học mới: Data Fetching & Caching',
  'content': 'Giảng viên vừa cập nhật video và tài liệu.',
  'notification_type': type,
  if (withReference) 'reference_type': 'course',
  if (withReference) 'reference_id': '0d7c2a52-1f3b-4a77-8c55-3e2f1a9b6c40',
  'is_read': isRead,
  if (isRead) 'read_at': '2026-11-27T09:00:00Z',
  'created_at': '2026-11-27T08:00:00Z',
};

void main() {
  group('NotificationModel', () {
    test('should parse backend DTO fields content and reference', () {
      final n = NotificationModel.fromJson(_payload());

      expect(n.body, 'Giảng viên vừa cập nhật video và tài liệu.');
      expect(n.type, NotificationType.newLesson);
      expect(n.referenceType, 'course');
      expect(n.referenceId, '0d7c2a52-1f3b-4a77-8c55-3e2f1a9b6c40');
      expect(n.isRead, isFalse);
      expect(n.createdAt, DateTime.utc(2026, 11, 27, 8));
    });

    test('should map every backend notification_type to a known enum', () {
      // Khớp model.NotificationTypes
      const backendTypes = {
        'session_substitute_changed': NotificationType.sessionSubstituteChanged,
        'child_substitute_changed': NotificationType.childSubstituteChanged,
        'assignment_published': NotificationType.assignmentPublished,
        'grade_published': NotificationType.gradePublished,
        'child_grade_published': NotificationType.childGradePublished,
        'assignment_extension_requested':
            NotificationType.assignmentExtensionRequested,
        'course_update': NotificationType.courseUpdate,
        'new_lesson': NotificationType.newLesson,
        'quiz_reminder': NotificationType.quizReminder,
        'certificate_earned': NotificationType.certificateEarned,
        'payment_success': NotificationType.paymentSuccess,
        'payment_failed': NotificationType.paymentFailed,
        'promotion': NotificationType.promotion,
        'system': NotificationType.system,
        'achievement': NotificationType.achievement,
        'streak': NotificationType.streak,
        'point_earned': NotificationType.pointEarned,
        'friend_request': NotificationType.friendRequest,
        'friend_accepted': NotificationType.friendAccepted,
        'group_added': NotificationType.groupAdded,
        'lesson_reminder': NotificationType.lessonReminder,
        'event_reminder': NotificationType.eventReminder,
        'parent_invitation_sent': NotificationType.parentInvitationSent,
        'parent_invitation_accepted': NotificationType.parentInvitationAccepted,
        'parent_invitation_rejected': NotificationType.parentInvitationRejected,
        'absence_request_created': NotificationType.absenceRequestCreated,
        'absence_request_approved': NotificationType.absenceRequestApproved,
        'absence_request_rejected': NotificationType.absenceRequestRejected,
        'child_absent': NotificationType.childAbsent,
        'child_late': NotificationType.childLate,
        'child_achievement': NotificationType.childAchievement,
        'session_evaluated': NotificationType.sessionEvaluated,
        'child_session_evaluated': NotificationType.childSessionEvaluated,
      };
      for (final entry in backendTypes.entries) {
        expect(
          NotificationModel.fromJson(_payload(type: entry.key)).type,
          entry.value,
          reason: entry.key,
        );
      }
    });

    test('should retain IDs needed for grade and extension destinations', () {
      final payload = _payload(type: 'assignment_extension_requested');
      payload['data'] = {
        'assignment_id': 'a',
        'class_id': 'c',
        'grade_id': 'g',
        'student_id': 's',
        'request_id': 'r',
      };
      final data = NotificationModel.fromJson(payload).data!;
      expect(data.assignmentId, 'a');
      expect(data.classId, 'c');
      expect(data.gradeId, 'g');
      expect(data.studentId, 's');
      expect(data.requestId, 'r');
    });

    test('should fallback to unknown for a new backend type', () {
      final n = NotificationModel.fromJson(_payload(type: 'future_type'));

      expect(n.type, NotificationType.unknown);
      expect(n.title, isNotEmpty);
    });

    test('should parse read item and missing reference fields', () {
      final n = NotificationModel.fromJson(
        _payload(type: 'system', isRead: true, withReference: false),
      );

      expect(n.isRead, isTrue);
      expect(n.referenceType, isNull);
      expect(n.referenceId, isNull);
    });

    test('should parse parent child notice data', () {
      final n = NotificationModel.fromJson({
        ..._payload(type: 'child_late', withReference: false),
        'reference_type': 'user',
        'reference_id': '6a1f0c3e-2b4d-4e5f-8a9b-0c1d2e3f4a5b',
        'data': {
          'child_id': '6a1f0c3e-2b4d-4e5f-8a9b-0c1d2e3f4a5b',
          'child_name': 'Nguyễn An',
          'session_id': '9c8b7a6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d',
          'late_minutes': 12,
        },
      });

      expect(n.type, NotificationType.childLate);
      expect(n.data?.childId, '6a1f0c3e-2b4d-4e5f-8a9b-0c1d2e3f4a5b');
      expect(n.data?.childName, 'Nguyễn An');
      expect(n.data?.sessionId, '9c8b7a6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d');
      expect(n.data?.lateMinutes, 12);
    });

    test('should parse absence request and achievement data', () {
      final absence = NotificationModel.fromJson({
        ..._payload(type: 'absence_request_approved'),
        'data': {'child_id': 'c1', 'request_id': 'r1', 'session_id': 's1'},
      });
      final badge = NotificationModel.fromJson({
        ..._payload(type: 'child_achievement'),
        'data': {'child_id': 'c1', 'achievement_name': 'Chuỗi 7 ngày'},
      });

      expect(absence.data?.requestId, 'r1');
      expect(absence.data?.childId, 'c1');
      expect(badge.data?.achievementName, 'Chuỗi 7 ngày');
      expect(badge.data?.achievementId, isNull);
    });

    test('should keep notification when data is missing or malformed', () {
      for (final data in [
        null,
        'oops',
        42,
        <dynamic>[],
        {'child_id': 7},
      ]) {
        final n = NotificationModel.fromJson({
          ..._payload(type: 'child_absent'),
          'data': data,
        });

        expect(n.type, NotificationType.childAbsent, reason: '$data');
        expect(n.data, isNull, reason: '$data');
      }
    });
  });
}
