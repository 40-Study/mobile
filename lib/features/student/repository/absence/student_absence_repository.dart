import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';

/// Đơn xin phép vắng của chính học viên (dùng chung model với phụ huynh).
abstract class StudentAbsenceRepository {
  /// Thống kê + cảnh báo nghỉ nhiều nếu xin vắng buổi [sessionId].
  Future<ApiResult<AbsencePreview>> preview(String sessionId);

  /// Route học sinh: thiếu `confirm_warnings` = chưa xác nhận nên luôn gửi rõ.
  Future<AbsenceSubmitResult> createRequest({
    required String sessionId,
    required String reason,
    required bool confirmWarnings,
  });

  Future<ApiResult<AbsenceRequestPage>> getRequests({
    int page = 1,
    int pageSize = 20,
    AbsenceRequestStatus? status,
  });

  /// Chỉ đơn mình gửi còn chờ duyệt; đơn phụ huynh gửi → 403.
  Future<ApiResult<AbsenceRequest>> cancelRequest(String requestId);
}
