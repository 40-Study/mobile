import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';

abstract class ChildAbsenceRepository {
  Future<ApiResult<AbsenceRequestPage>> getRequests(
    String childId, {
    int page = 1,
    int pageSize = 20,
    AbsenceRequestStatus? status,
  });

  /// Thống kê + cảnh báo nghỉ nhiều của buổi [sessionId] trước khi gửi.
  Future<ApiResult<AbsencePreview>> preview(String childId, String sessionId);

  /// [confirmWarnings] null = không gửi trường (backend coi như đã xác nhận).
  Future<AbsenceSubmitResult> createRequest(
    String childId, {
    required String sessionId,
    required String reason,
    bool? confirmWarnings,
  });

  Future<ApiResult<AbsenceRequest>> cancelRequest(
    String childId,
    String requestId,
  );

  /// Buổi sắp tới + buổi tuần này; chỉ lỗi khi cả 2 nguồn lỗi.
  Future<ApiResult<List<AbsenceSessionOption>>> getSessionOptions(
    String childId,
  );

  /// Buổi của một lớp (kể cả đã qua/đã huỷ) từ chi tiết lớp.
  Future<ApiResult<List<AbsenceSessionOption>>> getClassSessions(
    String childId,
    String classId,
  );
}
