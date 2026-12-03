import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';

class _Repo extends Mock implements AiRepository {}

class _Messages extends Mock implements MessagesRepository {}

const _course = AiChatAction(
  kind: AiChatActionKind.openCourse,
  targetId: 'c1',
  label: 'Xem khoá học Python',
);
const _teacher = AiChatAction(
  kind: AiChatActionKind.messageTeacher,
  targetId: 't1',
  label: 'Gửi tin nhắn cho giảng viên Hà',
  text: 'Em chào cô',
  recipientUserId: 't1',
);

void main() {
  setUpAll(() => registerFallbackValue(const AiChatRequest(message: 'x')));

  group('AiAssistantCubit', () {
    late _Repo repo;
    late AiAssistantCubit cubit;
    late StreamController<AiStreamEvent> events;
    final requests = <AiChatRequest>[];
    CancelToken? lastToken;

    void stubStream({String? header = 's1'}) {
      when(
        () =>
            repo.openChatStream(any(), cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((inv) async {
        requests.add(inv.positionalArguments.first as AiChatRequest);
        lastToken = inv.namedArguments[#cancelToken] as CancelToken?;
        events = StreamController<AiStreamEvent>();
        return Result.success(
          AiChatStream(sessionId: header, events: events.stream),
        );
      });
    }

    setUp(() {
      repo = _Repo();
      requests.clear();
      cubit = AiAssistantCubit(
        repo,
        lesson: const AiLessonContext(
          lessonId: 'l1',
          title: 'Biến trong Dart',
          summary: 'var, final, const',
        ),
      );
    });

    tearDown(() => cubit.close());

    test('should start empty with lesson context enabled', () {
      expect(cubit.state.messages, isEmpty);
      expect(cubit.state.hasLessonContext, isTrue);
    });

    test('should stream chunks progressively then finish', () async {
      stubStream();
      final turn = cubit.send('  Biến là gì?  ');
      await pumpEventQueue();
      expect(cubit.state.isResponding, isTrue);
      expect(cubit.state.messages.first.text, 'Biến là gì?');
      expect(cubit.state.messages.last.status, AiMessageStatus.streaming);

      events.add(const AiStreamChunk('Biến '));
      await pumpEventQueue();
      expect(cubit.state.messages.last.text, 'Biến ');
      events.add(const AiStreamChunk('là ô nhớ.'));
      events.add(const AiStreamDone('s9'));
      await turn;

      expect(cubit.state.messages.last.text, 'Biến là ô nhớ.');
      expect(cubit.state.messages.last.status, AiMessageStatus.done);
      expect(cubit.state.isResponding, isFalse);
      expect(cubit.state.sessionId, 's9');
      expect(requests.single.message, 'Biến là gì?');
      expect(requests.single.sessionId, isNull);
      expect(requests.single.context, contains('Biến trong Dart'));
      expect(requests.single.context, contains('var, final, const'));
    });

    test(
      'should send session id on next turn and drop context when removed',
      () async {
        stubStream();
        final t1 = cubit.send('Câu 1');
        await pumpEventQueue();
        events.add(const AiStreamDone('s9'));
        await t1;
        cubit.removeLessonContext();
        final t2 = cubit.send('Câu 2');
        await pumpEventQueue();
        events.add(const AiStreamDone());
        await t2;
        expect(requests[1].sessionId, 's9');
        expect(requests[1].context, isNull);
      },
    );

    test('should ignore send while responding', () async {
      stubStream();
      unawaited(cubit.send('Câu 1'));
      await pumpEventQueue();
      await cubit.send('Câu 2');
      expect(requests, hasLength(1));
      expect(cubit.state.messages, hasLength(2));
    });

    test(
      'should stop: cancel token, keep partial text, drop later chunks',
      () async {
        stubStream();
        final turn = cubit.send('Câu 1');
        await pumpEventQueue();
        events.add(const AiStreamChunk('Một phần'));
        await pumpEventQueue();
        cubit.stop();
        await turn;
        expect(lastToken!.isCancelled, isTrue);
        expect(cubit.state.isResponding, isFalse);
        expect(cubit.state.messages.last.status, AiMessageStatus.stopped);
        expect(cubit.state.messages.last.text, 'Một phần');
        // Event cũ tới sau khi dừng bị bỏ qua
        if (events.hasListener) events.add(const AiStreamChunk('thêm'));
        await pumpEventQueue();
        expect(cubit.state.messages.last.text, 'Một phần');
      },
    );

    test(
      'should fall back to /ai/chat when stream fails before any text',
      () async {
        stubStream();
        when(
          () => repo.chat(any(), cancelToken: any(named: 'cancelToken')),
        ).thenAnswer(
          (_) async => const Result.success(
            AiChatReply(response: 'Trả lời đầy đủ', sessionId: 's1'),
          ),
        );
        final turn = cubit.send('Câu 1');
        await pumpEventQueue();
        events.add(const AiStreamFailed(aiInterruptedFailure));
        await turn;
        expect(cubit.state.messages.last.text, 'Trả lời đầy đủ');
        expect(cubit.state.messages.last.status, AiMessageStatus.done);
        final fallback =
            verify(
                  () => repo.chat(
                    captureAny(),
                    cancelToken: any(named: 'cancelToken'),
                  ),
                ).captured.single
                as AiChatRequest;
        // Dùng session_id từ header của stream
        expect(fallback.sessionId, 's1');
        expect(fallback.message, 'Câu 1');
      },
    );

    test(
      'should fall back when opening the stream fails with network error',
      () async {
        when(
          () => repo.openChatStream(
            any(),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(
          () => repo.chat(any(), cancelToken: any(named: 'cancelToken')),
        ).thenAnswer(
          (_) async => const Result.success(AiChatReply(response: 'OK')),
        );
        await cubit.send('Câu 1');
        expect(cubit.state.messages.last.text, 'OK');
      },
    );

    test(
      'should not fall back after text arrived; keep partial as failed',
      () async {
        stubStream();
        final turn = cubit.send('Câu 1');
        await pumpEventQueue();
        events
          ..add(const AiStreamChunk('Dở'))
          ..add(const AiStreamFailed(aiUnavailableFailure));
        await turn;
        verifyNever(
          () => repo.chat(any(), cancelToken: any(named: 'cancelToken')),
        );
        expect(cubit.state.messages.last.text, 'Dở');
        expect(cubit.state.messages.last.status, AiMessageStatus.failed);
        expect(cubit.state.health, AiHealthStatus.down);
        expect(cubit.state.canSend, isFalse);
      },
    );

    test('should expose 429 with retry-after and not fall back', () async {
      when(
        () =>
            repo.openChatStream(any(), cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) async => Result.failure(aiRateLimitedFailure(30)));
      await cubit.send('Câu 1');
      verifyNever(
        () => repo.chat(any(), cancelToken: any(named: 'cancelToken')),
      );
      final last = cubit.state.messages.last;
      expect(last.status, AiMessageStatus.failed);
      expect(aiRetryAfterSeconds(last.failure!), 30);
      expect(cubit.state.isResponding, isFalse);
    });

    test('should retry last failed answer with the same question', () async {
      var calls = 0;
      when(
        () =>
            repo.openChatStream(any(), cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((inv) async {
        calls++;
        requests.add(inv.positionalArguments.first as AiChatRequest);
        if (calls == 1) return Result.failure(aiRateLimitedFailure(null));
        events = StreamController<AiStreamEvent>();
        return Result.success(AiChatStream(events: events.stream));
      });
      await cubit.send('Câu 1');
      final retry = cubit.retryLast();
      await pumpEventQueue();
      events
        ..add(const AiStreamChunk('Được rồi'))
        ..add(const AiStreamDone());
      await retry;
      expect(cubit.state.messages, hasLength(2));
      expect(cubit.state.messages.last.text, 'Được rồi');
      expect(requests.map((r) => r.message), ['Câu 1', 'Câu 1']);
    });

    test('should mark health down and recover after recheck', () async {
      when(
        () => repo.health(),
      ).thenAnswer((_) async => const Result.success(AiHealth(healthy: false)));
      await cubit.checkHealth();
      expect(cubit.state.health, AiHealthStatus.down);
      await cubit.send('Câu 1');
      expect(cubit.state.messages, isEmpty);

      when(
        () => repo.health(),
      ).thenAnswer((_) async => const Result.success(AiHealth(healthy: true)));
      await cubit.checkHealth();
      expect(cubit.state.canSend, isTrue);
    });

    test('should reset messages and session on new conversation', () async {
      stubStream();
      final t1 = cubit.send('Câu 1');
      await pumpEventQueue();
      events.add(const AiStreamDone('s9'));
      await t1;
      cubit.newConversation();
      expect(cubit.state.messages, isEmpty);
      expect(cubit.state.sessionId, isNull);
    });

    test('should not leak message text in toString', () async {
      stubStream();
      unawaited(cubit.send('bí mật'));
      await pumpEventQueue();
      expect(cubit.state.toString(), isNot(contains('bí mật')));
    });
  });

  group('AiAssistantCubit actions', () {
    late _Repo repo;
    late _Messages messages;
    late AiAssistantCubit cubit;
    late StreamController<AiStreamEvent> events;
    final requests = <AiChatRequest>[];

    setUp(() {
      repo = _Repo();
      messages = _Messages();
      requests.clear();
      when(
        () =>
            repo.openChatStream(any(), cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((inv) async {
        requests.add(inv.positionalArguments.first as AiChatRequest);
        events = StreamController<AiStreamEvent>();
        return Result.success(AiChatStream(events: events.stream));
      });
      cubit = AiAssistantCubit(
        repo,
        messages: messages,
        lesson: const AiLessonContext(lessonId: 'l9', title: 'Vòng lặp while'),
      );
    });

    tearDown(() => cubit.close());

    Future<AiChatMessage> answerWith(List<AiChatAction> actions) async {
      final turn = cubit.send('Hỏi');
      await pumpEventQueue();
      events.add(const AiStreamChunk('Trả lời'));
      await pumpEventQueue();
      // Đang stream: chưa có thẻ
      expect(cubit.state.messages.last.visibleActions, isEmpty);
      events.add(AiStreamDone('s1', actions));
      await turn;
      return cubit.state.messages.last;
    }

    test(
      'should send lesson page + attachment, then drop when removed',
      () async {
        await answerWith(const []);
        expect(requests.single.page, AiChatPage.lesson('l9'));
        expect(requests.single.attachments, const [
          AiChatAttachment(kind: 'lesson', id: 'l9'),
        ]);
        cubit.removeLessonContext();
        await answerWith(const []);
        expect(requests.last.page, isNull);
        expect(requests.last.attachments, isEmpty);
        expect(requests.last.context, isNull);
      },
    );

    test('should attach actions from final stream event when done', () async {
      final msg = await answerWith(const [_course, _teacher]);
      expect(msg.status, AiMessageStatus.done);
      expect(msg.visibleActions, const [_course, _teacher]);
    });

    test('should keep actions from /ai/chat fallback with page', () async {
      when(
        () => repo.chat(any(), cancelToken: any(named: 'cancelToken')),
      ).thenAnswer(
        (_) async => const Result.success(
          AiChatReply(response: 'Ok', actions: [_course]),
        ),
      );
      final turn = cubit.send('Hỏi');
      await pumpEventQueue();
      events.add(const AiStreamFailed(aiInterruptedFailure));
      await turn;
      expect(cubit.state.messages.last.visibleActions, const [_course]);
      final fallback =
          verify(
                () => repo.chat(
                  captureAny(),
                  cancelToken: any(named: 'cancelToken'),
                ),
              ).captured.single
              as AiChatRequest;
      expect(fallback.page, AiChatPage.lesson('l9'));
      expect(fallback.attachments, hasLength(1));
    });

    test('should send teacher message once and mark sent', () async {
      final msg = await answerWith(const [_teacher]);
      final sendDone = Completer<ApiResult<ConversationMessage>>();
      when(() => messages.openDirect('t1')).thenAnswer(
        (_) async => const Result.success(Conversation(id: 'conv1')),
      );
      when(
        () => messages.sendMessage('conv1', 'Em chào cô ạ'),
      ).thenAnswer((_) => sendDone.future);
      final first = cubit.sendActionMessage(msg.id, _teacher, ' Em chào cô ạ ');
      // Bấm trùng khi đang gửi → dùng chung lượt, không gọi API lần 2
      final second = cubit.sendActionMessage(msg.id, _teacher, 'Em chào cô ạ');
      await pumpEventQueue();
      sendDone.complete(
        const Result.success(
          ConversationMessage(id: 'm1', conversationId: 'conv1'),
        ),
      );
      expect(await first, isNull);
      expect(await second, isNull);
      verify(() => messages.sendMessage('conv1', 'Em chào cô ạ')).called(1);
      expect(cubit.state.messages.last.sentActions, {_teacher.key});
      // Đã gửi → không gửi lại
      expect(await cubit.sendActionMessage(msg.id, _teacher, 'x'), isNull);
      verify(() => messages.openDirect('t1')).called(1);
    });

    test('should return failure and stay unsent when send fails', () async {
      final msg = await answerWith(const [_teacher]);
      when(() => messages.openDirect('t1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 403, code: conversationNotAllowedCode),
        ),
      );
      final failure = await cubit.sendActionMessage(msg.id, _teacher, 'Hi');
      expect(failure, isA<ServerFailure>());
      expect(cubit.state.messages.last.sentActions, isEmpty);
      verifyNever(() => messages.sendMessage(any(), any()));
    });
  });

  group('AiLessonContext', () {
    test('should truncate prompt to backend rune limit', () {
      final ctx = AiLessonContext(title: 'T', summary: '🎉' * 9000);
      expect(ctx.toPrompt().runes.length, aiContextMaxRunes);
    });
  });
}
