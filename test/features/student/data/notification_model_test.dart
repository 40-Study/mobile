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
      };
      for (final entry in backendTypes.entries) {
        expect(
          NotificationModel.fromJson(_payload(type: entry.key)).type,
          entry.value,
          reason: entry.key,
        );
      }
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
  });
}
