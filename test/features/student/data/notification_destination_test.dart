import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/notification_destination.dart';
import 'package:study/features/student/data/models/notification_model.dart';

const _courseId = '0d7c2a52-1f3b-4a77-8c55-3e2f1a9b6c40';

NotificationModel _n(NotificationType type, {String? refType, String? refId}) =>
    NotificationModel(
      id: 'n1',
      title: 't',
      type: type,
      createdAt: DateTime(2026, 11, 27),
      referenceType: refType,
      referenceId: refId,
    );

void main() {
  group('resolveNotificationDestination', () {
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
      for (final type in [
        NotificationType.friendRequest,
        NotificationType.friendAccepted,
        NotificationType.groupAdded,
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

    test('should show content for event reminder of personal event', () {
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.eventReminder,
            refType: 'personal_event',
            refId: _courseId,
          ),
          role: 'STUDENT',
        ),
        isNull,
      );
    });
  });
}
