import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/notification_destination.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/features/student/presentation/notification/notification_navigation.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

const _child = '6a1f0c3e-2b4d-4e5f-8a9b-0c1d2e3f4a5b';
const _ref = '7b2e1d4f-3c5a-4f6b-9a0c-1d2e3f4a5b6c';
const _order = '0d7c2a52-1f3b-4a77-8c55-3e2f1a9b6c40';

// Đúng dạng JSON backend trả (notification.go + data jsonb)
NotificationModel _json(
  String type, {
  String? refType,
  String? refId,
  Map<String, Object?>? data,
}) => NotificationModel.fromJson({
  'id': 'n1',
  'title': 't',
  'notification_type': type,
  'created_at': '2026-12-04T00:00:00Z',
  'reference_type': ?refType,
  'reference_id': ?refId,
  'data': ?data,
});

NotificationDestination? _resolve(NotificationModel n, String role) =>
    resolveNotificationDestination(n, role: role);

void main() {
  group('published assignments and grades', () {
    test('student publication retains assignment and grade class IDs', () {
      expect(
        _resolve(
          _json(
            'assignment_published',
            refType: 'assignment',
            refId: _ref,
            data: {'assignment_id': _ref, 'class_id': _order},
          ),
          'STUDENT',
        ),
        const NotificationStudentAssignmentsDestination(_ref),
      );
      expect(
        _resolve(
          _json(
            'grade_published',
            refType: 'grade',
            refId: _ref,
            data: {'grade_id': _ref, 'class_id': _order},
          ),
          'STUDENT',
        ),
        const NotificationStudentGradesDestination(_order),
      );
    });
    test('parent grade notice keeps child scope and rejects missing scope', () {
      expect(
        _resolve(
          _json(
            'child_grade_published',
            refType: 'user',
            refId: _child,
            data: {'child_id': _child, 'grade_id': _ref, 'class_id': _order},
          ),
          'PARENT',
        ),
        const NotificationParentGradesDestination(_child),
      );
      expect(
        _resolve(
          _json(
            'child_grade_published',
            data: {'grade_id': _ref, 'class_id': _order},
          ),
          'PARENT',
        ),
        isNull,
      );
    });
    test('only teacher may open extension review for valid assignment', () {
      final n = _json(
        'assignment_extension_requested',
        refType: 'extension_request',
        refId: _ref,
        data: {'assignment_id': _order, 'request_id': _ref},
      );
      expect(
        _resolve(n, 'TEACHER'),
        const NotificationTeacherExtensionDestination(_order),
      );
      expect(_resolve(n, 'STUDENT'), isNull);
      expect(_resolve(n, 'PARENT'), isNull);
      expect(
        _resolve(
          _json(
            'assignment_extension_requested',
            refType: 'extension_request',
            refId: _ref,
            data: {'assignment_id': 'https://untrusted.example'},
          ),
          'TEACHER',
        ),
        isNull,
      );
    });
    test('wrong roles cannot open student or child grade destinations', () {
      final student = _json(
        'grade_published',
        refType: 'grade',
        refId: _ref,
        data: {'class_id': _order},
      );
      expect(_resolve(student, 'PARENT'), isNull);
      expect(_resolve(student, 'TEACHER'), isNull);
      final parent = _json(
        'child_grade_published',
        refType: 'user',
        refId: _child,
        data: {'grade_id': _ref, 'class_id': _order},
      );
      expect(_resolve(parent, 'STUDENT'), isNull);
    });
  });

  group('parent', () {
    test('lesson_reminder child_schedule should open that child schedule', () {
      // Nhắc giờ học và "Buổi học đã huỷ" cùng ref child_schedule = id con
      expect(
        _resolve(
          _json('lesson_reminder', refType: 'child_schedule', refId: _child),
          'PARENT',
        ),
        const NotificationParentScheduleDestination(_child),
      );
    });

    test('payment_success order should open the child order detail', () {
      expect(
        _resolve(
          _json(
            'payment_success',
            refType: 'order',
            refId: _order,
            data: {'order_id': _order, 'child_id': _child, 'parent_id': _ref},
          ),
          'PARENT',
        ),
        const NotificationParentOrderDestination(_child, _order),
      );
      // Thiếu child_id → không đoán con
      expect(
        _resolve(
          _json('payment_success', refType: 'order', refId: _order),
          'PARENT',
        ),
        isNull,
      );
    });
  });

  group('student', () {
    test('new_message should parse and open the conversation', () {
      final n = _json('new_message', refType: 'conversation', refId: _ref);
      expect(n.type, NotificationType.newMessage);
      expect(
        _resolve(n, 'STUDENT'),
        const NotificationConversationDestination(_ref),
      );
    });

    test('session_evaluated should open the evaluation detail', () {
      expect(
        _resolve(
          _json(
            'session_evaluated',
            refType: 'session_evaluation',
            refId: _ref,
          ),
          'STUDENT',
        ),
        const NotificationStudentEvaluationDestination(_ref),
      );
    });

    test('friend and group notices should open friends / groups', () {
      expect(
        _resolve(
          _json('friend_request', refType: 'friendship', refId: _ref),
          'STUDENT',
        ),
        const NotificationFriendsDestination(requests: true),
      );
      expect(
        _resolve(
          _json('friend_accepted', refType: 'user', refId: _ref),
          'STUDENT',
        ),
        const NotificationFriendsDestination(),
      );
      expect(
        _resolve(
          _json('group_added', refType: 'group', refId: _ref),
          'STUDENT',
        ),
        const NotificationGroupsDestination(),
      );
    });
  });

  group('teacher', () {
    test('lesson_reminder teacher_schedule should keep the session id', () {
      expect(
        _resolve(
          _json('lesson_reminder', refType: 'teacher_schedule', refId: _ref),
          'TEACHER',
        ),
        const NotificationTeacherSessionDestination(_ref),
      );
    });

    test('platform fee notices should open the teacher wallet', () {
      for (final refType in ['platform_subscription', 'platform_fee_invoice']) {
        expect(
          _resolve(_json('system', refType: refType, refId: _ref), 'TEACHER'),
          const NotificationTeacherWalletDestination(),
        );
      }
    });

    TeacherOccurrence occ(
      Map<String, dynamic> json,
      DateTime date, {
      String classId = 'cls-1',
    }) => TeacherOccurrence(
      json: json,
      date: date,
      classData: TeacherClassData({'id': classId}),
    );

    test('matchTeacherReminder should find session, schedule or class', () {
      final today = DateTime(2026, 12, 4);
      final rows = [
        occ({'session_id': 'sess-1'}, today),
        occ({'schedule_id': 'sch-1'}, today.add(const Duration(days: 1))),
        occ({'schedule_id': 'sch-1'}, today),
        occ({'session_id': 'sess-2'}, today, classId: 'cls-2'),
      ];

      expect(matchTeacherReminder(rows, 'sess-1', today).session, rows[0]);
      // Lịch lặp chưa sinh buổi → buổi dự kiến gần hôm nay nhất
      expect(matchTeacherReminder(rows, 'sch-1', today).session, rows[2]);
      final cancel = matchTeacherReminder(rows, 'cls-2', today);
      expect(cancel.session, isNull);
      expect(cancel.classRow, rows[3]);
    });
  });
}
