import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_sse_parser.dart';

/// Trợ lý AI (`/api/ai/*`, contract C2). Không cache: hội thoại chỉ sống
/// trong bộ nhớ của màn hình, lịch sử ở server theo session_id.
abstract interface class AiRepository {
  /// GET `/api/ai/health` — luôn 200, AI tắt thì healthy=false.
  Future<ApiResult<AiHealth>> health();

  /// POST `/api/ai/chat` — trả lời trọn (fallback khi stream lỗi).
  Future<ApiResult<AiChatReply>> chat(
    AiChatRequest request, {
    CancelToken? cancelToken,
  });

  /// POST `/api/ai/chat/stream` — SSE; lỗi trong luồng ra [AiStreamFailed].
  Future<ApiResult<AiChatStream>> openChatStream(
    AiChatRequest request, {
    CancelToken? cancelToken,
  });
}

class AiRepositoryImpl implements AiRepository {
  AiRepositoryImpl(this._dio);

  final Dio _dio;

  // Model AI chạy CPU: backend chờ 60s (chat) / 120s (stream)
  static const _chatTimeout = Duration(seconds: 75);
  static const _streamTimeout = Duration(seconds: 130);
  static const _maxErrorBodyBytes = 16 * 1024;

  @override
  Future<ApiResult<AiHealth>> health() async {
    try {
      final res = await _dio.get<dynamic>('/api/ai/health');
      final health = AiHealth.tryParse(_data(res.data));
      if (health == null) return const Result.failure(aiInvalidResponseFailure);
      return Result.success(health);
    } on DioException catch (e) {
      return Result.failure(await _mapDioError(e));
    } catch (_) {
      return const Result.failure(aiInvalidResponseFailure);
    }
  }

  @override
  Future<ApiResult<AiChatReply>> chat(
    AiChatRequest request, {
    CancelToken? cancelToken,
  }) async {
    try {
      final res = await _dio.post<dynamic>(
        '/api/ai/chat',
        data: request.toJson(),
        cancelToken: cancelToken,
        options: Options(receiveTimeout: _chatTimeout),
      );
      final reply = AiChatReply.tryParse(_data(res.data));
      if (reply == null) return const Result.failure(aiInvalidResponseFailure);
      return Result.success(reply);
    } on DioException catch (e) {
      return Result.failure(await _mapDioError(e));
    } catch (_) {
      return const Result.failure(aiInvalidResponseFailure);
    }
  }

  @override
  Future<ApiResult<AiChatStream>> openChatStream(
    AiChatRequest request, {
    CancelToken? cancelToken,
  }) async {
    try {
      final res = await _dio.post<ResponseBody>(
        '/api/ai/chat/stream',
        data: request.toJson(),
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: _streamTimeout,
          headers: const {'Accept': 'text/event-stream'},
        ),
      );
      final body = res.data;
      final type = res.headers.value(Headers.contentTypeHeader) ?? '';
      if (body == null || !type.contains('text/event-stream')) {
        // Proxy trả về thứ khác SSE → bỏ body, để cubit fallback
        await body?.stream.listen(null).cancel();
        return const Result.failure(aiInvalidResponseFailure);
      }
      final session = res.headers.value('x-ai-session-id');
      return Result.success(
        AiChatStream(
          sessionId: session != null && session.isNotEmpty ? session : null,
          events: aiStreamEvents(body.stream),
        ),
      );
    } on DioException catch (e) {
      return Result.failure(await _mapDioError(e));
    } catch (_) {
      return const Result.failure(aiInvalidResponseFailure);
    }
  }

  static Object? _data(Object? body) =>
      body is Map && body['data'] is Map ? body['data'] : body;

  /// Map lỗi Dio; với ResponseType.stream phải tự đọc body lỗi (429/503).
  Future<Failure> _mapDioError(DioException e) async {
    if (e.type == DioExceptionType.cancel) return aiCancelledFailure;
    final response = e.response;
    if (response == null) return DioErrorMapper.map(e);
    var data = response.data;
    if (data is ResponseBody) data = await _readErrorBody(data);
    final status = response.statusCode ?? 0;
    if (status == 429) {
      final header = int.tryParse(
        response.headers.value('retry-after')?.trim() ?? '',
      );
      final bodyValue = data is Map ? data['retry_after'] : null;
      return aiRateLimitedFailure(
        header ?? (bodyValue is num ? bodyValue.toInt() : null),
      );
    }
    if (status == 503 && data is Map) {
      final code = data['code'] ?? data['error'];
      if (code == AiErrorCodes.unavailable) return aiUnavailableFailure;
    }
    return DioErrorMapper.map(
      e.copyWith(
        response: Response<dynamic>(
          requestOptions: response.requestOptions,
          statusCode: response.statusCode,
          headers: response.headers,
          data: data,
        ),
      ),
    );
  }

  static Future<Object?> _readErrorBody(ResponseBody body) async {
    final bytes = <int>[];
    try {
      await for (final chunk in body.stream) {
        bytes.addAll(chunk);
        if (bytes.length > _maxErrorBodyBytes) break;
      }
      return jsonDecode(utf8.decode(bytes, allowMalformed: true));
    } catch (_) {
      return null;
    }
  }
}
