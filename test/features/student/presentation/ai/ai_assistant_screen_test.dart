import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';
import 'package:study/features/student/presentation/ai/ai_assistant_screen.dart';

class _Repo extends Mock implements AiRepository {}

const _lesson = AiLessonContext(
  lessonId: 'l1',
  title: 'Vòng lặp for trong Dart và những lỗi thường gặp khi lặp danh sách',
);

void main() {
  setUpAll(() => registerFallbackValue(const AiChatRequest(message: 'x')));

  group('AiAssistantScreen', () {
    late _Repo repo;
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
      cubit = AiAssistantCubit(repo, lesson: _lesson);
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
            child: const AiAssistantScreen(),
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
          ..add(const AiStreamDone());
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
