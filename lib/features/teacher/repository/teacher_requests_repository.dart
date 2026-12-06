import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';

/// Đơn xin vắng (học sinh), đơn xin nghỉ (giáo viên) và học sinh của giáo viên
/// (bọc `teacher_requests_api.dart`).
abstract class TeacherRequestsRepository {
  Future<ApiResult<List<TeacherAbsenceRequest>>> absenceRequests({
    String? status,
    String? classId,
  });

  Future<ApiResult<void>> reviewAbsence(
    String id, {
    required bool approve,
    String note = '',
  });

  /// Đơn xin nghỉ của chính giáo viên.
  Future<ApiResult<List<TeacherLeaveRequest>>> leaveRequests();

  Future<ApiResult<void>> createLeaveRequest({
    required String sessionId,
    required String reason,
    String? substituteTeacherId,
  });

  Future<ApiResult<void>> cancelLeaveRequest(String id);

  /// Đơn xin nghỉ người gọi được duyệt.
  Future<ApiResult<List<TeacherLeaveRequest>>> leaveReviewRequests({
    String? status,
    String? classId,
  });

  Future<ApiResult<TeacherLeaveRequest>> approveLeaveRequest(
    String id, {
    String? substituteTeacherId,
    String note = '',
  });

  Future<ApiResult<List<TeacherSubstituteCandidate>>> leaveSubstituteCandidates(
    String requestId, {
    String keyword = '',
  });

  Future<ApiResult<TeacherLeaveRequest>> rejectLeaveRequest(
    String id, {
    required String note,
  });

  /// GET /teachers/me/students (đủ mọi trang, gộp theo học sinh).
  Future<ApiResult<List<TeacherStudent>>> myStudents();
}
