import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository.dart';

class TeacherAssignmentTodoRepositoryImpl
    implements TeacherAssignmentTodoRepository {
  TeacherAssignmentTodoRepositoryImpl(this._api);

  final TeacherApi _api;

  @override
  Future<ApiResult<TeacherAssignmentTodo>> todo({
    TeacherTodoScope scope = TeacherTodoScope.me,
    int limit = 20,
  }) => teacherGuard(
    () => teacherAssignmentTodo(_api, scope: scope, limit: limit),
  );

  @override
  Future<ApiResult<TeacherTodoCount>> todoCount({
    TeacherTodoScope scope = TeacherTodoScope.me,
  }) => teacherGuard(() => teacherAssignmentTodoCount(_api, scope: scope));

  @override
  Future<ApiResult<void>> decideExtension(
    String requestId, {
    required bool approve,
    String? note,
  }) => teacherGuard(
    () => teacherDecideExtension(_api, requestId, approve: approve, note: note),
  );

  @override
  Future<ApiResult<TeacherFinalizeResult>> finalizeGrades(
    String assignmentId, {
    required TeacherFinalizeMode mode,
    required bool dryRun,
    List<String>? studentIds,
  }) => teacherGuard(
    () => teacherFinalizeGrades(
      _api,
      assignmentId,
      mode: mode,
      dryRun: dryRun,
      studentIds: studentIds,
    ),
  );

  @override
  Future<ApiResult<({int reminded, int skipped})>> remind(
    String assignmentId,
  ) => teacherGuard(() => teacherRemindAssignment(_api, assignmentId));

  @override
  Future<ApiResult<({int marked, bool started, int finalizedGrades})>> regrade(
    String assignmentId,
  ) => teacherGuard(() => teacherRegradeAssignment(_api, assignmentId));
}
