import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/contests/contest_play_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';

import '../../fixtures/contest_fixture.dart';
import 'fake_contest_repository.dart';

/// Timer giả: test tự gọi [fire] sau khi chỉnh đồng hồ.
class _FakeTimer implements Timer {
  _FakeTimer(this.onTick);

  final void Function(Timer) onTick;
  bool cancelled = false;

  void fire() {
    if (!cancelled) onTick(this);
  }

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 0;
}

void main() {
  group('ContestPlayCubit', () {
    late FakeContestRepository repo;
    // Elapsed đơn điệu giả; giờ máy không còn được đọc
    late Duration now;
    late List<_FakeTimer> timers;

    ContestPlayCubit build() => ContestPlayCubit(
      repo,
      elapsed: () => now,
      timerFactory: (_, onTick) {
        final t = _FakeTimer(onTick);
        timers.add(t);
        return t;
      },
    );

    final session = ContestSession.tryParse(startJson())!;
    ContestQuestion question(String id) =>
        session.questions.firstWhere((q) => q.id == id);

    setUp(() {
      repo = FakeContestRepository()..startResult = Result.success(session);
      timers = [];
      now = const Duration(hours: 5);
    });

    test(
      'should count down using server time offset, not device clock',
      () async {
        final cubit = build();
        await cubit.start(contestId);

        // server_time 02:00, deadline 02:30 → còn 30 phút dù máy đang 01:50
        expect(cubit.state.status, ContestPlayStatus.playing);
        expect(cubit.state.remaining, const Duration(minutes: 30));

        now += const Duration(minutes: 10, seconds: 5);
        timers.single.fire();
        expect(cubit.state.remaining, const Duration(minutes: 19, seconds: 55));
        await cubit.close();
        expect(timers.single.cancelled, isTrue);
      },
    );

    test('should auto submit exactly once when time is up', () async {
      final cubit = build();
      await cubit.start(contestId);
      cubit.toggleOption(question(q1), o1a);

      now += const Duration(minutes: 31);
      timers.single.fire();
      timers.single.fire();

      expect(repo.submitCompleters, hasLength(1));
      expect(cubit.state.status, ContestPlayStatus.submitting);
      expect(cubit.state.autoSubmitted, isTrue);
      expect(cubit.state.isTimeUp, isTrue);
      // Hết giờ không cho sửa đáp án
      cubit.toggleOption(question(q1), o1b);
      expect(cubit.state.answers[q1]!.selected, [o1a]);

      repo.submitCompleters.single.complete(
        const Result.success(ContestSubmitResult(score: 10, totalPoints: 30)),
      );
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.status, ContestPlayStatus.submitted);
      expect(cubit.state.submitResult!.score, 10);
      expect(timers.single.cancelled, isTrue);
      await cubit.close();
    });

    test('should block duplicate submit while submitting', () async {
      final cubit = build();
      await cubit.start(contestId);

      unawaited(cubit.submit());
      unawaited(cubit.submit());

      expect(repo.submitCompleters, hasLength(1));
      repo.submitCompleters.single.complete(
        const Result.success(ContestSubmitResult(score: 0)),
      );
      await Future<void>.delayed(Duration.zero);
      await cubit.submit();
      expect(repo.submitCompleters, hasLength(1));
      await cubit.close();
    });

    test('should keep answers and allow retry after network failure', () async {
      final cubit = build();
      await cubit.start(contestId);
      cubit
        ..toggleOption(question(q2), o2a)
        ..toggleOption(question(q2), o2b)
        ..toggleOption(question(q2), o2a)
        ..setText(question(q3), 'const');

      final first = cubit.submit();
      repo.submitCompleters.last.complete(
        const Result.failure(NetworkFailure()),
      );
      await first;

      expect(cubit.state.status, ContestPlayStatus.playing);
      expect(cubit.state.failure, isA<NetworkFailure>());
      // Không có điểm khi server chưa chấm
      expect(cubit.state.submitResult, isNull);
      expect(cubit.state.answers[q2]!.selected, [o2b]);
      expect(repo.drafts[attemptId]![q3]!.text, 'const');

      final second = cubit.submit();
      expect(repo.submittedAnswers.last[q2]!.selected, [o2b]);
      repo.submitCompleters.last.complete(
        const Result.success(ContestSubmitResult(score: 20)),
      );
      await second;
      expect(cubit.state.status, ContestPlayStatus.submitted);
      expect(repo.drafts.containsKey(attemptId), isFalse);
      await cubit.close();
    });

    test('should not auto submit again after failed auto submit', () async {
      final cubit = build();
      await cubit.start(contestId);
      now += const Duration(hours: 1);
      timers.single.fire();
      repo.submitCompleters.single.complete(
        const Result.failure(NetworkFailure()),
      );
      await Future<void>.delayed(Duration.zero);

      timers.single.fire();
      expect(repo.submitCompleters, hasLength(1));
      expect(cubit.state.status, ContestPlayStatus.playing);
      await cubit.close();
    });

    test('should ignore device clock jumps of +/-1h', () async {
      final cubit = build();
      await cubit.start(contestId);

      // Cubit không đọc giờ máy: chỉnh giờ ±1h không đổi elapsed (chỉ +5s)
      now += const Duration(seconds: 5);
      timers.single.fire();
      expect(cubit.state.remaining, const Duration(minutes: 29, seconds: 55));
      expect(repo.submitCompleters, isEmpty);
      expect(cubit.state.status, ContestPlayStatus.playing);
      await cubit.close();
    });

    test('should resync deadline from server on resume', () async {
      final cubit = build();
      await cubit.start(contestId);
      cubit.toggleOption(question(q1), o1a);

      // Máy ngủ: stopwatch dừng; server báo đã qua 20 phút
      repo.startResult = Result.success(
        ContestSession.tryParse(startJson(serverTime: '2026-11-30T02:20:00Z'))!,
      );
      await cubit.resync();

      expect(cubit.state.remaining, const Duration(minutes: 10));
      expect(cubit.state.answers[q1]!.selected, [o1a]);
      expect(repo.startCalls, 2);
      await cubit.close();
    });

    test('should map already submitted on resync', () async {
      final cubit = build();
      await cubit.start(contestId);
      repo.startResult = const Result.failure(
        ServerFailure(statusCode: 409, code: 'CONTEST_ALREADY_SUBMITTED'),
      );
      await cubit.resync();
      expect(cubit.state.status, ContestPlayStatus.alreadySubmitted);
      expect(timers.single.cancelled, isTrue);
      await cubit.close();
    });

    test('should map already submitted on submit', () async {
      final cubit = build();
      await cubit.start(contestId);
      final f = cubit.submit();
      repo.submitCompleters.single.complete(
        const Result.failure(
          ServerFailure(statusCode: 409, code: 'CONTEST_ALREADY_SUBMITTED'),
        ),
      );
      await f;
      expect(cubit.state.status, ContestPlayStatus.alreadySubmitted);
      expect(cubit.state.submitResult, isNull);
      await cubit.close();
    });

    test('should map start errors by code', () async {
      repo.startResult = const Result.failure(
        ServerFailure(statusCode: 409, code: 'CONTEST_DEADLINE_PASSED'),
      );
      final cubit = build();
      await cubit.start(contestId);
      expect(cubit.state.status, ContestPlayStatus.expired);
      expect(timers, isEmpty);
      await cubit.close();
    });

    test('should restore in-memory draft when resuming attempt', () async {
      repo.drafts[attemptId] = {
        q1: const ContestAnswerDraft(selected: [o1b]),
      };
      final cubit = build();
      await cubit.start(contestId);
      expect(cubit.state.answers[q1]!.selected, [o1b]);
      expect(cubit.state.answeredCount, 1);
      await cubit.close();
    });

    test('should ignore start while already playing', () async {
      final cubit = build();
      await cubit.start(contestId);
      await cubit.start(contestId);
      expect(repo.startCalls, 1);
      await cubit.close();
    });
  });
}
