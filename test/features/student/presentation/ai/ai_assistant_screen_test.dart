import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/features/student/presentation/ai/ai_action_navigator.dart';
import 'package:study/features/student/presentation/ai/ai_assistant_screen.dart';

class _Repo extends Mock implements AiRepository {}

class _Messages extends Mock implements MessagesRepository {}

/// Ghi lại lần mở; trả lỗi cấu hình sẵn thay vì push màn thật.
class _FakeNavigator implements AiActionNavigator {
  final opened = <String>[];
  Failure? failure;

  @override
  Future<Failure?> openCourse(BuildContext context, String courseId) async {
    opened.add('course:$courseId');
    return failure;
  }

  @override
  Future<Failure?> openLesson(BuildContext context, String lessonId) async {
    opened.add('lesson:$lessonId');
    return failure;
  }
}

const _actions = [
  AiChatAction(
    kind: AiChatActionKind.openLesson,
    targetId: 'l9',
    label: 'Mở bài học Vòng lặp while',
  ),
  AiChatAction(
    kind: AiChatActionKind.openCourse,
    targetId: 'c1',
    label: 'Xem khoá học Lập trình Python cơ bản cho người mới bắt đầu',
  ),
  AiChatAction(
    kind: AiChatActionKind.messageTeacher,
    targetId: 't1',
    label: 'Gửi tin nhắn cho giảng viên Nguyễn Thu Hà',
    text: 'Em chào cô, em làm bài vòng lặp bị sai test 2.',
    recipientUserId: 't1',
  ),
];

const _lesson = AiLessonContext(
  lessonId: 'l1',
  title: 'Vòng lặp for trong Dart và những lỗi thường gặp khi lặp danh sách',
);

void main() {
  setUpAll(() => registerFallbackValue(const AiChatRequest(message: 'x')));

  group('AiAssistantScreen', () {
    late _Repo repo;
    late _Messages messages;
    late _FakeNavigator navigator;
    late AiAssistantCubit cubit;
    late StreamController<AiStreamEvent> events;

    setUp(() {
      repo = _Repo();
      when(
        () =>
            repo.openChatStream(any(), cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) async {
        events = StreamController<AiStreamEvent>();
        return Result.success(AiChatStream(events: events.stream));
      });
      messages = _Messages();
      navigator = _FakeNavigator();
      cubit = AiAssistantCubit(repo, lesson: _lesson, messages: messages);
    });

    tearDown(() => cubit.close());

    Future<void> pump(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
      Size size = const Size(390, 800),
      double textScale = 1,
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: BlocProvider.value(
            value: cubit,
            child: AiAssistantScreen(navigator: navigator),
          ),
        ),
      );
      await tester.pump();
    }

    Future<void> ask(WidgetTester tester, String text) async {
      await tester.enterText(find.byKey(const ValueKey('ai-input')), text);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('ai-send')));
      await tester.pump();
    }

    testWidgets('should show lesson chip and empty state in vi and en', (
      tester,
    ) async {
      await pump(tester);
      expect(find.textContaining('Đang hỏi về: Vòng lặp'), findsOneWidget);
      expect(find.text('Hỏi trợ lý AI về bài học của bạn'), findsOneWidget);

      await pump(tester, locale: const Locale('en'));
      expect(find.textContaining('Asking about: Vòng lặp'), findsOneWidget);
      expect(find.text('AI assistant'), findsOneWidget);
    });

    testWidgets('should remove lesson context when chip deleted', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byTooltip('Bỏ ngữ cảnh bài học'));
      await tester.pump();
      expect(find.byKey(const ValueKey('ai-lesson-chip')), findsNothing);
      expect(cubit.state.hasLessonContext, isFalse);
    });

    testWidgets('should render streamed answer progressively and copy code', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      await pump(tester);
      await ask(tester, 'Vòng lặp là gì?');
      expect(find.text('Vòng lặp là gì?'), findsOneWidget);
      expect(find.text('Đang trả lời…'), findsOneWidget);
      // Đang trả lời: nút gửi thành nút dừng
      expect(find.byKey(const ValueKey('ai-send')), findsNothing);
      expect(find.byKey(const ValueKey('ai-stop')), findsOneWidget);

      events.add(const AiStreamChunk('Dùng **for**:\n```dart\nfor (;;) {}'));
      await tester.pump();
      expect(find.text('Đang trả lời…'), findsNothing);
      expect(find.textContaining('Dùng', findRichText: true), findsOneWidget);
      expect(find.text('for (;;) {}'), findsOneWidget);

      events
        ..add(const AiStreamChunk('\n```'))
        ..add(const AiStreamDone());
      await tester.pump();
      expect(find.byKey(const ValueKey('ai-send')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('ai-copy-code')));
      await tester.pump();
      expect(copied, 'for (;;) {}');
      expect(find.text('Đã sao chép'), findsOneWidget);
    });

    testWidgets('should stop answer when stop tapped', (tester) async {
      await pump(tester);
      await ask(tester, 'Câu hỏi');
      events.add(const AiStreamChunk('Một phần'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('ai-stop')));
      await tester.pump();
      expect(find.text('Đã dừng'), findsOneWidget);
      expect(cubit.state.isResponding, isFalse);
    });

    testWidgets('should show rate limit message with seconds and retry', (
      tester,
    ) async {
      when(
        () =>
            repo.openChatStream(any(), cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) async => Result.failure(aiRateLimitedFailure(25)));
      await pump(tester);
      await ask(tester, 'Câu hỏi');
      await tester.pump();
      expect(
        find.text('Bạn gửi quá nhanh. Thử lại sau 25 giây.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('ai-retry')), findsOneWidget);
    });

    testWidgets('should show unavailable banner and recheck health', (
      tester,
    ) async {
      when(
        () => repo.health(),
      ).thenAnswer((_) async => const Result.success(AiHealth(healthy: false)));
      await cubit.checkHealth();
      await pump(tester);
      expect(
        find.text('Trợ lý AI tạm không khả dụng. Vui lòng thử lại sau.'),
        findsOneWidget,
      );
      await tester.enterText(find.byKey(const ValueKey('ai-input')), 'x');
      await tester.pump();
      final send = tester.widget<IconButton>(
        find.byKey(const ValueKey('ai-send')),
      );
      expect(send.onPressed, isNull);

      when(
        () => repo.health(),
      ).thenAnswer((_) async => const Result.success(AiHealth(healthy: true)));
      await tester.tap(find.byKey(const ValueKey('ai-health-retry')));
      await tester.pump();
      expect(find.byKey(const ValueKey('ai-health-retry')), findsNothing);
    });

    Future<void> answer(WidgetTester tester) async {
      await ask(tester, 'Khi nào dùng while?');
      events.add(const AiStreamChunk('Dùng while khi chưa biết số lần lặp.'));
      await tester.pump();
      // Đang stream: chưa hiện thẻ
      expect(find.text('Mở bài học Vòng lặp while'), findsNothing);
      events.add(const AiStreamDone('s1', _actions));
      await tester.pump();
    }

    Finder card(String key) => find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.endsWith(key),
    );

    testWidgets('should show action cards after answer and open in app', (
      tester,
    ) async {
      await pump(tester);
      await answer(tester);
      expect(find.text('Mở bài học Vòng lặp while'), findsOneWidget);
      expect(
        find.text('Gửi tin nhắn cho giảng viên Nguyễn Thu Hà'),
        findsOneWidget,
      );
      // Vùng chạm >= 48dp
      expect(
        tester.getSize(card('open_lesson|l9')).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.text('Mở bài học Vòng lặp while'));
      await tester.pump();
      await tester.tap(
        find.text('Xem khoá học Lập trình Python cơ bản cho người mới bắt đầu'),
      );
      await tester.pump();
      expect(navigator.opened, ['lesson:l9', 'course:c1']);
      final handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(card('open_lesson|l9')),
        matchesSemantics(
          label: 'Mở bài học Vòng lặp while',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('should show red snackbar when lesson is forbidden', (
      tester,
    ) async {
      navigator.failure = const ServerFailure(statusCode: 403);
      await pump(tester);
      await answer(tester);
      await tester.tap(find.text('Mở bài học Vòng lặp while'));
      await tester.pump();
      expect(find.text('Bạn chưa có quyền xem nội dung này'), findsOneWidget);
      final bar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(
        bar.backgroundColor,
        Theme.of(tester.element(find.byType(SnackBar))).colorScheme.error,
      );
    });

    testWidgets('should send teacher message then mark card as sent', (
      tester,
    ) async {
      final sendDone = Completer<ApiResult<ConversationMessage>>();
      when(() => messages.openDirect('t1')).thenAnswer(
        (_) async => const Result.success(Conversation(id: 'conv1')),
      );
      when(
        () => messages.sendMessage(any(), any()),
      ).thenAnswer((_) => sendDone.future);
      await pump(tester);
      await answer(tester);
      await tester.tap(find.text('Gửi tin nhắn cho giảng viên Nguyễn Thu Hà'));
      await tester.pumpAndSettle();
      final input = find.byKey(const ValueKey('ai-action-message-input'));
      expect(
        find.text('Em chào cô, em làm bài vòng lặp bị sai test 2.'),
        findsOneWidget,
      );
      await tester.enterText(input, 'Em chào cô, cô xem giúp em ạ');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('ai-action-send')));
      await tester.pump();
      // Đang gửi: nút khoá, bấm lại không gửi trùng
      expect(find.text('Đang gửi'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('ai-action-send')),
        warnIfMissed: false,
      );
      await tester.pump();
      sendDone.complete(
        const Result.success(
          ConversationMessage(id: 'm1', conversationId: 'conv1'),
        ),
      );
      await tester.pumpAndSettle();
      verify(
        () => messages.sendMessage('conv1', 'Em chào cô, cô xem giúp em ạ'),
      ).called(1);
      expect(find.text('Đã gửi tin nhắn'), findsOneWidget);
      expect(find.text('Đã nhắn giảng viên Nguyễn Thu Hà'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      // Đã gửi: bấm lại không mở sheet
      await tester.tap(find.text('Đã nhắn giảng viên Nguyễn Thu Hà'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('ai-action-message-input')),
        findsNothing,
      );
    });

    testWidgets('should keep text and allow retry when send fails', (
      tester,
    ) async {
      var fail = true;
      when(() => messages.openDirect('t1')).thenAnswer(
        (_) async => const Result.success(Conversation(id: 'conv1')),
      );
      when(() => messages.sendMessage(any(), any())).thenAnswer(
        (_) async => fail
            ? const Result.failure(NetworkFailure())
            : const Result.success(
                ConversationMessage(id: 'm1', conversationId: 'conv1'),
              ),
      );
      await pump(tester);
      await answer(tester);
      await tester.tap(find.text('Gửi tin nhắn cho giảng viên Nguyễn Thu Hà'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('ai-action-message-input')),
        'Tin đã sửa',
      );
      await tester.tap(find.byKey(const ValueKey('ai-action-send')));
      await tester.pumpAndSettle();
      expect(find.text('Chưa gửi được. Thử lại nhé.'), findsOneWidget);
      expect(find.text('Tin đã sửa'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(cubit.state.messages.last.sentActions, isEmpty);

      fail = false;
      await tester.tap(find.byKey(const ValueKey('ai-action-send')));
      await tester.pumpAndSettle();
      verify(() => messages.sendMessage('conv1', 'Tin đã sửa')).called(2);
      expect(find.text('Đã nhắn giảng viên Nguyễn Thu Hà'), findsOneWidget);
    });

    for (final width in const [320.0, 390.0, 768.0, 1024.0]) {
      testWidgets('should not overflow at width $width with text scale 2', (
        tester,
      ) async {
        when(() => repo.health()).thenAnswer(
          (_) async => const Result.success(AiHealth(healthy: false)),
        );
        await cubit.checkHealth();
        await pump(tester, size: Size(width, 700), textScale: 2);
        when(() => repo.health()).thenAnswer(
          (_) async => const Result.success(AiHealth(healthy: true)),
        );
        await cubit.checkHealth();
        await tester.pump();
        await ask(tester, 'Một câu hỏi khá dài để kiểm tra bố cục ' * 3);
        events
          ..add(
            const AiStreamChunk(
              '# Tiêu đề rất dài cho câu trả lời\n'
              '1. Bước đầu tiên với **chữ đậm** và `code`\n'
              '```\nfinal veryLongVariableName = List.generate(100, (i) => i * i).where((x) => x.isEven).toList();\n```',
            ),
          )
          ..add(const AiStreamDone(null, _actions));
        await tester.pump();
        expect(tester.takeException(), isNull);
        // Nhãn dài xuống dòng, không cắt
        expect(
          find.text(
            'Xem khoá học Lập trình Python cơ bản cho người mới bắt đầu',
          ),
          findsOneWidget,
        );
      });
    }
  });
}
