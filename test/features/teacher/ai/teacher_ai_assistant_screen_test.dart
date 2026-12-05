import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/ai/parent_personal_event_api.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/ai/teacher_ai_actions.dart';
import 'package:study/features/teacher/presentation/ai/teacher_ai_assistant_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_top_bar.dart';

class _Repo extends Mock implements AiRepository {}

class _Api extends Mock implements TeacherApi {}

/// Ghi lại lệnh gọi; [fail] = ném lỗi API như backend từ chối.
class _Gateway implements TeacherAiActionGateway {
  final calls = <String>[];
  TeacherAiSessionDraft? lastDraft;
  bool fail = false;

  Future<void> _call(String name) async {
    calls.add(name);
    if (fail) {
      throw DioException(
        requestOptions: RequestOptions(path: '/x'),
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: '/x'),
          statusCode: 409,
          data: {'message': 'conflict'},
        ),
      );
    }
  }

  @override
  Future<void> sendMessage(String recipientUserId, String text) =>
      _call('message:$recipientUserId:$text');

  @override
  Future<void> reviewAbsence(
    String requestId, {
    required bool approve,
    required String note,
  }) => _call('review:$requestId:$approve:$note');

  @override
  Future<void> extendDeadline(String assignmentId, DateTime endTime) =>
      _call('extend:$assignmentId');

  @override
  Future<void> createSession(String classId, TeacherAiSessionDraft draft) {
    lastDraft = draft;
    return _call('create:$classId:${draft.toJson()}');
  }

  @override
  Future<void> rescheduleSession(
    String classId,
    String sessionId,
    TeacherAiSessionDraft draft,
  ) {
    lastDraft = draft;
    return _call(
      'reschedule:$classId:$sessionId:${draft.toJson(withTopic: false)}',
    );
  }

  @override
  Future<void> cancelSession(String classId, String sessionId, String reason) =>
      _call('cancel:$classId:$sessionId:$reason');

  @override
  Future<void> createPersonalEvent(ParentPersonalEventDraft draft) =>
      _call('event:${draft.title}');

  @override
  Future<bool> startClassNow(
    BuildContext context,
    String classId, {
    required int minutes,
    String? topic,
  }) async {
    calls.add('start:$classId:$minutes');
    return !fail;
  }

  @override
  Future<bool> createLeaveRequest(
    BuildContext context,
    String sessionId,
    String reason,
  ) async {
    calls.add('leave:$sessionId:$reason');
    return !fail;
  }

  @override
  Future<void> openClass(BuildContext context, String classId) async =>
      calls.add('openClass:$classId');

  @override
  Future<void> openGrading(BuildContext context, String assignmentId) async =>
      calls.add('openGrading:$assignmentId');

  @override
  Future<void> openAbsenceRequests(BuildContext context) async =>
      calls.add('openAbsences');

  @override
  Future<void> openCourse(BuildContext context, String courseId) async =>
      calls.add('openCourse:$courseId');

  @override
  Future<Failure?> openLesson(BuildContext context, String lessonId) async {
    calls.add('openLesson:$lessonId');
    return null;
  }
}

const _approve = AiChatAction(
  kind: AiChatActionKind.approveAbsenceRequest,
  targetId: 'abs1',
  label: 'Duyệt đơn xin nghỉ của Lê Ngô An (buổi 2026-12-06)',
  text: 'Em mau khoẻ',
);

const _messageStudent = AiChatAction(
  kind: AiChatActionKind.messageStudent,
  targetId: 'u1',
  label: 'Gửi tin nhắn cho học sinh Trần Hải Long',
  text: 'Em nhớ nộp bài nhé.',
  recipientUserId: 'u1',
);

const _openClass = AiChatAction(
  kind: AiChatActionKind.openClass,
  targetId: 'cls1',
  label: 'Mở lớp PY-12',
);

// Kind của học viên: màn giảng viên phải lọc bỏ
const _messageTeacher = AiChatAction(
  kind: AiChatActionKind.messageTeacher,
  targetId: 't1',
  label: 'Thẻ của học viên',
  text: 'x',
  recipientUserId: 't1',
);

final _createSession = AiChatAction.tryParse({
  'kind': 'create_class_session',
  'target_id': 'cls1',
  'label': 'Thêm buổi học lớp PY-12 (09:00–10:30 07/12)',
  'payload': {
    'class_id': 'cls1',
    'date': '2026-12-07',
    'start_time': '09:00',
    'end_time': '10:30',
    'topic': 'Ôn tập vòng lặp',
  },
})!;

final _cancelSession = AiChatAction.tryParse({
  'kind': 'cancel_class_session',
  'target_id': 'ses1',
  'label': 'Huỷ buổi 9 lớp PY-12',
  'payload': {
    'class_id': 'cls1',
    'session_id': 'ses1',
    'cancel_reason': 'Nghỉ lễ',
    'session_date': '2026-12-09',
    'start_time': '18:00',
    'end_time': '19:30',
  },
})!;

void main() {
  setUpAll(() => registerFallbackValue(const AiChatRequest(message: 'x')));

  late _Repo repo;
  late _Gateway gateway;
  late List<AiChatRequest> requests;
  late StreamController<AiStreamEvent> events;
  final controllers = <StreamController<AiStreamEvent>>[];

  tearDown(() async {
    for (final c in controllers) {
      await c.close();
    }
    controllers.clear();
  });

  setUp(() {
    repo = _Repo();
    gateway = _Gateway();
    requests = [];
    when(
      () => repo.health(),
    ).thenAnswer((_) async => const Result.success(AiHealth(healthy: true)));
    when(
      () => repo.openChatStream(any(), cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((inv) async {
      requests.add(inv.positionalArguments.first as AiChatRequest);
      events = StreamController<AiStreamEvent>();
      controllers.add(events);
      return Result.success(AiChatStream(events: events.stream));
    });
  });

  Future<void> pump(WidgetTester tester, {String? classId}) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: TeacherAiAssistantScreen(
          api: _Api(),
          classId: classId,
          className: classId == null ? null : 'PY-12 · Python cơ bản',
          createCubit: (page, attachments) =>
              AiAssistantCubit(repo, page: page, attachments: attachments),
          runAction: (context, action) =>
              runTeacherAiAction(context, action, gateway: gateway),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> ask(WidgetTester tester, List<AiChatAction> actions) async {
    await tester.enterText(find.byKey(const Key('teacher_ai_input')), 'Hỏi');
    await tester.pump();
    await tester.tap(find.byKey(const Key('teacher_ai_send')));
    await tester.pump();
    events
      ..add(const AiStreamChunk('Lớp có 2 học viên cần chú ý.'))
      ..add(AiStreamDone('s1', actions));
    await tester.pumpAndSettle();
  }

  // Thẻ đang chạy có spinner vô hạn → không pumpAndSettle khi sheet mở
  Future<void> openSheet(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Finder card(AiChatAction a) => find.byKey(ValueKey('ai-action-1-${a.key}'));

  testWidgets('empty state shows teacher suggestions', (tester) async {
    await pump(tester);
    expect(find.text('Trợ lý giảng dạy'), findsOneWidget);
    expect(find.text('Còn đơn xin nghỉ nào chờ duyệt?'), findsOneWidget);
    expect(find.byKey(const Key('teacher_ai_class_chip')), findsNothing);
  });

  testWidgets('class context sends teacher_class page; ✕ asks in general', (
    tester,
  ) async {
    await pump(tester, classId: 'cls1');
    expect(find.text('PY-12 · Python cơ bản'), findsOneWidget);
    await ask(tester, const []);
    expect(requests.single.toJson()['page'], {
      'kind': 'teacher_class',
      'id': 'cls1',
      'path': '/teacher/classes/cls1',
    });
    expect(requests.single.toJson()['attachments'], [
      {'kind': 'class', 'id': 'cls1'},
    ]);

    await tester.tap(find.byKey(const Key('teacher_ai_class_remove')));
    await tester.pump();
    expect(find.byKey(const Key('teacher_ai_class_chip')), findsNothing);
    await tester.enterText(find.byKey(const Key('teacher_ai_input')), 'Chung');
    await tester.pump();
    await tester.tap(find.byKey(const Key('teacher_ai_send')));
    await tester.pump();
    expect(requests.last.toJson().containsKey('page'), isFalse);
    expect(requests.last.toJson().containsKey('attachments'), isFalse);
  });

  testWidgets('shows only teacher cards', (tester) async {
    await pump(tester);
    await ask(tester, [_messageTeacher, _approve, _openClass]);
    expect(find.text(_messageTeacher.label), findsNothing);
    expect(find.text(_approve.label), findsOneWidget);
    expect(find.text(_openClass.label), findsOneWidget);
  });

  testWidgets('approve card: confirm with note → API → done label', (
    tester,
  ) async {
    await pump(tester);
    await ask(tester, [_approve]);
    await tester.tap(card(_approve));
    await openSheet(tester);
    expect(find.text('Duyệt đơn xin nghỉ'), findsOneWidget);
    expect(find.text('Em mau khoẻ'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Duyệt'));
    await tester.pumpAndSettle();
    expect(gateway.calls, ['review:abs1:true:Em mau khoẻ']);
    expect(find.text('Đã duyệt đơn nghỉ'), findsWidgets);
    expect(find.text(_approve.label), findsNothing);
  });

  testWidgets('approve failure keeps the card', (tester) async {
    gateway.fail = true;
    await pump(tester);
    await ask(tester, [_approve]);
    await tester.tap(card(_approve));
    await openSheet(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Duyệt'));
    await tester.pumpAndSettle();
    expect(gateway.calls, hasLength(1));
    expect(find.text(_approve.label), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('create session sheet sends the prefilled payload', (
    tester,
  ) async {
    await pump(tester);
    await ask(tester, [_createSession]);
    await tester.tap(card(_createSession));
    await openSheet(tester);
    expect(find.text('Tạo buổi học'), findsOneWidget);
    expect(find.text('Ôn tập vòng lặp'), findsOneWidget);
    await tester.tap(find.byKey(const Key('teacher_ai_session_submit')));
    await tester.pumpAndSettle();
    expect(gateway.lastDraft!.toJson(), {
      'date': '2026-12-07',
      'start_time': '09:00',
      'end_time': '10:30',
      'topic': 'Ôn tập vòng lặp',
    });
    expect(gateway.calls.single, startsWith('create:cls1:'));
    expect(find.text('Đã tạo buổi học'), findsWidgets);
  });

  testWidgets('create session error stays in the sheet', (tester) async {
    gateway.fail = true;
    await pump(tester);
    await ask(tester, [_createSession]);
    await tester.tap(card(_createSession));
    await openSheet(tester);
    await tester.tap(find.byKey(const Key('teacher_ai_session_submit')));
    await openSheet(tester);
    expect(find.byKey(const Key('teacher_ai_session_error')), findsOneWidget);
    expect(find.text('Tạo buổi học'), findsOneWidget);
  });

  testWidgets('cancel session sends reason from payload', (tester) async {
    await pump(tester);
    await ask(tester, [_cancelSession]);
    await tester.tap(card(_cancelSession));
    await openSheet(tester);
    expect(find.text('Nghỉ lễ'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Huỷ buổi'));
    await tester.pumpAndSettle();
    expect(gateway.calls, ['cancel:cls1:ses1:Nghỉ lễ']);
    expect(find.text('Đã huỷ buổi học'), findsWidgets);
  });

  testWidgets('message student sends the edited draft', (tester) async {
    await pump(tester);
    await ask(tester, [_messageStudent]);
    await tester.tap(card(_messageStudent));
    await openSheet(tester);
    expect(find.text('Gửi qua tin nhắn với học viên'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('parent-ai-action-send')));
    await tester.pumpAndSettle();
    expect(gateway.calls, ['message:u1:Em nhớ nộp bài nhé.']);
    expect(find.text('Đã nhắn học sinh Trần Hải Long'), findsOneWidget);
  });

  testWidgets('open class navigates without a done state', (tester) async {
    await pump(tester);
    await ask(tester, [_openClass]);
    await tester.tap(card(_openClass));
    await openSheet(tester);
    expect(gateway.calls, ['openClass:cls1']);
    expect(find.text(_openClass.label), findsOneWidget);
  });

  testWidgets('top bar shows assistant button only with a callback', (
    tester,
  ) async {
    var taps = 0;
    Widget bar(VoidCallback? onAssistant) => MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: Scaffold(
        body: TeacherTopBar(
          title: 'Chào',
          onMessagesTap: () {},
          onNotificationsTap: () {},
          onAssistantTap: onAssistant,
        ),
      ),
    );
    await tester.pumpWidget(bar(null));
    expect(find.byKey(const Key('teacher_top_bar_assistant')), findsNothing);
    await tester.pumpWidget(bar(() => taps++));
    await tester.tap(find.byKey(const Key('teacher_top_bar_assistant')));
    expect(taps, 1);
  });
}
