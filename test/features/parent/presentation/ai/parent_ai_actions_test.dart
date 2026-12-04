import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/ai/parent_personal_event_api.dart';
import 'package:study/features/parent/presentation/ai/parent_ai_actions.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_state.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/presentation/ai/ai_action_cards.dart';

/// Ghi lại lời gọi API; trả lỗi cấu hình sẵn.
class _FakeGateway implements ParentAiActionGateway {
  final calls = <String>[];
  ParentPersonalEventDraft? draft;
  Failure? failure;

  @override
  Future<Failure?> sendMessage(String recipientUserId, String text) async {
    calls.add('msg:$recipientUserId:$text');
    return failure;
  }

  @override
  Future<Failure?> saveEvaluationNote(
    String childId,
    String evaluationId,
    String note,
  ) async {
    calls.add('note:$childId:$evaluationId:$note');
    return failure;
  }

  @override
  Future<Failure?> createPersonalEvent(ParentPersonalEventDraft d) async {
    calls.add('event:${d.title}');
    draft = d;
    return failure;
  }

  @override
  Future<void> openTuition(BuildContext context, String childId) async =>
      calls.add('tuition:$childId');

  @override
  Future<void> openCourse(
    BuildContext context,
    String courseId, {
    required String childId,
  }) async => calls.add('course:$courseId:$childId');
}

final _messageChild = AiChatAction.tryParse({
  'kind': 'message_child',
  'target_id': 'c1',
  'label': 'Gửi tin nhắn cho Minh Anh',
  'text': 'Con nhớ nộp bài nhé',
  'recipient_user_id': 'c1',
})!;

final _note = AiChatAction.tryParse({
  'kind': 'add_evaluation_note',
  'target_id': 'e1',
  'label': 'Gửi lời nhắn cho giảng viên về buổi "Buổi 8"',
  'text': 'Cảm ơn thầy',
  'payload': {'child_id': 'c1', 'evaluation_id': 'e1', 'note': 'Cảm ơn thầy'},
})!;

final _event = AiChatAction.tryParse({
  'kind': 'create_personal_event',
  'target_id': '',
  'label': 'Thêm vào lịch cá nhân: Kèm con ôn',
  'payload': {
    'title': 'Kèm con ôn',
    'start_time': '2030-12-07T09:00:00+07:00',
    'end_time': '2030-12-07T10:00:00+07:00',
    'description': 'Bài 3',
  },
})!;

final _tuition = AiChatAction.tryParse({
  'kind': 'open_tuition',
  'target_id': 'c1',
  'label': 'Xem học phí của Minh Anh',
})!;

final _course = AiChatAction.tryParse({
  'kind': 'open_course',
  'target_id': 'k1',
  'label': 'Xem khoá học Python',
})!;

void main() {
  late _FakeGateway gateway;
  bool? result;

  setUp(() {
    gateway = _FakeGateway();
    result = null;
  });

  Future<void> pump(
    WidgetTester tester,
    AiChatAction action, {
    String childId = 'c1',
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: const [Locale('vi'), Locale('en')],
        localizationsDelegates: appLocalizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await runParentAiAction(
                context,
                action,
                childId: childId,
                gateway: gateway,
              ),
              child: const Text('run'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('run'));
    await tester.pumpAndSettle();
  }

  final send = find.byKey(const ValueKey('parent-ai-action-send'));
  final input = find.byKey(const ValueKey('parent-ai-action-input'));

  testWidgets('message_child: sửa tin rồi gửi tới recipient → true', (
    tester,
  ) async {
    await pump(tester, _messageChild);
    expect(find.text('Con nhớ nộp bài nhé'), findsOneWidget);
    expect(find.text('Gửi qua tin nhắn với con'), findsOneWidget);
    await tester.enterText(input, 'Con làm bài đi');
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(gateway.calls, ['msg:c1:Con làm bài đi']);
    expect(result, isTrue);
    expect(find.text('Đã gửi tin nhắn'), findsOneWidget);
  });

  testWidgets('message_child: huỷ → false, không gọi API', (tester) async {
    await pump(tester, _messageChild);
    await tester.tap(find.byKey(const ValueKey('parent-ai-action-cancel')));
    await tester.pumpAndSettle();
    expect(gateway.calls, isEmpty);
    expect(result, isFalse);
  });

  testWidgets('add_evaluation_note: gửi theo child_id của payload', (
    tester,
  ) async {
    await pump(tester, _note, childId: 'c9');
    expect(find.text('Cảm ơn thầy'), findsOneWidget);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(gateway.calls, ['note:c1:e1:Cảm ơn thầy']);
    expect(result, isTrue);
    expect(find.text('Đã gửi lời nhắn cho giảng viên'), findsOneWidget);
  });

  testWidgets('add_evaluation_note: hết quyền → đóng sheet, toast đỏ, false', (
    tester,
  ) async {
    gateway.failure = const ServerFailure(statusCode: 403);
    await pump(tester, _note);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(result, isFalse);
    expect(input, findsNothing);
    expect(find.text('Con đã tắt quyền xem tiến độ'), findsOneWidget);
  });

  testWidgets('lỗi khác: giữ sheet, báo lỗi, cho thử lại', (tester) async {
    gateway.failure = const ServerFailure(statusCode: 500);
    await pump(tester, _note);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(input, findsOneWidget);
    expect(find.text('Chưa gửi được. Thử lại nhé.'), findsOneWidget);
    expect(result, isNull);
    gateway.failure = null;
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(gateway.calls, hasLength(2));
  });

  testWidgets('create_personal_event: điền sẵn, Thêm gửi đúng giờ', (
    tester,
  ) async {
    await pump(tester, _event);
    expect(find.text('Kèm con ôn'), findsOneWidget);
    expect(find.text('Bài 3'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('parent-ai-event-add')));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    final d = gateway.draft!;
    expect(d.start.isAtSameMomentAs(DateTime.utc(2030, 12, 7, 2)), isTrue);
    expect(d.end.isAtSameMomentAs(DateTime.utc(2030, 12, 7, 3)), isTrue);
    expect(d.toJson(), {
      'title': 'Kèm con ôn',
      'start_time': '2030-12-07T02:00:00Z',
      'end_time': '2030-12-07T03:00:00Z',
      'is_all_day': false,
      'description': 'Bài 3',
    });
    expect(find.text('Đã thêm vào lịch cá nhân'), findsOneWidget);
  });

  testWidgets('create_personal_event: lỗi → false khi huỷ, giữ thẻ', (
    tester,
  ) async {
    gateway.failure = const UnknownFailure();
    await pump(tester, _event);
    await tester.tap(find.byKey(const ValueKey('parent-ai-event-add')));
    await tester.pumpAndSettle();
    expect(find.text('Chưa gửi được. Thử lại nhé.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('parent-ai-action-cancel')));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('open_tuition / open_course: điều hướng, trả false', (
    tester,
  ) async {
    await pump(tester, _tuition, childId: 'c9');
    expect(result, isFalse);
    await pump(tester, _course);
    expect(result, isFalse);
    expect(gateway.calls, ['tuition:c1', 'course:k1:c1']);
  });

  group('AiActionList', () {
    final message = AiChatMessage(
      id: 1,
      role: AiMessageRole.assistant,
      text: 'ok',
      actions: [_course, _messageChild, _note, _event, _tuition],
      sentActions: {_note.key},
    );

    Future<void> list(WidgetTester tester, {required bool parent}) =>
        tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: const [Locale('vi'), Locale('en')],
            localizationsDelegates: appLocalizationsDelegates,
            home: Scaffold(
              body: AiActionList(
                message: message,
                onTap: (_) {},
                parent: parent,
              ),
            ),
          ),
        );

    testWidgets('màn học viên ẩn thẻ phụ huynh', (tester) async {
      await list(tester, parent: false);
      expect(find.byType(AiActionButton), findsOneWidget);
      expect(find.text('Xem khoá học Python'), findsOneWidget);
    });

    testWidgets('màn phụ huynh hiện đủ, thẻ đã gửi đổi nhãn', (tester) async {
      await list(tester, parent: true);
      expect(find.byType(AiActionButton), findsNWidgets(5));
      expect(find.text('Đã gửi lời nhắn'), findsOneWidget);
    });
  });
}
