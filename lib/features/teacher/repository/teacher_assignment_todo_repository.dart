import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';

/// Việc cần làm với bài tập: todo, gia hạn, chốt điểm, nhắc, chấm lại
/// (bọc `assignment_todo_api.dart`).
abstract class TeacherAssignmentTodoRepository {
  Future<ApiResult<TeacherAssignmentTodo>> todo({
    TeacherTodoScope scope = TeacherTodoScope.me,
    int limit = 20,
  });

  Future<ApiResult<TeacherTodoCount>> todoCount({
    TeacherTodoScope scope = TeacherTodoScope.me,
  });

  Future<ApiResult<void>> decideExtension(
    String requestId, {
    required bool approve,
    String? note,
  });

  Future<ApiResult<TeacherFinalizeResult>> finalizeGrades(
    String assignmentId, {
    required TeacherFinalizeMode mode,
    required bool dryRun,
    List<String>? studentIds,
  });

  Future<ApiResult<({int reminded, int skipped})>> remind(String assignmentId);

  Future<ApiResult<({int marked, bool started, int finalizedGrades})>> regrade(
    String assignmentId,
  );
}
