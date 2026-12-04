import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/ai/ai_models.dart';

// Shape giống dto.AIChatAction do backend dựng (ai_platform_tools_actions*.go)
Map<String, Object?> _note({
  String target = 'e1',
  Object? payload = const {
    'child_id': 'c1',
    'evaluation_id': 'e1',
    'note': 'Cảm ơn thầy',
  },
}) => {
  'kind': 'add_evaluation_note',
  'target_id': target,
  'label': 'Gửi lời nhắn cho giảng viên về buổi "Buổi 8"',
  'href': '/parent/children/c1',
  'text': 'Cảm ơn thầy',
  'payload': payload,
};

Map<String, Object?> _event({
  String start = '2026-12-07T09:00:00+07:00',
  String end = '2026-12-07T10:00:00+07:00',
  String title = 'Kèm con ôn vòng lặp',
}) => {
  'kind': 'create_personal_event',
  'target_id': '',
  'label': 'Thêm vào lịch cá nhân: $title',
  'href': '/schedule',
  'payload': {
    'title': title,
    'start_time': start,
    'end_time': end,
    'is_all_day': false,
    'description': 'Làm lại bài 3',
  },
};

void main() {
  test('wire của kind phụ huynh khớp backend', () {
    expect(AiChatActionKind.messageChild.wire, 'message_child');
    expect(AiChatActionKind.addEvaluationNote.wire, 'add_evaluation_note');
    expect(AiChatActionKind.openTuition.wire, 'open_tuition');
    expect(AiChatActionKind.createPersonalEvent.wire, 'create_personal_event');
    // Màn học viên chỉ hiện kind học viên
    expect(AiChatActionKind.values.where((k) => k.student), [
      AiChatActionKind.openCourse,
      AiChatActionKind.openLesson,
      AiChatActionKind.messageTeacher,
    ]);
  });

  group('message_child', () {
    test('cần text + recipient', () {
      final a = AiChatAction.tryParse({
        'kind': 'message_child',
        'target_id': 'c1',
        'label': 'Gửi tin nhắn cho Minh Anh',
        'text': 'Con nhớ nộp bài nhé',
        'recipient_user_id': 'c1',
      });
      expect(a?.kind, AiChatActionKind.messageChild);
      expect(a?.recipientUserId, 'c1');
      expect(a?.childId, 'c1');
      expect(
        AiChatAction.tryParse({
          'kind': 'message_child',
          'target_id': 'c1',
          'label': 'x',
          'text': 'hi',
        }),
        isNull,
      );
    });
  });

  group('add_evaluation_note', () {
    test('đọc payload child_id, evaluation_id, note', () {
      final a = AiChatAction.tryParse(_note())!;
      expect(a.kind, AiChatActionKind.addEvaluationNote);
      expect(a.targetId, 'e1');
      expect(a.childId, 'c1');
      expect(a.evaluationNote, 'Cảm ơn thầy');
      expect(a.payload['evaluation_id'], 'e1');
    });

    test('thiếu child_id / evaluation_id lệch target / note quá 500 → bỏ', () {
      expect(
        AiChatAction.tryParse(
          _note(payload: const {'evaluation_id': 'e1', 'note': 'x'}),
        ),
        isNull,
      );
      expect(AiChatAction.tryParse(_note(target: 'e2')), isNull);
      expect(
        AiChatAction.tryParse(
          _note(
            payload: {
              'child_id': 'c1',
              'evaluation_id': 'e1',
              'note': 'a' * 501,
            },
          ),
        ),
        isNull,
      );
      expect(AiChatAction.tryParse(_note(payload: 'bad')), isNull);
    });
  });

  test('open_tuition: target là con', () {
    final a = AiChatAction.tryParse({
      'kind': 'open_tuition',
      'target_id': 'c1',
      'label': 'Xem học phí của Minh Anh',
      'href': '/parent/children/c1?tab=tuition',
    });
    expect(a?.kind, AiChatActionKind.openTuition);
    expect(a?.childId, 'c1');
    expect(
      AiChatAction.tryParse({
        'kind': 'open_tuition',
        'target_id': '',
        'label': 'x',
      }),
      isNull,
    );
  });

  group('create_personal_event', () {
    test('target rỗng vẫn hợp lệ, đọc giờ RFC3339', () {
      final a = AiChatAction.tryParse(_event())!;
      expect(a.kind, AiChatActionKind.createPersonalEvent);
      expect(a.targetId, '');
      expect(a.eventTitle, 'Kèm con ôn vòng lặp');
      expect(a.eventStart, DateTime.utc(2026, 12, 7, 2));
      expect(a.eventEnd, DateTime.utc(2026, 12, 7, 3));
      expect(a.eventDescription, 'Làm lại bài 3');
    });

    test('giờ hỏng / kết thúc trước bắt đầu / thiếu tiêu đề → bỏ', () {
      expect(AiChatAction.tryParse(_event(start: 'bad')), isNull);
      expect(
        AiChatAction.tryParse(_event(end: '2026-12-07T08:00:00+07:00')),
        isNull,
      );
      expect(AiChatAction.tryParse(_event(title: ' ')), isNull);
    });

    test('hai sự kiện khác giờ không bị gộp', () {
      final list = AiChatAction.parseList([
        _event(),
        _event(
          start: '2026-12-08T09:00:00+07:00',
          end: '2026-12-08T10:00:00+07:00',
        ),
        _event(),
      ]);
      expect(list, hasLength(2));
    });
  });

  test('kind cũ giữ nguyên: target rỗng vẫn bị bỏ', () {
    expect(
      AiChatAction.tryParse({
        'kind': 'open_course',
        'target_id': '',
        'label': 'Xem khoá',
      }),
      isNull,
    );
    final a = AiChatAction.tryParse({
      'kind': 'open_course',
      'target_id': 'k1',
      'label': 'Xem khoá',
    });
    expect(a?.key, 'open_course|k1');
    expect(a?.payload, isEmpty);
  });
}
