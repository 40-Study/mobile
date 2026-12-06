import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';

class TeacherRequestsRepositoryImpl implements TeacherRequestsRepository {
  TeacherRequestsRepositoryImpl(this._api);

  final TeacherApi _api;

  @override
  Future<ApiResult<List<TeacherAbsenceRequest>>> absenceRequests({
    String? status,
    String? classId,
  }) => teacherGuard(
    () => teacherAbsenceRequests(_api, status: status, classId: classId),
  );

  @override
  Future<ApiResult<void>> reviewAbsence(
    String id, {
    required bool approve,
    String note = '',
  }) => teacherGuard(
    () => teacherReviewAbsence(_api, id, approve: approve, note: note),
  );

  @override
  Future<ApiResult<List<TeacherLeaveRequest>>> leaveRequests() =>
      teacherGuard(() => teacherLeaveRequests(_api));

  @override
  Future<ApiResult<void>> createLeaveRequest({
    required String sessionId,
    required String reason,
    String? substituteTeacherId,
  }) => teacherGuard(
    () => teacherCreateLeaveRequest(
      _api,
      sessionId: sessionId,
      reason: reason,
      substituteTeacherId: substituteTeacherId,
    ),
  );

  @override
  Future<ApiResult<void>> cancelLeaveRequest(String id) =>
      teacherGuard(() => teacherCancelLeaveRequest(_api, id));

  @override
  Future<ApiResult<List<TeacherLeaveRequest>>> leaveReviewRequests({
    String? status,
    String? classId,
  }) => teacherGuard(
    () => teacherLeaveReviewRequests(_api, status: status, classId: classId),
  );

  @override
  Future<ApiResult<TeacherLeaveRequest>> approveLeaveRequest(
    String id, {
    String? substituteTeacherId,
    String note = '',
  }) => teacherGuard(
    () => teacherApproveLeaveRequest(
      _api,
      id,
      substituteTeacherId: substituteTeacherId,
      note: note,
    ),
  );

  @override
  Future<ApiResult<List<TeacherSubstituteCandidate>>> leaveSubstituteCandidates(
    String requestId, {
    String keyword = '',
  }) => teacherGuard(
    () => teacherLeaveSubstituteCandidates(_api, requestId, keyword: keyword),
  );

  @override
  Future<ApiResult<TeacherLeaveRequest>> rejectLeaveRequest(
    String id, {
    required String note,
  }) => teacherGuard(() => teacherRejectLeaveRequest(_api, id, note: note));

  @override
  Future<ApiResult<List<TeacherStudent>>> myStudents() =>
      teacherGuard(() => teacherMyStudents(_api));
}
