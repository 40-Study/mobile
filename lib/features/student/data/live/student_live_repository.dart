import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/features/student/data/live/student_live_models.dart';

/// Data layer cho phòng học trực tiếp của học sinh (`/api/livestream`).
abstract interface class StudentLiveRepository {
  /// GET `/api/livestream/:id` — backend kiểm học sinh thuộc lớp/khoá.
  Future<ApiResult<StudentLiveSession>> getSession(String sessionId);

  /// POST `/api/livestream/:id/join` — cấp token LiveKit + server_url.
  Future<ApiResult<StudentLiveJoinInfo>> join(String sessionId);

  /// POST `/api/livestream/:id/leave` — best effort khi rời phòng.
  Future<ApiResult<void>> leave(String sessionId);

  /// GET `/api/livestream?status=live` — buổi đang diễn ra của các lớp mình học.
  Future<ApiResult<StudentLiveSessionPage>> getLiveSessions({int page = 1});

  /// GET `/api/livestream/:id/recordings` — bản ghi mới nhất trước.
  Future<ApiResult<List<StudentLiveRecording>>> getRecordings(String sessionId);
}

class StudentLiveRepositoryImpl implements StudentLiveRepository {
  StudentLiveRepositoryImpl(this._dio);

  final Dio _dio;

  static const pageSize = 20;

  @override
  Future<ApiResult<StudentLiveSession>> getSession(String sessionId) async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/livestream/${Uri.encodeComponent(sessionId)}',
      );
      final session = StudentLiveSession.tryParse(_data(response.data));
      if (session == null) return Result.failure(_invalidResponse());
      return Result.success(session);
    } catch (e) {
      return Result.failure(liveFailureOf(e));
    }
  }

  @override
  Future<ApiResult<StudentLiveJoinInfo>> join(String sessionId) async {
    try {
      // Tên hiển thị server lấy từ hồ sơ; `name` trong body bị bỏ qua.
      // Body JSON rỗng để BodyParser của backend nhận đúng content-type.
      final response = await _dio.post<dynamic>(
        '/api/livestream/${Uri.encodeComponent(sessionId)}/join',
        data: const <String, Object?>{},
      );
      final info = StudentLiveJoinInfo.tryParse(_data(response.data));
      if (info == null) return Result.failure(_invalidResponse());
      return Result.success(info);
    } catch (e) {
      return Result.failure(liveFailureOf(e));
    }
  }

  @override
  Future<ApiResult<void>> leave(String sessionId) async {
    try {
      await _dio.post<dynamic>(
        '/api/livestream/${Uri.encodeComponent(sessionId)}/leave',
      );
      return const Result.success(null);
    } catch (e) {
      return Result.failure(liveFailureOf(e));
    }
  }

  @override
  Future<ApiResult<StudentLiveSessionPage>> getLiveSessions({
    int page = 1,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/livestream',
        queryParameters: {
          'status': 'live',
          'page': page,
          'page_size': pageSize,
        },
      );
      final body = response.data;
      if (body is! Map) return Result.failure(_invalidResponse());
      final raw = body['data'];
      final items = (raw is List ? raw : const <Object?>[])
          .map(StudentLiveSession.tryParse)
          .whereType<StudentLiveSession>()
          // Server tính quá giờ → chỉ giữ buổi còn live thật
          .where((s) => s.isLive)
          .toList();
      return Result.success(
        StudentLiveSessionPage(
          items: items,
          total: _int(body['total']) ?? items.length,
          page: _int(body['page']) ?? page,
          pageSize: _int(body['page_size']) ?? pageSize,
        ),
      );
    } catch (e) {
      return Result.failure(liveFailureOf(e));
    }
  }

  @override
  Future<ApiResult<List<StudentLiveRecording>>> getRecordings(
    String sessionId,
  ) async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/livestream/${Uri.encodeComponent(sessionId)}/recordings',
      );
      final body = response.data;
      final raw = body is Map ? body['data'] : body;
      if (raw is! List) return Result.failure(_invalidResponse());
      return Result.success(
        raw
            .map(StudentLiveRecording.tryParse)
            .whereType<StudentLiveRecording>()
            .toList(),
      );
    } catch (e) {
      return Result.failure(liveFailureOf(e));
    }
  }

  static Object? _data(Object? body) =>
      body is Map && body['data'] is Map ? body['data'] : body;

  static int? _int(Object? value) => switch (value) {
    final int v => v,
    final num v => v.toInt(),
    final String v => int.tryParse(v),
    _ => null,
  };

  static Failure _invalidResponse() =>
      const ServerFailure(code: StudentLiveErrorCodes.invalidResponse);

  // Map lỗi join/get sang mã ổn định: 403 mang mã ở `message`, 500 "session is not live"...
  static Failure liveFailureOf(Object e) {
    if (e is! DioException) return UnknownFailure(e.toString());
    final response = e.response;
    final status = response?.statusCode;
    final body = response?.data;
    if (response != null && status != 401 && body is Map) {
      final message = body['message'];
      final error = body['error'];
      final code = body['code'];
      if (status == 403) {
        return ServerFailure(
          code: message is String && message.isNotEmpty ? message : null,
          statusCode: 403,
        );
      }
      if (code == StudentLiveErrorCodes.unavailable) {
        return ServerFailure(code: code as String, statusCode: status);
      }
      // Mã ổn định của join (12/2026); chuỗi `error` cũ chỉ còn là fallback
      final byCode = switch (code) {
        StudentLiveJoinCodes.ended => StudentLiveErrorCodes.ended,
        StudentLiveJoinCodes.cancelled => StudentLiveErrorCodes.cancelled,
        // Chưa live (chưa tới giờ / chưa có giờ hẹn) → câu chung
        StudentLiveJoinCodes.notLive => StudentLiveErrorCodes.notStarted,
        StudentLiveJoinCodes.full => StudentLiveErrorCodes.full,
        StudentLiveJoinCodes.notFound => StudentLiveErrorCodes.notFound,
        _ => null,
      };
      if (byCode != null) {
        return ServerFailure(code: byCode, statusCode: status);
      }
      final text = error is String ? error.toLowerCase() : '';
      if (text.contains('not live') || status == 409) {
        return ServerFailure(
          code: StudentLiveErrorCodes.notStarted,
          statusCode: status,
        );
      }
      if (text.contains('session is full')) {
        return ServerFailure(
          code: StudentLiveErrorCodes.full,
          statusCode: status,
        );
      }
      if (status == 404 || text.contains('not found')) {
        return ServerFailure(
          code: StudentLiveErrorCodes.notFound,
          statusCode: status,
        );
      }
    }
    final mapped = e.error;
    return mapped is Failure ? mapped : DioErrorMapper.map(e);
  }
}
