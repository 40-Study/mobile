import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/live_ai/bloc/live_ai_ask_cubit.dart';
import 'package:study/features/live_ai/data/live_ai_models.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';

import 'live_ai_fakes.dart';

void main() {
  late FakeLiveAiRepository repo;
  late LiveAiAskCubit cubit;

  setUp(() {
    repo = FakeLiveAiRepository();
    cubit = LiveAiAskCubit(repo, sessionId: 'live-1');
  });

  tearDown(() => cubit.close());

  test('should stream answer and keep chat_session_id for next turn', () async {
    final sent = cubit.send('  break thoát vòng nào?  ');
    await sent;
    expect(repo.asks.single['question'], 'break thoát vòng nào?');
    expect(repo.asks.single['session_id'], 'live-1');
    final chatId = repo.asks.single['chat_session_id'];
    expect(chatId, isNotEmpty);
    expect(cubit.state.isResponding, isTrue);

    repo.askController!.add(const AiStreamChunk('Vòng trong '));
    repo.askController!.add(const AiStreamChunk('[21:35]'));
    repo.askController!.add(AiStreamDone(chatId));
    await pumpEventQueue();

    final answer = cubit.state.messages.last;
    expect(answer.text, 'Vòng trong [21:35]');
    expect(answer.status, AiMessageStatus.done);
    expect(cubit.state.isResponding, isFalse);

    await cubit.send('Cho ví dụ');
    expect(repo.asks.last['chat_session_id'], chatId);
  });

  test('should reject questions over 2000 runes', () async {
    await cubit.send('a' * (liveAiQuestionMaxRunes + 1));
    expect(repo.asks, isEmpty);
    expect(cubit.state.messages, isEmpty);
  });

  test('should fail turn on 429 then retry the same question', () async {
    repo.askFailure = aiRateLimitedFailure(20);
    await cubit.send('Tóm tắt');
    final failed = cubit.state.messages.last;
    expect(failed.status, AiMessageStatus.failed);
    expect(aiErrorKindOf(failed.failure!), AiErrorKind.rateLimited);
    expect(cubit.state.isResponding, isFalse);

    repo.askFailure = null;
    await cubit.retryLast();
    expect(repo.asks.map((a) => a['question']), ['Tóm tắt', 'Tóm tắt']);
    expect(cubit.state.messages, hasLength(2));
    expect(cubit.state.isResponding, isTrue);
  });

  test('should stop streaming and start a new conversation', () async {
    await cubit.send('Tóm tắt');
    repo.askController!.add(const AiStreamChunk('Một phần'));
    await pumpEventQueue();
    cubit.stop();
    expect(cubit.state.messages.last.status, AiMessageStatus.stopped);
    expect(cubit.state.isResponding, isFalse);

    cubit.newConversation();
    expect(cubit.state.messages, isEmpty);
    expect(cubit.state.chatSessionId, isNull);
  });

  test('should keep last summary when a later status has no pool', () async {
    repo.statusResult = const Result.success(
      LiveAiStatus(
        context: LiveAiContextInfo(segmentCount: 2, lastEnd: 30),
        summary: ['Ý một'],
      ),
    );
    await cubit.refreshStatus();
    repo.statusResult = const Result.success(
      LiveAiStatus(context: LiveAiContextInfo(segmentCount: 5, lastEnd: 90)),
    );
    await cubit.refreshStatus();
    expect(cubit.state.status!.summary, ['Ý một']);
    expect(cubit.state.status!.context.segmentCount, 5);
  });

  test('should poll status only while started', () async {
    final polling = LiveAiAskCubit(
      repo,
      sessionId: 'live-1',
      pollInterval: const Duration(milliseconds: 20),
    )..startPolling();
    await Future<void>.delayed(const Duration(milliseconds: 70));
    polling.stopPolling();
    final calls = repo.statusCalls;
    expect(calls, greaterThanOrEqualTo(3));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(repo.statusCalls, calls);
    await polling.close();
  });
}
