import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/live_api.dart';

/// Phòng live của giáo viên: danh sách/chi tiết buổi, vòng đời REST
/// (start/join/end/leave), bản ghi, đánh giá AI, người tham gia, chat và bảng
/// trắng trong phòng. Kết nối LiveKit (`lk.Room`) không nằm ở đây.
abstract class TeacherLiveRepository {
  /// GET /livestream (đủ mọi trang), đã sắp theo [teacherSortLiveSessions].
  Future<ApiResult<List<Map<String, dynamic>>>> sessions({String? classId});

  /// GET /livestream/:id.
  Future<ApiResult<Map<String, dynamic>>> session(String sessionId);

  /// Id lớp đang dạy (chưa lưu trữ) — host hoặc GV lớp được start/end.
  Future<ApiResult<Set<String>>> liveClassIds();

  /// GET /classes/me (trang 1, 100 lớp) để chọn lớp khi tạo phòng.
  Future<ApiResult<List<Map<String, dynamic>>>> classOptions();

  /// POST /livestream: mở phòng ngay cho [classId] (có `scheduled_at` để BE
  /// gắn vào buổi học trùng giờ).
  Future<ApiResult<void>> createRoom({
    required String title,
    required String classId,
    required String scheduledAt,
  });

  /// POST /livestream/:id/start.
  Future<ApiResult<void>> start(String sessionId);

  /// POST /livestream/:id/join; trả body (token, server_url, role…).
  Future<ApiResult<Map<String, dynamic>>> join(String sessionId, String name);

  /// POST /livestream/:id/end; trả body thô (có thể kèm `warning`).
  Future<ApiResult<dynamic>> end(String sessionId);

  /// POST /livestream/:id/leave.
  Future<ApiResult<void>> leave(String sessionId);

  /// DELETE /livestream/:id (buổi chưa bắt đầu).
  Future<ApiResult<void>> delete(String sessionId);

  Future<ApiResult<TeacherLiveRecordings>> recordings(String sessionId);

  /// POST /livestream/:id/recording/start|stop.
  Future<ApiResult<void>> toggleRecording(
    String sessionId, {
    required bool start,
  });

  Future<ApiResult<void>> addExternalRecording(
    String sessionId, {
    required String url,
    int? part,
  });

  /// Trả import_status (pending | done).
  Future<ApiResult<String>> importRecording(
    String sessionId,
    String recordingId,
  );

  Future<ApiResult<void>> deleteRecording(String sessionId, String recordingId);

  /// POST /livestreams/:id/evaluate (đã sắp rủi ro cao lên trên).
  Future<ApiResult<List<TeacherSessionEvaluation>>> evaluate(String sessionId);

  Future<ApiResult<TeacherLiveAnalytics>> analytics(String sessionId);

  /// Người trong phòng (đủ mọi trang).
  Future<ApiResult<List<Map<String, dynamic>>>> participants(String sessionId);

  /// Tắt mic/cam (`mute`, `mute_camera`) hoặc mời ra (`kick`).
  Future<ApiResult<void>> moderate(
    String sessionId,
    Map<String, dynamic> person,
    String action,
  );

  /// GET /chat/:id/messages theo trang (30 tin/trang).
  Future<ApiResult<List<Map<String, dynamic>>>> chatMessages(
    String sessionId, {
    required int page,
  });

  Future<ApiResult<void>> sendChat(String sessionId, String message);

  /// Ghim/bỏ ghim tin ([action] = pin | unpin).
  Future<ApiResult<void>> chatAction(String messageId, String action);

  Future<ApiResult<void>> deleteChat(String messageId);

  /// GET /whiteboard/:id/snapshot.
  Future<ApiResult<Map<String, dynamic>>> whiteboard(String sessionId);

  /// Lưu snapshot `version + 1` sau khi kiểm version server (BE nhận cả
  /// snapshot nên phải kiểm trước). Trả files đã gộp với bản server; lệch
  /// version → lỗi [conflictMessage].
  Future<ApiResult<Map<String, dynamic>>> saveWhiteboard(
    String sessionId, {
    required List<Map<String, dynamic>> elements,
    required Map<String, dynamic> appState,
    required Map<String, dynamic> files,
    required int version,
    required String conflictMessage,
  });

  /// POST /whiteboard/:id/event (`whiteboard_event`/`update`, cùng format web).
  Future<ApiResult<void>> broadcastWhiteboard(
    String sessionId,
    Map<String, dynamic> snapshot,
  );

  Future<ApiResult<void>> lockWhiteboard(
    String sessionId, {
    required bool locked,
  });
}
