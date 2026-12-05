import 'package:equatable/equatable.dart';
import 'package:study/features/student/data/submissions/code_languages.dart';

/// Kết quả chấm chuẩn hoá cho bài tập lớp (lowercase, `SubmissionVerdict`)
/// và cuộc thi / bài học (UPPERCASE, `codeVerdict`).
enum CodeVerdict {
  accepted,
  wrongAnswer,
  timeLimit,
  memoryLimit,
  runtimeError,
  compilationError,
  pending,
  judgeUnavailable,
  noTestCases,
  unknown;

  static CodeVerdict parse(Object? raw) =>
      switch (raw?.toString().trim().toLowerCase()) {
        'accepted' => accepted,
        'wrong_answer' => wrongAnswer,
        'time_limit' || 'time_limit_exceeded' => timeLimit,
        'memory_limit' || 'memory_limit_exceeded' => memoryLimit,
        'runtime_error' => runtimeError,
        'compilation_error' => compilationError,
        'pending' || 'judging' => pending,
        'system_error' => judgeUnavailable,
        'no_test_cases' => noTestCases,
        _ => unknown,
      };

  bool get isFinal => this != pending;
}

int _int(Object? v) => switch (v) {
  num() => v.toInt(),
  String() => int.tryParse(v.trim()) ?? 0,
  _ => 0,
};

String? _text(Object? v) {
  if (v is! String) return null;
  return v.isEmpty ? null : v;
}

DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

/// Một test trong kết quả chấm. Test ẩn chỉ có số, trạng thái, thời gian.
class CodeTestResult extends Equatable {
  const CodeTestResult({
    required this.number,
    required this.hidden,
    required this.verdict,
    this.input,
    this.output,
    this.expected,
    this.error,
    this.timeMs = 0,
  });

  final int number;
  final bool hidden;
  final CodeVerdict verdict;
  final String? input;
  final String? output;
  final String? expected;
  final String? error;
  final int timeMs;

  static CodeTestResult? tryParse(Object? raw) {
    if (raw is! Map) return null;
    return CodeTestResult(
      number: _int(raw['number']),
      hidden: raw['hidden'] == true,
      verdict: CodeVerdict.parse(raw['status']),
      input: _text(raw['input']),
      output: _text(raw['output']),
      expected: _text(raw['expected']),
      error: _text(raw['error']),
      timeMs: _int(raw['execution_time_ms']),
    );
  }

  @override
  List<Object?> get props => [
    number,
    hidden,
    verdict,
    input,
    output,
    expected,
    error,
    timeMs,
  ];
}

/// Kết quả một lần nộp (bài tập lớp, bài học hoặc cuộc thi).
class CodeJudgeResult extends Equatable {
  const CodeJudgeResult({
    required this.verdict,
    required this.language,
    this.id,
    this.code,
    this.score = 0,
    this.maxScore = 100,
    this.passed = 0,
    this.total = 0,
    this.timeMs = 0,
    this.tests = const [],
    this.compileOutput,
    this.isLate = false,
    this.latePenaltyPercent = 0,
    this.createdAt,
    this.isPassed,
    this.memoryKb = 0,
    this.errorMessage,
  });

  final String? id;
  final CodeVerdict verdict;
  final String language;
  final String? code;
  final int score;
  final int maxScore;
  final int passed;
  final int total;

  /// Lâu nhất (cuộc thi/bài học) hoặc trung bình (bài tập lớp), ms.
  final int timeMs;
  final List<CodeTestResult> tests;
  final String? compileOutput;
  final bool isLate;
  final int latePenaltyPercent;
  final DateTime? createdAt;

  /// Chỉ bài học: đạt `pass_percentage` hay chưa.
  final bool? isPassed;

  /// Bộ nhớ dùng (KB); 0 = server không trả.
  final int memoryKb;

  /// Lỗi chạy/biên dịch của lượt nộp bài học (`error_message`).
  final String? errorMessage;

  /// Thời gian lâu nhất trong các test đã chạy.
  int get slowestMs =>
      tests.fold(timeMs, (max, t) => t.timeMs > max ? t.timeMs : max);

  /// `SubmissionResponseDTO` / `model.Submission` (bài tập lớp).
  static CodeJudgeResult? fromAssignment(Object? raw) {
    if (raw is! Map) return null;
    final tests = raw['tests'];
    return CodeJudgeResult(
      id: _text(raw['id']),
      verdict: CodeVerdict.parse(raw['verdict']),
      language: raw['language']?.toString() ?? '',
      code: raw['code'] is String ? raw['code'] as String : null,
      score: _int(raw['score']),
      passed: _int(raw['test_cases_passed']),
      total: _int(raw['total_test_cases']),
      timeMs: _int(raw['execution_time']),
      tests: _tests(tests),
      compileOutput: _text(raw['compile_output']),
      isLate: raw['is_late'] == true,
      latePenaltyPercent: _int(raw['late_penalty_percent']),
      createdAt: _date(raw['created_at']),
    );
  }

  /// `ExerciseSubmissionResponseDTO` (lịch sử nộp bài học). Server không trả
  /// điểm → điểm = 100·đúng/tổng, đạt khi ≥ [passPercentage] (như
  /// `lessonSubmissionResult` ở backend); không biết ngưỡng → [isPassed] null.
  static CodeJudgeResult? fromLessonSubmission(
    Object? raw, {
    int? passPercentage,
  }) {
    if (raw is! Map) return null;
    final passed = _int(raw['test_cases_passed']);
    final total = _int(raw['total_test_cases']);
    final score = total > 0 ? 100 * passed ~/ total : 0;
    return CodeJudgeResult(
      id: _text(raw['id']),
      verdict: CodeVerdict.parse(raw['verdict']),
      language: raw['language']?.toString() ?? '',
      code: raw['code'] is String ? raw['code'] as String : null,
      score: score,
      passed: passed,
      total: total,
      timeMs: _int(raw['execution_time_ms']),
      memoryKb: _int(raw['memory_used_kb']),
      errorMessage: _text(raw['error_message']),
      createdAt: _date(raw['created_at']),
      isPassed: passPercentage == null
          ? null
          : total > 0 && score >= passPercentage,
    );
  }

  /// `dto.ContestCodeResult` (cuộc thi + bài tập trong bài học).
  static CodeJudgeResult? fromContest(Object? raw, {String? code}) {
    if (raw is! Map) return null;
    final tests = _tests(raw['tests']);
    final verdict = CodeVerdict.parse(raw['status']);
    // Lỗi biên dịch nằm ở tests[].error của test công khai
    String? compile;
    if (verdict == CodeVerdict.compilationError) {
      for (final t in tests) {
        if (t.error != null) {
          compile = t.error;
          break;
        }
      }
    }
    return CodeJudgeResult(
      id: _text(raw['id']),
      verdict: verdict,
      language: raw['language']?.toString() ?? '',
      code: code,
      score: _int(raw['score']),
      maxScore: _int(raw['max_score']),
      passed: _int(raw['passed']),
      total: _int(raw['total']),
      timeMs: _int(raw['execution_time_ms']),
      tests: tests,
      compileOutput: compile,
      createdAt: _date(raw['created_at']),
      isPassed: raw['is_passed'] is bool ? raw['is_passed'] as bool : null,
    );
  }

  static List<CodeTestResult> _tests(Object? raw) => raw is List
      ? raw.map(CodeTestResult.tryParse).whereType<CodeTestResult>().toList()
      : const [];

  @override
  List<Object?> get props => [
    id,
    verdict,
    language,
    code,
    score,
    maxScore,
    passed,
    total,
    timeMs,
    tests,
    compileOutput,
    isLate,
    latePenaltyPercent,
    createdAt,
    isPassed,
    memoryKb,
    errorMessage,
  ];
}

/// Một trang lịch sử nộp (`ExerciseSubmissionListDTO`), mới nhất trước.
class CodeHistoryPage extends Equatable {
  const CodeHistoryPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<CodeJudgeResult> items;
  final int total;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => [items, total, page, pageSize];
}

/// Test mẫu công khai của đề.
class CodeSample extends Equatable {
  const CodeSample({required this.input, required this.expected});

  final String input;
  final String expected;

  @override
  List<Object?> get props => [input, expected];
}

/// Một lần chạy thử (mẫu hoặc input riêng).
class CodeRunOutput extends Equatable {
  const CodeRunOutput({
    required this.verdict,
    this.output = '',
    this.error,
    this.timeMs = 0,
    this.memoryKb = 0,
    this.input,
    this.expected,
  });

  final CodeVerdict verdict;
  final String output;
  final String? error;
  final int timeMs;
  final int memoryKb;

  /// Có khi biết test mẫu (để hiện Input / Mong đợi).
  final String? input;
  final String? expected;

  /// `dto.RunCodeResponseDTO` (bài tập lớp).
  static CodeRunOutput? fromAssignmentRun(Object? raw, {CodeSample? sample}) {
    if (raw is! Map) return null;
    return CodeRunOutput(
      verdict: CodeVerdict.parse(raw['verdict']),
      output: raw['output']?.toString() ?? '',
      error: _text(raw['error']),
      timeMs: _int(raw['exec_time']),
      memoryKb: _int(raw['mem_used']),
      input: sample?.input,
      expected: sample?.expected,
    );
  }

  /// `dto.ContestCodeResult` của lần chạy 1 test với stdin. Server không so
  /// đáp án khi chạy → so output với [sample] (bỏ khoảng trắng cuối dòng).
  static CodeRunOutput? fromContestRun(Object? raw, {CodeSample? sample}) {
    if (raw is! Map) return null;
    final tests = raw['tests'];
    final first = tests is List && tests.isNotEmpty
        ? CodeTestResult.tryParse(tests.first)
        : null;
    var verdict = first?.verdict ?? CodeVerdict.parse(raw['status']);
    final output = first?.output ?? '';
    if (sample != null &&
        verdict == CodeVerdict.accepted &&
        normalizeOutput(output) != normalizeOutput(sample.expected)) {
      verdict = CodeVerdict.wrongAnswer;
    }
    return CodeRunOutput(
      verdict: verdict,
      output: output,
      error: first?.error,
      timeMs: first?.timeMs ?? _int(raw['execution_time_ms']),
      memoryKb: _int(raw['memory_used_kb']),
      input: sample?.input,
      expected: sample?.expected,
    );
  }

  @override
  List<Object?> get props => [
    verdict,
    output,
    error,
    timeMs,
    memoryKb,
    input,
    expected,
  ];
}

/// So output như máy chấm: bỏ khoảng trắng cuối mỗi dòng và cuối bài.
String normalizeOutput(String value) => value
    .replaceAll('\r\n', '\n')
    .split('\n')
    .map((l) => l.trimRight())
    .join('\n')
    .trimRight();

/// Đề dùng chung cho editor.
class CodeProblem extends Equatable {
  const CodeProblem({
    required this.title,
    required this.description,
    required this.languages,
    this.starterCode = '',
    this.timeLimitSec = 0,
    this.memoryMb = 0,
    this.samples = const [],
    this.points,
    this.difficulty,
    this.passPercentage,
  });

  final String title;
  final String description;

  /// Đã lọc chỉ ngôn ngữ máy chấm chạy được.
  final List<String> languages;
  final String starterCode;
  final int timeLimitSec;
  final int memoryMb;
  final List<CodeSample> samples;
  final int? points;

  /// `easy|medium|hard` (lowercase).
  final String? difficulty;

  /// Bài học: % test cần đúng để đạt (1–100).
  final int? passPercentage;

  CodeProblem copyWith({List<CodeSample>? samples}) => CodeProblem(
    title: title,
    description: description,
    languages: languages,
    starterCode: starterCode,
    timeLimitSec: timeLimitSec,
    memoryMb: memoryMb,
    samples: samples ?? this.samples,
    points: points,
    difficulty: difficulty,
    passPercentage: passPercentage,
  );

  @override
  List<Object?> get props => [
    title,
    description,
    languages,
    starterCode,
    timeLimitSec,
    memoryMb,
    samples,
    points,
    difficulty,
    passPercentage,
  ];
}

/// Nơi nộp bài; quyết định endpoint chạy / nộp.
sealed class CodeTarget extends Equatable {
  const CodeTarget();

  /// Khoá nháp cục bộ.
  String get draftKey;
}

final class AssignmentCodeTarget extends CodeTarget {
  const AssignmentCodeTarget(this.assignmentId);
  final String assignmentId;

  @override
  String get draftKey => 'a_$assignmentId';

  @override
  List<Object?> get props => [assignmentId];
}

final class LessonCodeTarget extends CodeTarget {
  const LessonCodeTarget({
    required this.lessonId,
    required this.exerciseId,
    this.contentId,
  });
  final String lessonId;
  final String exerciseId;

  /// Id `lesson_contents` chứa bài tập; gợi ý code (`lesson_content_id`)
  /// cần id này. Không vào khoá nháp / so sánh.
  final String? contentId;

  @override
  String get draftKey => 'l_${lessonId}_$exerciseId';

  @override
  List<Object?> get props => [lessonId, exerciseId];
}

final class ContestCodeTarget extends CodeTarget {
  const ContestCodeTarget({required this.contestId, required this.problemId});
  final String contestId;
  final String problemId;

  @override
  String get draftKey => 'c_${contestId}_$problemId';

  @override
  List<Object?> get props => [contestId, problemId];
}

/// Bài tập code trong bài học (`GET /lessons/:lessonId/exercises/:id`).
class LessonCodeExercise extends Equatable {
  const LessonCodeExercise({required this.problem, this.lastResult});

  final CodeProblem problem;
  final CodeJudgeResult? lastResult;

  static LessonCodeExercise? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final ex = raw['exercise'];
    if (ex is! Map) return null;
    final langs = ex['language'];
    final tests = ex['test_cases'];
    return LessonCodeExercise(
      problem: CodeProblem(
        title: ex['title']?.toString() ?? '',
        description: ex['description']?.toString() ?? '',
        languages: langs is List
            ? judgeableLanguages(langs.map((e) => e.toString()))
            : const [],
        starterCode: ex['starter_code']?.toString() ?? '',
        timeLimitSec: _int(ex['time_limit']),
        memoryMb: _int(ex['memory_limit']),
        difficulty: _text(ex['difficulty'])?.toLowerCase(),
        passPercentage: switch (_int(ex['pass_percentage'])) {
          final p when p >= 1 && p <= 100 => p,
          _ => null,
        },
        samples: [
          if (tests is List)
            for (final t in tests)
              if (t is Map && t['is_hidden'] != true)
                CodeSample(
                  input: t['input']?.toString() ?? '',
                  expected: t['expected_output']?.toString() ?? '',
                ),
        ],
      ),
      lastResult: CodeJudgeResult.fromContest(raw['last_submission']),
    );
  }

  @override
  List<Object?> get props => [problem, lastResult];
}

/// Đề của cuộc thi code (`dto.ContestCodeProblemDTO`).
class ContestCodeProblem extends Equatable {
  const ContestCodeProblem({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.points,
    required this.timeLimitSec,
    required this.memoryMb,
    this.samples = const [],
  });

  final String id;
  final String title;
  final String description;

  /// `easy|medium|hard`.
  final String difficulty;
  final int points;
  final int timeLimitSec;
  final int memoryMb;
  final List<CodeSample> samples;

  static ContestCodeProblem? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString() ?? '';
    if (id.isEmpty) return null;
    final samples = raw['samples'];
    return ContestCodeProblem(
      id: id,
      title: raw['title']?.toString() ?? '',
      description: raw['description']?.toString() ?? '',
      difficulty: raw['difficulty']?.toString().toLowerCase() ?? '',
      points: _int(raw['points']),
      timeLimitSec: _int(raw['time_limit_seconds']),
      memoryMb: _int(raw['memory_limit_mb']),
      samples: [
        if (samples is List)
          for (final s in samples)
            if (s is Map)
              CodeSample(
                input: s['input']?.toString() ?? '',
                expected: s['expected_output']?.toString() ?? '',
              ),
      ],
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    difficulty,
    points,
    timeLimitSec,
    memoryMb,
    samples,
  ];
}

/// `dto.ContestCodeSession`.
class ContestCodeSession extends Equatable {
  const ContestCodeSession({
    required this.problems,
    required this.submissions,
    required this.serverTime,
    this.startedAt,
    this.deadlineAt,
    this.finishedAt,
    this.score = 0,
    this.totalPoints = 0,
    this.canSubmit = false,
  });

  final List<ContestCodeProblem> problems;

  /// Kèm `problemId` để tính điểm cao nhất mỗi đề.
  final List<(String, CodeJudgeResult)> submissions;
  final DateTime serverTime;
  final DateTime? startedAt;
  final DateTime? deadlineAt;
  final DateTime? finishedAt;
  final int score;
  final int totalPoints;
  final bool canSubmit;

  bool get started => startedAt != null;
  bool get finished => finishedAt != null;

  /// Điểm cao nhất của đề; null = chưa nộp.
  int? bestScore(String problemId) {
    int? best;
    for (final (pid, r) in submissions) {
      if (pid != problemId) continue;
      if (best == null || r.score > best) best = r.score;
    }
    return best;
  }

  static ContestCodeSession? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final problems = raw['problems'];
    final subs = raw['submissions'];
    final server = _date(raw['server_time']);
    if (server == null) return null;
    return ContestCodeSession(
      problems: problems is List
          ? problems
                .map(ContestCodeProblem.tryParse)
                .whereType<ContestCodeProblem>()
                .toList()
          : const [],
      submissions: [
        if (subs is List)
          for (final s in subs)
            if (s is Map)
              (
                s['problem_id']?.toString() ?? '',
                CodeJudgeResult.fromContest(s)!,
              ),
      ],
      serverTime: server,
      startedAt: _date(raw['started_at']),
      deadlineAt: _date(raw['deadline_at']),
      finishedAt: _date(raw['finished_at']),
      score: _int(raw['score']),
      totalPoints: _int(raw['total_points']),
      canSubmit: raw['can_submit'] == true,
    );
  }

  @override
  List<Object?> get props => [
    problems,
    submissions,
    serverTime,
    startedAt,
    deadlineAt,
    finishedAt,
    score,
    totalPoints,
    canSubmit,
  ];
}
