import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/submissions/code_draft_storage.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/presentation/code_editor/cubit/code_contest_room_cubit.dart';
import 'package:study/features/student/presentation/code_editor/cubit/code_editor_cubit.dart';
import 'package:study/features/student/presentation/code_editor/cubit/submission_result_cubit.dart';

import '../../../../support/code_submission_fixtures.dart';

void main() {
  group('CodeEditorCubit', () {
    test('should restore draft code and language on load', () async {
      final repo = FakeCodeSubmissionRepository()
        ..draft = CodeDraft(
          language: 'cpp',
          code: 'int main(){}',
          savedAt: DateTime(2026),
        );
      final cubit = CodeEditorCubit(
        repo,
        target: const AssignmentCodeTarget('a1'),
        problem: sampleProblem,
      );
      await cubit.load();
      expect(cubit.state.status, CodeEditorStatus.ready);
      expect(cubit.state.language, 'cpp');
      expect(cubit.state.code, 'int main(){}');
      await cubit.close();
    });

    test('should fall back to starter code when there is no draft', () async {
      final cubit = CodeEditorCubit(
        FakeCodeSubmissionRepository(),
        target: const AssignmentCodeTarget('a1'),
        problem: sampleProblem,
      );
      await cubit.load();
      expect(cubit.state.code, sampleProblem.starterCode);
      expect(cubit.state.language, 'python');
      await cubit.close();
    });

    test(
      'should reuse request id when retrying after a network failure',
      () async {
        final repo = FakeCodeSubmissionRepository(
          submitFailure: const NetworkFailure(),
        );
        var n = 0;
        final cubit = CodeEditorCubit(
          repo,
          target: const ContestCodeTarget(contestId: 'c', problemId: 'p'),
          problem: sampleProblem,
          newRequestId: () => 'id-${++n}',
        );
        await cubit.load();
        await cubit.submit('print(1)');
        await cubit.submit('print(1)');
        await cubit.submit('print(2)');
        expect(repo.submitted.map((s) => s.requestId), [
          'id-1',
          'id-1',
          'id-2',
        ]);
        expect(cubit.state.submitFailure, isA<NetworkFailure>());
        await cubit.close();
      },
    );

    test('should keep request id after JUDGE_BUSY and timeout', () async {
      final repo = FakeCodeSubmissionRepository(
        submitFailures: const [
          ServerFailure(code: 'JUDGE_BUSY', statusCode: 409),
          NetworkFailure.timeout(),
        ],
      );
      var n = 0;
      final cubit = CodeEditorCubit(
        repo,
        target: const LessonCodeTarget(lessonId: 'l', exerciseId: 'e'),
        problem: sampleProblem,
        newRequestId: () => 'id-${++n}',
      );
      await cubit.load();
      await cubit.submit('print(1)');
      await cubit.submit('print(1)');
      await cubit.submit('print(1)');
      // Thành công rồi → lần nộp sau dùng id mới
      await cubit.submit('print(1)');
      expect(repo.submitted.map((s) => s.requestId), [
        'id-1',
        'id-1',
        'id-1',
        'id-2',
      ]);
      expect(cubit.state.submitSeq, 2);
      await cubit.close();
    });

    blocTest<CodeEditorCubit, CodeEditorState>(
      'should ignore blank submissions',
      build: () => CodeEditorCubit(
        FakeCodeSubmissionRepository(),
        target: const AssignmentCodeTarget('a1'),
        problem: sampleProblem,
      ),
      act: (c) async {
        await c.load();
        await c.submit('   ');
      },
      verify: (c) => expect(c.state.submitSeq, 0),
    );

    test('should bump submitSeq with result on success', () async {
      final cubit = CodeEditorCubit(
        FakeCodeSubmissionRepository(),
        target: const AssignmentCodeTarget('a1'),
        problem: sampleProblem,
      );
      await cubit.load();
      await cubit.submit('print(1)');
      expect(cubit.state.submitSeq, 1);
      expect(cubit.state.submittedCode, 'print(1)');
      expect(cubit.state.submitted, sampleJudgeResult);
      await cubit.close();
    });
  });

  group('SubmissionResultCubit', () {
    test('should poll until a final verdict arrives', () async {
      final delays = <Duration>[];
      final cubit = SubmissionResultCubit(
        FakeCodeSubmissionRepository(),
        const CodeJudgeResult(
          id: 'sub-1',
          verdict: CodeVerdict.pending,
          language: 'python',
        ),
        delay: (d) async => delays.add(d),
      );
      await cubit.start();
      expect(cubit.state.result.verdict, CodeVerdict.wrongAnswer);
      expect(cubit.state.polling, isFalse);
      expect(delays.length, 1);
      await cubit.close();
    });

    test('should not poll a final result', () async {
      var called = false;
      final cubit = SubmissionResultCubit(
        FakeCodeSubmissionRepository(),
        sampleJudgeResult,
        delay: (_) async => called = true,
      );
      await cubit.start();
      expect(called, isFalse);
      await cubit.close();
    });
  });

  group('CodeContestRoomCubit', () {
    test('should compute clock offset from server time', () async {
      final session = sampleContestSession();
      final now = session.serverTime.subtract(const Duration(minutes: 2));
      final cubit = CodeContestRoomCubit(
        FakeCodeSubmissionRepository(session: session),
        'c1',
        clock: () => now,
      );
      await cubit.load();
      expect(cubit.state.status, CodeContestRoomStatus.success);
      expect(cubit.state.clockOffset, const Duration(minutes: 2));
      await cubit.close();
    });

    test('should keep session and surface failure when finish fails', () async {
      final cubit = CodeContestRoomCubit(FakeCodeSubmissionRepository(), 'c1');
      await cubit.load();
      expect(cubit.state.status, CodeContestRoomStatus.failure);
      await cubit.finish();
      expect(cubit.state.actionFailure, isA<NetworkFailure>());
      expect(cubit.state.finishing, isFalse);
      await cubit.close();
    });
  });
}
