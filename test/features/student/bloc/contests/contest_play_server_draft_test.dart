import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/contests/contest_play_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';

import '../../fixtures/contest_fixture.dart';
import 'fake_contest_repository.dart';

/// Timer một lần giả: test tự gọi [fire] thay cho chờ debounce thật.
class _FakeTimer implements Timer {
  _FakeTimer(this.callback);

  final void Function() callback;
  bool cancelled = false;

  void fire() {
    if (cancelled) return;
    cancelled = true;
    callback();
  }

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 0;
}

class _NoopTimer implements Timer {
  @override
  void cancel() {}

  @override
  bool get isActive => true;

  @override
  int get tick => 0;
}

void main() {
  late FakeContestRepository repo;
  late List<_FakeTimer> debounces;

  ContestSession sessionWith([List<Map<String, Object>> saved = const []]) =>
      ContestSession.tryParse({...startJson(), 'saved_answers': saved})!;

  ContestPlayCubit build() => ContestPlayCubit(
    repo,
    elapsed: () => Duration.zero,
    timerFactory: (_, _) => _NoopTimer(),
    debounceFactory: (delay, callback) {
      expect(delay, const Duration(seconds: 2));
      final t = _FakeTimer(callback);
      debounces.add(t);
      return t;
    },
  );

  ContestQuestion question(ContestSession s, String id) =>
      s.questions.firstWhere((q) => q.id == id);

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() {
    repo = FakeContestRepository()..startResult = Result.success(sessionWith());
    debounces = [];
  });

  test(
    'should restore saved_answers from server when no local draft',
    () async {
      repo.startResult = Result.success(
        sessionWith([
          {
            'question_id': q1,
            'selected_answer_ids': [o1b],
          },
          {'question_id': q3, 'text_answer': 'const'},
        ]),
      );
      final cubit = build();

      await cubit.start(contestId);

      expect(cubit.state.answers, {
        q1: const ContestAnswerDraft(selected: [o1b]),
        q3: const ContestAnswerDraft(text: 'const'),
      });
      // Ghi lại local làm dự phòng
      await settle();
      expect(repo.drafts[attemptId], cubit.state.answers);
      await cubit.close();
    },
  );

  test('should prefer local draft per question over server copy', () async {
    repo
      ..startResult = Result.success(
        sessionWith([
          {
            'question_id': q1,
            'selected_answer_ids': [o1a],
          },
          {
            'question_id': q2,
            'selected_answer_ids': [o2a],
          },
        ]),
      )
      ..drafts[attemptId] = {
        q1: const ContestAnswerDraft(selected: [o1b]),
      };
    final cubit = build();

    await cubit.start(contestId);

    expect(cubit.state.answers, {
      q1: const ContestAnswerDraft(selected: [o1b]),
      q2: const ContestAnswerDraft(selected: [o2a]),
    });
    await cubit.close();
  });

  test('should debounce changes into one PUT /draft', () async {
    final cubit = build();
    await cubit.start(contestId);
    final s = cubit.state.session!;

    cubit
      ..toggleOption(question(s, q1), o1a)
      ..toggleOption(question(s, q1), o1b)
      ..setText(question(s, q3), 'let');
    expect(repo.serverDrafts, isEmpty);
    // Mỗi lần đổi huỷ timer cũ, chỉ timer cuối còn sống
    expect(debounces.where((t) => t.isActive), hasLength(1));

    debounces.last.fire();
    await settle();

    expect(repo.serverDrafts, [
      {
        q1: const ContestAnswerDraft(selected: [o1b]),
        q3: const ContestAnswerDraft(text: 'let'),
      },
    ]);
    // Local vẫn lưu ngay mỗi lần đổi
    expect(repo.drafts[attemptId], repo.serverDrafts.single);
    await cubit.close();
    // Không còn thay đổi chưa gửi → rời màn không PUT thêm
    await settle();
    expect(repo.serverDrafts, hasLength(1));
  });

  test('should stop server drafts silently after CONTEST_* error', () async {
    repo.serverDraftResult = const Result.failure(
      ServerFailure(statusCode: 409, code: 'CONTEST_DEADLINE_PASSED'),
    );
    final cubit = build();
    await cubit.start(contestId);
    final s = cubit.state.session!;

    cubit.toggleOption(question(s, q1), o1a);
    debounces.last.fire();
    await settle();
    expect(repo.serverDrafts, hasLength(1));
    // Không đổi trạng thái/không báo lỗi cho người dùng
    expect(cubit.state.status, ContestPlayStatus.playing);
    expect(cubit.state.failure, isNull);

    cubit.toggleOption(question(s, q1), o1b);
    expect(debounces, hasLength(1));
    await cubit.close();
    await settle();
    expect(repo.serverDrafts, hasLength(1));
  });

  test('should retry after network error on next change', () async {
    repo.serverDraftResult = const Result.failure(NetworkFailure('offline'));
    final cubit = build();
    await cubit.start(contestId);
    final s = cubit.state.session!;

    cubit.toggleOption(question(s, q1), o1a);
    debounces.last.fire();
    await settle();
    expect(cubit.state.failure, isNull);

    repo.serverDraftResult = null;
    cubit.toggleOption(question(s, q2), o2a);
    debounces.last.fire();
    await settle();

    expect(repo.serverDrafts, hasLength(2));
    expect(repo.serverDrafts.last.keys, unorderedEquals([q1, q2]));
    await cubit.close();
  });

  test('should flush pending draft immediately on close', () async {
    final cubit = build();
    await cubit.start(contestId);
    final s = cubit.state.session!;

    cubit.toggleOption(question(s, q1), o1a);
    await cubit.close();
    await settle();

    expect(debounces.single.cancelled, isTrue);
    expect(repo.serverDrafts, [
      {
        q1: const ContestAnswerDraft(selected: [o1a]),
      },
    ]);
  });

  test('should not PUT draft once submitting', () async {
    final cubit = build();
    await cubit.start(contestId);
    final s = cubit.state.session!;

    cubit.toggleOption(question(s, q1), o1a);
    unawaited(cubit.submit());
    expect(debounces.single.cancelled, isTrue);
    repo.submitCompleters.single.complete(
      const Result.success(ContestSubmitResult(score: 10)),
    );
    await settle();
    await cubit.close();
    await settle();

    expect(cubit.state.status, ContestPlayStatus.submitted);
    expect(repo.serverDrafts, isEmpty);
  });
}
