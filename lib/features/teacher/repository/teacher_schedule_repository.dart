import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_data.dart';
import 'package:study/features/teacher/data/models/teacher_schedule_inputs.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';

/// Lịch dạy, buổi học, điểm danh và buổi live (bọc `schedule_api.dart`).
/// Chi tiết lớp + quyền sửa lịch dùng `TeacherClassRepository`; đơn xin nghỉ
/// dùng `TeacherRequestsRepository`.
abstract class TeacherScheduleRepository {
  /// Lớp trong scope + buổi trong [from]..[to] (kể cả buổi huỷ có ngày).
  Future<ApiResult<TeacherScheduleData>> schedule({
    required String? organizationId,
    required DateTime from,
    required DateTime to,
  });

  /// Buổi thật sắp tới (60 ngày) của giáo viên, để xin nghỉ.
  Future<ApiResult<List<TeacherOccurrence>>> upcomingSessions();

  /// GET /classes/:classId/sessions/:sessionId.
  Future<ApiResult<Map<String, dynamic>>> session(
    String classId,
    String sessionId,
  );

  /// Huỷ buổi — PUT status=cancelled.
  Future<ApiResult<void>> cancelSession(
    String classId,
    String sessionId, {
    required String reason,
  });

  /// Tạo buổi thật từ lịch lặp cho [date]; trả id buổi.
  Future<ApiResult<String?>> createSessionFromSchedule({
    required String classId,
    required String scheduleId,
    required DateTime date,
  });

  /// Tạo ([id] null) hoặc sửa buổi lẻ / lịch cố định; tạo buổi lẻ trả id mới.
  Future<ApiResult<String?>> saveSchedule(
    String classId,
    TeacherScheduleInput input, {
    String? id,
  });

  /// Sinh buổi từ lịch cố định trong [from]..[until]. BE 409 kèm `skipped`
  /// vẫn trả success với [TeacherGenerateResult.failure] khác null.
  Future<ApiResult<TeacherGenerateResult>> generateSessions(
    String classId, {
    required DateTime from,
    required DateTime until,
  });

  /// Xoá lịch cố định.
  Future<ApiResult<void>> deleteSchedule(String classId, String scheduleId);

  /// Đơn xin vắng (mọi trạng thái) của một buổi.
  Future<ApiResult<List<TeacherAbsenceRequest>>> sessionAbsences({
    required String classId,
    required String sessionId,
  });

  /// Bản ghi điểm danh hiện có: student_id → bản ghi. Lỗi mạng luôn là
  /// `NetworkFailure`.
  Future<ApiResult<Map<String, TeacherSavedAttendance>>> sessionAttendances(
    String sessionId,
  );

  /// Dữ liệu mở màn điểm danh (quyền, học sinh, bản đã lưu, HS có phép).
  /// Chi tiết buổi/HS có phép lỗi thì bỏ qua; dừng sớm khi không có quyền.
  Future<ApiResult<TeacherAttendanceSheet>> attendanceSheet({
    required String classId,
    required String sessionId,
  });

  /// Lưu điểm danh: tạo mới qua bulk, sửa qua PUT. Lỗi mạng luôn là
  /// `NetworkFailure`; conflict/chưa tới giờ nhận ra qua
  /// `teacherIsAttendanceConflictFailure` / `teacherIsSessionNotStartedFailure`.
  Future<ApiResult<void>> saveAttendances(
    String sessionId, {
    required Map<String, TeacherAttendanceEntry> creates,
    required Map<String, ({String id, TeacherAttendanceEntry entry})> updates,
  });

  /// GV của lớp (ứng viên dạy thay), bỏ [excludeId].
  Future<ApiResult<List<(String, String)>>> classTeachers(
    String classId, {
    String? excludeId,
  });

  /// Tạo buổi live; trả id.
  Future<ApiResult<String?>> createLive(TeacherLiveSessionInput input);

  /// Sửa buổi live (chỉ trường khác null).
  Future<ApiResult<void>> updateLive(String id, TeacherLiveSessionInput input);
}

/// Kết quả sinh buổi: [report] luôn có; [failure] khác null khi BE từ chối
/// (409) nhưng vẫn trả danh sách ngày bị bỏ qua.
class TeacherGenerateResult {
  const TeacherGenerateResult(this.report, {this.failure});
  final TeacherGenerateReport report;
  final Failure? failure;
}
