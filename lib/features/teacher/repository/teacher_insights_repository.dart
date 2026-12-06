import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';

/// Theo dõi học viên: cảnh báo, chỉ số, hồ sơ học tập, ngưỡng cảnh báo
/// (bọc `teacher_student_insights_api.dart`).
abstract class TeacherInsightsRepository {
  /// Lớp quản lý được (bỏ lớp lưu trữ / chỉ dạy thay / bị khoá).
  Future<ApiResult<List<TeacherClassData>>> managedClasses();

  /// Cảnh báo đang mở (mọi trang).
  Future<ApiResult<TeacherAlertList>> studentAlerts({String? classId});

  Future<ApiResult<List<TeacherStudentInsight>>> studentInsights({
    String? classId,
  });

  /// Tính lại cảnh báo một lớp (429 khi gọi quá 1 lần/phút).
  Future<ApiResult<void>> recomputeAlerts(String classId);

  Future<ApiResult<TeacherStudentAlert>> dismissAlert(String alertId);

  Future<ApiResult<TeacherInsightProfile>> profile(
    String studentId, {
    String? classId,
  });

  Future<ApiResult<List<TeacherProfileAssignment>>> assignments(
    String studentId, {
    String? classId,
  });

  Future<ApiResult<List<TeacherProfileSession>>> attendance(
    String studentId, {
    String? classId,
  });

  Future<ApiResult<List<TeacherProfileGradebook>>> grades(
    String studentId, {
    String? classId,
  });

  Future<ApiResult<List<TeacherProfileEvaluation>>> evaluations(
    String studentId, {
    String? classId,
  });

  /// Ngưỡng của một cấp ([path] từ `teacherThresholdPath`).
  /// Lỗi INVALID_ALERT_THRESHOLD → `teacherInvalidThresholdFailure`.
  Future<ApiResult<TeacherAlertThresholds>> thresholds(String path);

  /// PUT ghi thay toàn bộ values của cấp.
  Future<ApiResult<TeacherAlertThresholds>> saveThresholds(
    String path,
    Map<String, dynamic> values,
  );

  /// DELETE dòng của cấp lớp/học viên (về kế thừa).
  Future<ApiResult<TeacherAlertThresholds>> resetThresholds(String path);
}
