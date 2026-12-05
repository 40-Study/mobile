import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/live/student_live_collab_models.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';

/// Chat, bảng trắng, roster trong phòng live (backend kiểm thành viên buổi).
abstract interface class StudentLiveCollabRepository {
  /// GET `/api/chat/:sessionId/messages` — mới nhất trước.
  Future<ApiResult<StudentLiveChatPage>> getChatMessages(
    String sessionId, {
    int page = 1,
  });

  /// POST `/api/chat/send` — người gửi lấy từ access token.
  Future<ApiResult<StudentLiveChatMessage>> sendChatMessage(
    String sessionId,
    String message,
  );

  /// GET `/api/whiteboard/:sessionId/snapshot`.
  Future<ApiResult<StudentLiveWhiteboardSnapshot>> getWhiteboardSnapshot(
    String sessionId,
  );

  /// GET `/api/livestream/:id/participants` — vai trò + `user_name`.
  Future<ApiResult<List<StudentLiveRosterEntry>>> getRoster(String sessionId);
}

class StudentLiveCollabRepositoryImpl implements StudentLiveCollabRepository {
  StudentLiveCollabRepositoryImpl(this._dio);

  final Dio _dio;

  static const chatPageSize = 50;
  static const rosterPageSize = 100;
  static const rosterMaxPages = 5;

  @override
  Future<ApiResult<StudentLiveChatPage>> getChatMessages(
    String sessionId, {
    int page = 1,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/chat/${Uri.encodeComponent(sessionId)}/messages',
        queryParameters: {'page': page, 'page_size': chatPageSize},
      );
      final body = response.data;
      if (body is! Map) return Result.failure(_invalid());
      // Go nil slice → `data: null` khi chưa có tin
      final raw = body['data'];
      final items = (raw is List ? raw : const <Object?>[])
          .map(StudentLiveChatMessage.tryParse)
          .whereType<StudentLiveChatMessage>()
          .toList();
      return Result.success(
        StudentLiveChatPage(
          items: items,
          total: _int(body['total']) ?? items.length,
          page: _int(body['page']) ?? page,
          pageSize: _int(body['page_size']) ?? chatPageSize,
        ),
      );
    } catch (e) {
      return Result.failure(StudentLiveRepositoryImpl.liveFailureOf(e));
    }
  }

  @override
  Future<ApiResult<StudentLiveChatMessage>> sendChatMessage(
    String sessionId,
    String message,
  ) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/chat/send',
        data: {'session_id': sessionId, 'message': message},
      );
      final body = response.data;
      final saved = StudentLiveChatMessage.tryParse(
        body is Map ? body['data'] : null,
      );
      if (saved == null) return Result.failure(_invalid());
      return Result.success(saved);
    } catch (e) {
      return Result.failure(StudentLiveRepositoryImpl.liveFailureOf(e));
    }
  }

  @override
  Future<ApiResult<StudentLiveWhiteboardSnapshot>> getWhiteboardSnapshot(
    String sessionId,
  ) async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/whiteboard/${Uri.encodeComponent(sessionId)}/snapshot',
      );
      final body = response.data;
      final data = body is Map && body['data'] is Map ? body['data'] : body;
      if (data is! Map) return Result.failure(_invalid());
      final elements = data['elements'];
      return Result.success(
        StudentLiveWhiteboardSnapshot(
          elements: elements is List ? List.unmodifiable(elements) : const [],
          version: _int(data['version']) ?? 0,
          files: data['files'] is Map
              ? Map<String, Object?>.unmodifiable({
                  for (final entry in (data['files'] as Map).entries)
                    if (entry.key is String) entry.key as String: entry.value,
                })
              : const {},
        ),
      );
    } catch (e) {
      return Result.failure(StudentLiveRepositoryImpl.liveFailureOf(e));
    }
  }

  @override
  Future<ApiResult<List<StudentLiveRosterEntry>>> getRoster(
    String sessionId,
  ) async {
    try {
      final entries = <StudentLiveRosterEntry>[];
      // Phân trang tới hết `total` (backend tối đa 100/trang), chặn 5 trang
      for (var page = 1; page <= rosterMaxPages; page++) {
        final response = await _dio.get<dynamic>(
          '/api/livestream/${Uri.encodeComponent(sessionId)}/participants',
          queryParameters: {'page': page, 'page_size': rosterPageSize},
        );
        final body = response.data;
        if (body is! Map) return Result.failure(_invalid());
        final raw = body['data'];
        final items = raw is List ? raw : const <Object?>[];
        entries.addAll(
          items
              .map(StudentLiveRosterEntry.tryParse)
              .whereType<StudentLiveRosterEntry>(),
        );
        final total = _int(body['total']) ?? 0;
        if (items.length < rosterPageSize || page * rosterPageSize >= total) {
          break;
        }
      }
      return Result.success(List.unmodifiable(entries));
    } catch (e) {
      return Result.failure(StudentLiveRepositoryImpl.liveFailureOf(e));
    }
  }

  static int? _int(Object? value) => switch (value) {
    final num v => v.toInt(),
    final String v => int.tryParse(v),
    _ => null,
  };

  static Failure _invalid() =>
      const ServerFailure(code: StudentLiveErrorCodes.invalidResponse);
}
