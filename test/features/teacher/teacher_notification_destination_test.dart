import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/data/models/notification_destination.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/features/student/presentation/notification/notification_navigation.dart';
import 'package:study/features/teacher/presentation/students/teacher_absence_requests_screen.dart';

const _id = '0d7c2a52-1f3b-4a77-8c55-3e2f1a9b6c40';

NotificationModel _n(NotificationType type, {String? refType, String? refId}) =>
    NotificationModel(
      id: 'n1',
      title: 't',
      type: type,
      createdAt: DateTime(2026, 12, 3),
      referenceType: refType,
      referenceId: refId,
    );

void main() {
  group('resolveNotificationDestination (teacher)', () {
    test('should open absence review for new absence requests', () {
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.absenceRequestCreated,
            refType: 'absence_request',
            refId: _id,
          ),
          role: 'TEACHER',
        ),
        const NotificationTeacherAbsenceDestination(),
      );
    });

    test('should open teacher course for course review results', () {
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.courseUpdate,
            refType: 'course_review',
            refId: _id,
          ),
          role: 'TEACHER',
        ),
        const NotificationTeacherCourseDestination(_id),
      );
    });

    test('should open live detail for live_room_opened', () {
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.liveRoomOpened,
            refType: 'livestream',
            refId: _id,
          ),
          role: 'TEACHER',
        ),
        const NotificationTeacherLiveDestination(_id),
      );
    });

    test('should route teacher lesson reminders to schedule or live', () {
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.lessonReminder,
            refType: 'teacher_schedule',
            refId: _id,
          ),
          role: 'TEACHER',
        ),
        // reference_id = id buổi (lesson_reminder_service) → chi tiết buổi
        const NotificationTeacherSessionDestination(_id),
      );
      expect(
        resolveNotificationDestination(
          _n(NotificationType.lessonReminder, refType: 'teacher_schedule'),
          role: 'TEACHER',
        ),
        const NotificationTeacherScheduleDestination(),
      );
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.lessonReminder,
            refType: 'livestream',
            refId: _id,
          ),
          role: 'TEACHER',
        ),
        const NotificationTeacherLiveDestination(_id),
      );
    });

    test('should parse live_room_opened from backend json', () {
      final n = NotificationModel.fromJson({
        'id': 'n1',
        'title': 't',
        'notification_type': 'live_room_opened',
        'created_at': '2026-12-03T00:00:00Z',
        'reference_type': 'livestream',
        'reference_id': _id,
      });
      expect(n.type, NotificationType.liveRoomOpened);
    });

    test('should not route teacher types for students or bad ids', () {
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.absenceRequestCreated,
            refType: 'absence_request',
            refId: _id,
          ),
          role: 'STUDENT',
        ),
        isNull,
      );
      expect(
        resolveNotificationDestination(
          _n(
            NotificationType.courseUpdate,
            refType: 'course_review',
            refId: 'not-a-uuid',
          ),
          role: 'TEACHER',
        ),
        isNull,
      );
      expect(
        resolveNotificationDestination(
          _n(NotificationType.newLesson, refType: 'course', refId: _id),
          role: 'TEACHER',
        ),
        isNull,
      );
    });
  });

  group('openNotificationDestination (teacher)', () {
    setUp(() => diContainer.registerSingleton<Dio>(Dio()));
    tearDown(() => diContainer.reset(dispose: false));

    testWidgets('should push absence review screen', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => openNotificationDestination(
                context,
                const NotificationTeacherAbsenceDestination(),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(TeacherAbsenceRequestsScreen), findsOneWidget);
    });
  });
}
