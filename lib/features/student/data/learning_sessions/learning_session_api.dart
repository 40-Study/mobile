import 'package:dio/dio.dart';

/// Route `router/learning_session_router.go` (contract C1): phiên tập trung
/// khi xem video bài học.
///
/// Gọi thẳng [Dio] (không qua retrofit/DI) vì chỉ player dùng; lỗi ném
/// [DioException] để tracker tự nuốt.
class LearningSessionApi {
  LearningSessionApi(this._dio);

  final Dio _dio;

  /// 201 `{data: {session_id}}`; 403 `LESSON_LOCKED`, 429 `RATE_LIMITED`
  /// (30/phút). Trả null khi body sai format.
  Future<String?> create({
    required String lessonId,
    required DateTime clientStartedAt,
  }) async {
    final response = await _dio.post<dynamic>(
      '/api/learning-sessions',
      data: {
        'lesson_id': lessonId,
        'client_started_at': clientStartedAt.toUtc().toIso8601String(),
      },
    );
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    final id = data is Map ? data['session_id'] : null;
    return id is String && id.isNotEmpty ? id : null;
  }

  /// 204; ≤200 sự kiện/lô (`TOO_MANY_EVENTS`), body ≤64KB,
  /// 409 `SESSION_ENDED` / `SESSION_EVENT_LIMIT`.
  Future<void> addEvents(String sessionId, List<Map<String, Object>> events) =>
      _dio.post<dynamic>(
        '/api/learning-sessions/${Uri.encodeComponent(sessionId)}/events',
        data: {'events': events},
      );

  /// Idempotent; kết quả (focus_score...) mobile chưa hiển thị nên bỏ qua.
  Future<void> end(String sessionId) => _dio.post<dynamic>(
    '/api/learning-sessions/${Uri.encodeComponent(sessionId)}/end',
  );
}
