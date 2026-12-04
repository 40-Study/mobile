import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/models/family_link_model.dart';

/// Phía phụ huynh của luồng `/family/link-requests`.
abstract class ParentLinkRepository {
  Future<ApiResult<ParentLinkRequestModel?>> createRequest({
    required String studentEmail,
    required String relationship,
    // YYYY-MM-DD, bắt buộc (backend 400 INVALID_STUDENT_DOB nếu thiếu/sai)
    required String studentDateOfBirth,
    String? message,
  });

  /// Yêu cầu đã gửi (mới nhất trước). Pending không có `student` (backend che).
  Future<ApiResult<List<ParentLinkRequestModel>>> getSentRequests();

  Future<ApiResult<void>> cancelRequest(String requestId);

  /// `DELETE /family/children/{childId}`; 404 LINK_NOT_FOUND nếu không còn active.
  Future<ApiResult<void>> unlinkChild(String childId);
}
