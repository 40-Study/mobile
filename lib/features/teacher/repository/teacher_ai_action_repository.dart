import 'package:study/core/error/result.dart';

/// Lệnh ghi của thẻ hành động trợ lý AI giảng viên (payload đã dựng sẵn
/// từ bản nháp của thẻ). [sendMessage]/[createPersonalEvent] dùng chung sheet
/// với phụ huynh nên lỗi map theo `DioErrorMapper`; lệnh khác theo
/// `teacherFailureOf`.
abstract class TeacherAiActionRepository {
  /// Mở hội thoại 1-1 với [recipientUserId] rồi gửi [text].
  Future<ApiResult<void>> sendMessage(String recipientUserId, String text);

  /// POST /assignments/:id/extend.
  Future<ApiResult<void>> extendDeadline(String assignmentId, DateTime endTime);

  /// POST /classes/:id/sessions.
  Future<ApiResult<void>> createSession(
    String classId,
    Map<String, dynamic> body,
  );

  /// PUT /classes/:id/sessions/:sessionId.
  Future<ApiResult<void>> rescheduleSession(
    String classId,
    String sessionId,
    Map<String, dynamic> body,
  );

  /// DELETE /classes/:id/sessions/:sessionId (kèm lý do nếu có).
  Future<ApiResult<void>> cancelSession(
    String classId,
    String sessionId,
    String reason,
  );

  /// POST /me/events.
  Future<ApiResult<void>> createPersonalEvent(Map<String, dynamic> body);
}
