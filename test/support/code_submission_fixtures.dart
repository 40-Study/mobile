import 'package:flutter/widgets.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/submissions/code_draft_storage.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:study/features/student/presentation/code_editor/code_contest_room_screen.dart';
import 'package:study/features/student/presentation/code_editor/code_editor_screen.dart';
import 'package:study/features/student/presentation/code_editor/lesson_submission_detail_screen.dart';
import 'package:study/features/student/presentation/code_editor/submission_code_screen.dart';
import 'package:study/features/student/presentation/code_editor/submission_history_screen.dart';
import 'package:study/features/student/presentation/code_editor/submission_result_screen.dart';

/// Repo giả trả dữ liệu cố định (không gọi mạng).
class FakeCodeSubmissionRepository implements CodeSubmissionRepository {
  FakeCodeSubmissionRepository({
    this.historyItems = const [],
    this.session,
    this.submitResult,
    this.submitFailure,
    this.submitFailures,
  });

  final List<CodeJudgeResult> historyItems;
  final ContestCodeSession? session;
  final CodeJudgeResult? submitResult;
  final Failure? submitFailure;

  /// Lỗi trả lần lượt cho từng lần nộp (hết danh sách → thành công).
  final List<Failure>? submitFailures;
  final submitted = <({String language, String code, String requestId})>[];
  CodeDraft? draft;

  @override
  Future<ApiResult<CodeSampleRun>> runSamples(
    CodeTarget target, {
    required String language,
    required String code,
    List<CodeSample> samples = const [],
  }) async => const Result.success(
    CodeSampleRun([
      CodeRunOutput(verdict: CodeVerdict.accepted, output: '12', timeMs: 12),
    ]),
  );

  @override
  Future<ApiResult<CodeRunOutput>> runCustom(
    CodeTarget target, {
    required String language,
    required String code,
    required String stdin,
  }) async =>
      const Result.success(CodeRunOutput(verdict: CodeVerdict.accepted));

  @override
  Future<ApiResult<CodeJudgeResult>> submit(
    CodeTarget target, {
    required String language,
    required String code,
    required String requestId,
  }) async {
    submitted.add((language: language, code: code, requestId: requestId));
    if (submitFailure != null) return Result.failure(submitFailure!);
    final queued = submitFailures;
    if (queued != null && submitted.length <= queued.length) {
      return Result.failure(queued[submitted.length - 1]);
    }
    return Result.success(submitResult ?? sampleJudgeResult);
  }

  @override
  Future<ApiResult<CodeJudgeResult>> submission(String id) async =>
      Result.success(sampleJudgeResult);

  @override
  Future<ApiResult<List<CodeJudgeResult>>> history(String assignmentId) async =>
      Result.success(historyItems);

  /// Trang lịch sử bài học đã gọi (kiểm phân trang).
  final lessonHistoryCalls = <({String exerciseId, int page})>[];

  /// Trang trả cho [lessonHistory] theo số trang; thiếu → trang rỗng.
  Map<int, CodeHistoryPage> lessonPages = const {};

  @override
  Future<ApiResult<CodeHistoryPage>> lessonHistory(
    String exerciseId, {
    int page = 1,
    int pageSize = lessonHistoryPageSize,
    int? passPercentage,
  }) async {
    lessonHistoryCalls.add((exerciseId: exerciseId, page: page));
    return Result.success(
      lessonPages[page] ??
          CodeHistoryPage(
            items: const [],
            total: 0,
            page: page,
            pageSize: pageSize,
          ),
    );
  }

  @override
  Future<ApiResult<List<CodeSample>>> assignmentSamples(
    String assignmentId,
  ) async => const Result.success([]);

  @override
  Future<ApiResult<LessonCodeExercise>> lessonExercise(
    String lessonId,
    String exerciseId,
  ) async => const Result.success(LessonCodeExercise(problem: sampleProblem));

  @override
  Future<ApiResult<ContestCodeSession>> contestSession(
    String contestId,
  ) async => session == null
      ? const Result.failure(NetworkFailure())
      : Result.success(session!);

  @override
  Future<ApiResult<ContestCodeSession>> contestStart(String contestId) =>
      contestSession(contestId);

  @override
  Future<ApiResult<ContestCodeSession>> contestFinish(String contestId) =>
      contestSession(contestId);

  @override
  Future<CodeDraft?> loadDraft(CodeTarget target) async => draft;

  @override
  Future<DateTime?> saveDraft(
    CodeTarget target,
    String language,
    String code,
  ) async => DateTime(2026, 12, 5, 20, 14);

  @override
  Future<void> clearDraft(CodeTarget target) async {}
}

const sampleProblem = CodeProblem(
  title: 'Tổng các số chẵn',
  description: 'Cho dãy n số nguyên. In ra tổng các số chẵn.',
  languages: ['python', 'cpp'],
  starterCode: 'n = int(input())\n',
  timeLimitSec: 1,
  memoryMb: 256,
  samples: [CodeSample(input: '5\n1 2 3 4 6', expected: '12')],
);

final sampleJudgeResult = CodeJudgeResult(
  id: 'sub-1',
  verdict: CodeVerdict.wrongAnswer,
  language: 'python',
  code: 'print(1)',
  score: 72,
  passed: 2,
  total: 3,
  isLate: true,
  latePenaltyPercent: 10,
  createdAt: DateTime(2026, 12, 6, 20, 16),
  tests: const [
    CodeTestResult(number: 1, hidden: false, verdict: CodeVerdict.accepted),
    CodeTestResult(
      number: 2,
      hidden: false,
      verdict: CodeVerdict.wrongAnswer,
      input: '4\n-2 -4 1 3',
      expected: '-6',
      output: '6',
    ),
    CodeTestResult(number: 3, hidden: true, verdict: CodeVerdict.accepted),
  ],
);

ContestCodeSession sampleContestSession({bool started = true}) =>
    ContestCodeSession(
      problems: const [
        ContestCodeProblem(
          id: 'p1',
          title: 'Tổng các số chẵn',
          description: 'Đề',
          difficulty: 'easy',
          points: 100,
          timeLimitSec: 1,
          memoryMb: 256,
        ),
        ContestCodeProblem(
          id: 'p2',
          title: 'Dãy con tăng dài nhất',
          description: 'Đề',
          difficulty: 'medium',
          points: 100,
          timeLimitSec: 2,
          memoryMb: 256,
        ),
      ],
      submissions: [('p1', sampleJudgeResult)],
      serverTime: DateTime.now(),
      startedAt: started ? DateTime.now() : null,
      deadlineAt: started ? DateTime.now().add(const Duration(hours: 1)) : null,
      score: 72,
      totalPoints: 200,
      canSubmit: started,
    );

final sampleCodingContest = ContestSummary(
  id: 'contest-1',
  slug: 'olympic',
  title: 'Olympic Tin 10 · Vòng 1',
  type: ContestType.coding,
  phase: ContestPhase.active,
  startTime: DateTime(2026, 12, 1),
  endTime: DateTime(2026, 12, 31),
  durationMinutes: 90,
);

const lessonHistoryFixtureKey = ValueKey('lesson-code-history-fixture');

/// Màn code cho all_screens_test.
List<Widget> createCodeSubmissionScreenFixtures() {
  final repo =
      FakeCodeSubmissionRepository(
          historyItems: [sampleJudgeResult],
          session: sampleContestSession(),
        )
        ..lessonPages = {
          1: CodeHistoryPage(
            items: [sampleJudgeResult],
            total: 1,
            page: 1,
            pageSize: lessonHistoryPageSize,
          ),
        };
  return [
    CodeEditorScreen(
      target: const AssignmentCodeTarget('a1'),
      title: 'Bài 3 · Tổng các số chẵn',
      problem: sampleProblem,
      repository: repo,
      dueAt: DateTime(2026, 12, 5, 23, 59),
    ),
    SubmissionResultScreen(
      result: sampleJudgeResult,
      repository: repo,
      assignmentId: 'a1',
    ),
    SubmissionHistoryScreen(assignmentId: 'a1', repository: repo),
    SubmissionHistoryScreen(
      key: lessonHistoryFixtureKey,
      target: const LessonCodeTarget(lessonId: 'l1', exerciseId: 'e1'),
      exerciseTitle: sampleProblem.title,
      passPercentage: 80,
      repository: repo,
    ),
    LessonSubmissionDetailScreen(result: sampleJudgeResult),
    SubmissionCodeScreen(result: sampleJudgeResult, repository: repo),
    CodeContestRoomScreen(contest: sampleCodingContest, repository: repo),
  ];
}
