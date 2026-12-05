import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/ai/ai_models.dart';

// Payload đúng hình backend dựng (ai_platform_tools_actions_schedule.go,
// _planned.go, _teacher_actions.go)
const _class = '11111111-1111-1111-1111-111111111111';
const _session = '22222222-2222-2222-2222-222222222222';

Map<String, Object?> _raw(
  String kind, {
  String target = _class,
  String label = 'Thẻ',
  String? text,
  String? recipient,
  Map<String, Object?>? payload,
}) => {
  'kind': kind,
  'target_id': target,
  'label': label,
  'text': ?text,
  'recipient_user_id': ?recipient,
  'payload': ?payload,
};

void main() {
  group('AiChatAction teacher kinds', () {
    test('parses every teacher kind with backend payloads', () {
      final list = AiChatAction.parseList([
        _raw('message_student', text: 'Nộp bài nhé', recipient: 'u1'),
        _raw('message_parent', text: 'Chào anh', recipient: 'p1'),
        _raw('approve_absence_request', target: 'a1', text: 'Mau khoẻ'),
        _raw('reject_absence_request', target: 'a2'),
        _raw('open_class'),
        _raw('open_grading', target: 'as1'),
        _raw('open_absence_requests', target: 'a3'),
        _raw(
          'extend_assignment_deadline',
          target: 'as1',
          payload: {
            'assignment_id': 'as1',
            'end_time': '2026-12-10T23:59:00+07:00',
            'previous_end_time': '2026-12-06T23:59:00+07:00',
          },
        ),
        _raw(
          'create_leave_request',
          target: _session,
          payload: {'session_id': _session, 'class_id': _class, 'reason': 'Ốm'},
        ),
        _raw(
          'create_class_session',
          payload: {
            'class_id': _class,
            'date': '2026-12-07',
            'start_time': '09:00',
            'end_time': '10:30',
            'topic': 'Ôn tập',
          },
        ),
        _raw(
          'reschedule_class_session',
          target: _session,
          payload: {
            'class_id': _class,
            'session_id': _session,
            'date': '2026-12-08',
            'start_time': '18:00',
            'end_time': '19:30',
          },
        ),
        _raw(
          'cancel_class_session',
          target: _session,
          payload: {
            'class_id': _class,
            'session_id': _session,
            'cancel_reason': 'Nghỉ lễ',
            'session_date': '2026-12-09',
            'start_time': '18:00',
            'end_time': '19:30',
          },
        ),
        _raw(
          'start_class_now',
          payload: {'class_id': _class, 'duration_minutes': 90},
        ),
      ]);
      expect(list.map((a) => a.kind.wire), [
        'message_student',
        'message_parent',
        'approve_absence_request',
        'reject_absence_request',
        'open_class',
        'open_grading',
        'open_absence_requests',
        'extend_assignment_deadline',
        'create_leave_request',
        'create_class_session',
        'reschedule_class_session',
        'cancel_class_session',
        'start_class_now',
      ]);
      expect(list.every((a) => a.kind.teacher), isTrue);
      expect(list.any((a) => a.kind.student || a.kind.parent), isFalse);

      expect(list[2].text, 'Mau khoẻ');
      expect(list[7].newDeadline, DateTime.parse('2026-12-10T23:59:00+07:00'));
      expect(list[8].leaveReason, 'Ốm');
      expect(list[9].classId, _class);
      expect(list[9].sessionDate, '2026-12-07');
      expect(list[9].sessionTopic, 'Ôn tập');
      expect(list[10].classId, _class);
      expect(list[10].sessionStartTime, '18:00');
      expect(list[11].cancelReason, 'Nghỉ lễ');
      expect(list[11].sessionDate, '2026-12-09');
      expect(list[12].durationMinutes, 90);
      expect(list[12].classId, _class);
    });

    test('drops teacher cards missing required data', () {
      final list = AiChatAction.parseList([
        // Tin nhắn thiếu người nhận
        _raw('message_student', text: 'Hi'),
        // Kết thúc trước bắt đầu
        _raw(
          'create_class_session',
          payload: {
            'class_id': _class,
            'date': '2026-12-07',
            'start_time': '10:00',
            'end_time': '09:00',
          },
        ),
        // Dời buổi thiếu class_id
        _raw(
          'reschedule_class_session',
          target: _session,
          payload: {
            'date': '2026-12-08',
            'start_time': '18:00',
            'end_time': '19:30',
          },
        ),
        // Ngoài khoảng 30..240 phút
        _raw(
          'start_class_now',
          payload: {'class_id': _class, 'duration_minutes': 300},
        ),
        _raw('extend_assignment_deadline', target: 'as1', payload: {}),
        _raw('create_leave_request', target: _session, payload: {}),
      ]);
      expect(list, isEmpty);
    });

    test('same session target with different slots keeps both cards', () {
      Map<String, Object?> slot(String start, String end) => _raw(
        'create_class_session',
        payload: {
          'class_id': _class,
          'date': '2026-12-07',
          'start_time': start,
          'end_time': end,
        },
      );
      final list = AiChatAction.parseList([
        slot('09:00', '10:00'),
        slot('14:00', '15:00'),
        slot('09:00', '10:00'),
      ]);
      expect(list, hasLength(2));
    });

    test('student/parent flags of old kinds are unchanged', () {
      expect(AiChatActionKind.messageTeacher.student, isTrue);
      expect(AiChatActionKind.messageTeacher.parent, isTrue);
      expect(AiChatActionKind.messageTeacher.teacher, isFalse);
      expect(AiChatActionKind.messageChild.parent, isTrue);
      expect(AiChatActionKind.messageChild.teacher, isFalse);
      expect(AiChatActionKind.createPersonalEvent.teacher, isTrue);
      expect(AiChatActionKind.openCourse.teacher, isTrue);
    });
  });
}
