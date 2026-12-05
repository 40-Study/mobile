import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/notification_destination.dart';
import 'package:study/features/student/data/models/notification_model.dart';

const _childId = '6a1f0c3e-2b4d-4e5f-8a9b-0c1d2e3f4a5b';
const _otherChildId = '7b2e1d4f-3c5a-4f6b-9a0c-1d2e3f4a5b6c';
const _requestId = '1b2c3d4e-5f60-4718-9a0b-1c2d3e4f5a6b';

NotificationModel _n({
  String? refType,
  String? refId,
  NotificationType type = NotificationType.unknown,
  NotificationData? data,
}) => NotificationModel(
  id: 'n1',
  title: 't',
  type: type,
  createdAt: DateTime(2026, 12, 2),
  referenceType: refType,
  referenceId: refId,
  data: data,
);

void main() {
  group('resolveNotificationDestination (parent, typed)', () {
    test('substitute notice without child opens family schedule safely', () {
      final notice = _n(
        type: NotificationType.childSubstituteChanged,
        refType: 'class_session',
        refId: _requestId,
        data: const NotificationData(sessionId: _requestId),
      );
      expect(
        resolveNotificationDestination(notice, role: 'PARENT'),
        const NotificationParentFamilyScheduleDestination(),
      );
      for (final role in ['STUDENT', 'TEACHER', null]) {
        expect(resolveNotificationDestination(notice, role: role), isNull);
      }
      for (final invalid in [
        _n(
          type: NotificationType.childSubstituteChanged,
          refType: 'class_session',
          refId: 'invalid',
        ),
        _n(
          type: NotificationType.childSubstituteChanged,
          refType: 'user',
          refId: _childId,
        ),
        _n(
          type: NotificationType.childSubstituteChanged,
          refType: 'class_session',
          refId: _requestId,
          data: const NotificationData(sessionId: _childId),
        ),
      ]) {
        expect(resolveNotificationDestination(invalid, role: 'PARENT'), isNull);
      }
    });

    test('should open attendance of data.child_id for absent/late', () {
      for (final type in [
        NotificationType.childAbsent,
        NotificationType.childLate,
      ]) {
        expect(
          resolveNotificationDestination(
            _n(
              type: type,
              refType: 'user',
              refId: _childId,
              data: const NotificationData(childId: _otherChildId),
            ),
            role: 'PARENT',
          ),
          const NotificationParentAttendanceDestination(_otherChildId),
          reason: '$type',
        );
      }
    });

    test('should fall back to ref user id when data is missing', () {
      expect(
        resolveNotificationDestination(
          _n(
            type: NotificationType.childAbsent,
            refType: 'user',
            refId: _childId,
          ),
          role: 'PARENT',
        ),
        const NotificationParentAttendanceDestination(_childId),
      );
    });

    test('should open child progress (not attendance) for achievements', () {
      expect(
        resolveNotificationDestination(
          _n(
            type: NotificationType.childAchievement,
            refType: 'user',
            refId: _childId,
            data: const NotificationData(
              childId: _childId,
              achievementName: 'Chuỗi 7 ngày',
            ),
          ),
          role: 'PARENT',
        ),
        const NotificationParentProgressDestination(_childId),
      );
    });

    test('should open child progress for AI session evaluations', () {
      expect(
        resolveNotificationDestination(
          _n(
            type: NotificationType.childSessionEvaluated,
            refType: 'session_evaluation',
            data: const NotificationData(childId: _childId),
          ),
          role: 'PARENT',
        ),
        const NotificationParentProgressDestination(_childId),
      );
    });

    test('should open absence requests of data.child_id when reviewed', () {
      for (final type in [
        NotificationType.absenceRequestApproved,
        NotificationType.absenceRequestRejected,
      ]) {
        expect(
          resolveNotificationDestination(
            _n(
              type: type,
              refType: 'absence_request',
              refId: _requestId,
              data: const NotificationData(
                childId: _childId,
                requestId: _requestId,
              ),
            ),
            role: 'PARENT',
          ),
          const NotificationParentAbsenceDestination(_childId),
          reason: '$type',
        );
      }
    });

    test('should open absence requests of current child without data', () {
      expect(
        resolveNotificationDestination(
          _n(
            type: NotificationType.absenceRequestApproved,
            refType: 'absence_request',
            refId: _requestId,
          ),
          role: 'PARENT',
        ),
        const NotificationParentAbsenceDestination(),
      );
    });

    test('should ignore non-UUID child ids from data', () {
      expect(
        resolveNotificationDestination(
          _n(
            type: NotificationType.childAchievement,
            data: const NotificationData(childId: '../x'),
          ),
          role: 'PARENT',
        ),
        isNull,
      );
      expect(
        resolveNotificationDestination(
          _n(
            type: NotificationType.absenceRequestRejected,
            data: const NotificationData(childId: 'https://evil.example'),
          ),
          role: 'PARENT',
        ),
        const NotificationParentAbsenceDestination(),
      );
    });

    test('should return null for other types sent to parents', () {
      for (final type in [
        NotificationType.system,
        NotificationType.promotion,
        NotificationType.absenceRequestCreated,
      ]) {
        expect(
          resolveNotificationDestination(
            _n(
              type: type,
              refType: 'user',
              refId: _childId,
              data: const NotificationData(childId: _childId),
            ),
            role: 'PARENT',
          ),
          isNull,
          reason: '$type',
        );
      }
    });
  });

  group('resolveNotificationDestination (parent, unknown type)', () {
    test('should open child attendance for child notices (ref user)', () {
      expect(
        resolveNotificationDestination(
          _n(refType: 'user', refId: _childId),
          role: 'PARENT',
        ),
        const NotificationParentAttendanceDestination(_childId),
      );
    });

    test('should open absence requests for absence request notices', () {
      expect(
        resolveNotificationDestination(
          _n(refType: 'absence_request', refId: _requestId),
          role: 'parent',
        ),
        const NotificationParentAbsenceDestination(),
      );
    });

    test('should return null when reference id is missing or not a UUID', () {
      for (final refId in [null, 'https://evil.example/x', '../c1']) {
        expect(
          resolveNotificationDestination(
            _n(refType: 'user', refId: refId),
            role: 'PARENT',
          ),
          isNull,
          reason: '$refId',
        );
      }
    });

    test('should return null for reference types without parent screen', () {
      for (final refType in ['course', 'parent_invitation', null]) {
        expect(
          resolveNotificationDestination(
            _n(refType: refType, refId: _childId),
            role: 'PARENT',
          ),
          isNull,
          reason: '$refType',
        );
      }
    });

    test('should not use parent destinations for other roles', () {
      for (final role in ['STUDENT', 'TEACHER', null]) {
        expect(
          resolveNotificationDestination(
            _n(refType: 'user', refId: _childId),
            role: role,
          ),
          isNull,
          reason: '$role',
        );
      }
    });
  });
}
