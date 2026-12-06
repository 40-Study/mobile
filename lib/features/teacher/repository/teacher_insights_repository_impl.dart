import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository.dart';

class TeacherInsightsRepositoryImpl implements TeacherInsightsRepository {
  TeacherInsightsRepositoryImpl(this._api);

  final TeacherApi _api;

  @override
  Future<ApiResult<List<TeacherClassData>>> managedClasses() =>
      teacherGuard(() => teacherManagedClasses(_api));

  @override
  Future<ApiResult<TeacherAlertList>> studentAlerts({String? classId}) =>
      teacherGuard(() => teacherStudentAlerts(_api, classId: classId));

  @override
  Future<ApiResult<List<TeacherStudentInsight>>> studentInsights({
    String? classId,
  }) => teacherGuard(() => teacherStudentInsights(_api, classId: classId));

  @override
  Future<ApiResult<void>> recomputeAlerts(String classId) =>
      teacherGuard(() => teacherRecomputeAlerts(_api, classId));

  @override
  Future<ApiResult<TeacherStudentAlert>> dismissAlert(String alertId) =>
      teacherGuard(() => teacherDismissAlert(_api, alertId));

  @override
  Future<ApiResult<TeacherInsightProfile>> profile(
    String studentId, {
    String? classId,
  }) => teacherGuard(
    () => teacherInsightProfile(_api, studentId, classId: classId),
  );

  @override
  Future<ApiResult<List<TeacherProfileAssignment>>> assignments(
    String studentId, {
    String? classId,
  }) => teacherGuard(
    () => teacherInsightAssignments(_api, studentId, classId: classId),
  );

  @override
  Future<ApiResult<List<TeacherProfileSession>>> attendance(
    String studentId, {
    String? classId,
  }) => teacherGuard(
    () => teacherInsightAttendance(_api, studentId, classId: classId),
  );

  @override
  Future<ApiResult<List<TeacherProfileGradebook>>> grades(
    String studentId, {
    String? classId,
  }) => teacherGuard(
    () => teacherInsightGrades(_api, studentId, classId: classId),
  );

  @override
  Future<ApiResult<List<TeacherProfileEvaluation>>> evaluations(
    String studentId, {
    String? classId,
  }) => teacherGuard(
    () => teacherInsightEvaluations(_api, studentId, classId: classId),
  );

  @override
  Future<ApiResult<TeacherAlertThresholds>> thresholds(String path) =>
      _thresholdGuard(() => teacherGetThresholds(_api, path));

  @override
  Future<ApiResult<TeacherAlertThresholds>> saveThresholds(
    String path,
    Map<String, dynamic> values,
  ) => _thresholdGuard(() => teacherPutThresholds(_api, path, values));

  @override
  Future<ApiResult<TeacherAlertThresholds>> resetThresholds(String path) =>
      _thresholdGuard(() => teacherDeleteThresholds(_api, path));

  /// Như [teacherGuard], riêng INVALID_ALERT_THRESHOLD giữ field/min/max.
  Future<ApiResult<T>> _thresholdGuard<T>(Future<T> Function() run) async {
    (String, int, int)? invalid;
    final result = await teacherGuard(() async {
      try {
        return await run();
      } catch (error) {
        invalid = teacherInvalidThreshold(error);
        rethrow;
      }
    });
    final range = invalid;
    final failure = result.errorOrNull;
    if (range == null || failure == null) return result;

    return Result.failure(
      teacherInvalidThresholdFailure(range, message: failure.message),
    );
  }
}
