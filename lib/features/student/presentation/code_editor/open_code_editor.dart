import 'package:flutter/material.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/models/student_assignment.dart';
import 'package:study/features/student/data/submissions/code_languages.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:study/features/student/presentation/code_editor/code_contest_room_screen.dart';
import 'package:study/features/student/presentation/code_editor/code_editor_screen.dart';
import 'package:study/features/student/presentation/code_editor/submission_code_screen.dart';
import 'package:study/features/student/presentation/code_editor/submission_history_screen.dart';
import 'package:study/features/student/presentation/code_editor/submission_result_screen.dart';

/// Đề từ bài tập lớp (`/me/assignments`).
CodeProblem assignmentCodeProblem(StudentAssignment a) => CodeProblem(
  title: a.title,
  description: a.description ?? '',
  languages: judgeableLanguages(a.languages),
  starterCode: a.starterCode,
  timeLimitSec: a.timeLimit,
  memoryMb: a.memoryLimit,
);

/// Editor bài tập lớp kiểu code.
Future<void> openAssignmentCodeEditor(
  BuildContext context,
  StudentAssignment assignment, {
  CodeJudgeResult? initialSubmission,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => CodeEditorScreen(
      target: AssignmentCodeTarget(assignment.id),
      title: assignment.title,
      problem: assignmentCodeProblem(assignment),
      dueAt: assignment.dueDate,
      initialSubmission: initialSubmission,
    ),
  ),
);

/// Bài tập code trong bài học (đề tải từ server).
Future<void> openLessonCodeExercise(
  BuildContext context, {
  required String lessonId,
  required String exerciseId,
  required String title,
  String? contentId,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => CodeEditorScreen(
      target: LessonCodeTarget(
        lessonId: lessonId,
        exerciseId: exerciseId,
        contentId: contentId,
      ),
      title: title,
    ),
  ),
);

/// Editor một đề của cuộc thi code.
Future<void> openContestCodeProblem(
  BuildContext context, {
  required String contestId,
  required ContestCodeProblem problem,
  required String letter,
  DateTime? deadline,
  CodeSubmissionRepository? repository,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => CodeEditorScreen(
      target: ContestCodeTarget(contestId: contestId, problemId: problem.id),
      title: '$letter · ${problem.title}',
      repository: repository,
      deadline: deadline,
      problem: CodeProblem(
        title: problem.title,
        description: problem.description,
        languages: contestCodeLanguages,
        timeLimitSec: problem.timeLimitSec,
        memoryMb: problem.memoryMb,
        samples: problem.samples,
        points: problem.points,
        difficulty: problem.difficulty,
      ),
    ),
  ),
);

/// Màn kết quả; trả về lần nộp người dùng chọn "Mở trong editor" (nếu có).
Future<CodeJudgeResult?> openSubmissionResult(
  BuildContext context, {
  required CodeJudgeResult result,
  CodeSubmissionRepository? repository,
  String? assignmentId,
  bool showEdit = true,
}) => Navigator.of(context).push<CodeJudgeResult>(
  MaterialPageRoute(
    builder: (_) => SubmissionResultScreen(
      result: result,
      repository: repository,
      assignmentId: assignmentId,
      showEdit: showEdit,
    ),
  ),
);

/// Lịch sử nộp theo [target] (bài tập lớp hoặc bài học); [assignmentId] là
/// cách gọi gọn cho bài tập lớp. Pop trả về lần nộp chọn mở lại trong editor.
Future<CodeJudgeResult?> openSubmissionHistory(
  BuildContext context, {
  String? assignmentId,
  CodeTarget? target,
  String? exerciseTitle,
  int? passPercentage,
  CodeSubmissionRepository? repository,
}) => Navigator.of(context).push<CodeJudgeResult>(
  MaterialPageRoute(
    builder: (_) => SubmissionHistoryScreen(
      assignmentId: assignmentId,
      target: target,
      exerciseTitle: exerciseTitle,
      passPercentage: passPercentage,
      repository: repository,
    ),
  ),
);

Future<CodeJudgeResult?> openSubmissionCode(
  BuildContext context, {
  required CodeJudgeResult result,
  CodeSubmissionRepository? repository,
  String? assignmentId,
}) => Navigator.of(context).push<CodeJudgeResult>(
  MaterialPageRoute(
    builder: (_) => SubmissionCodeScreen(
      result: result,
      repository: repository,
      assignmentId: assignmentId,
    ),
  ),
);

/// Phòng thi lập trình.
Future<void> openCodeContestRoom(
  BuildContext context,
  ContestSummary contest,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => CodeContestRoomScreen(contest: contest),
  ),
);
