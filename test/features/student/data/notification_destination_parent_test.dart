import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/notification_destination.dart';
import 'package:study/features/student/data/models/notification_model.dart';

const _childId = '6a1f0c3e-2b4d-4e5f-8a9b-0c1d2e3f4a5b';
const _requestId = '1b2c3d4e-5f60-4718-9a0b-1c2d3e4f5a6b';

NotificationModel _n({String? refType, String? refId}) => NotificationModel(
  id: 'n1',
  title: 't',
  // Backend type phụ huynh (child_absent, absence_request_*) parse ra unknown
  type: NotificationType.unknown,
  createdAt: DateTime(2026, 12, 2),
  referenceType: refType,
  referenceId: refId,
);

void main() {
  group('resolveNotificationDestination (parent)', () {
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
