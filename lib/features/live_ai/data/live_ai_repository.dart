import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/live_ai/data/live_ai_models.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_sse_parser.dart';

/// Hỏi đáp AI trong buổi live (`/api/study-assist/*`, phạm vi `session_id`).
/// Mobile chỉ dùng status, ask/stream (học viên) và document + context
/// (giáo viên chủ phòng); không làm chép lời, quiz bật lên hay báo cáo.
abstract interface class LiveAiRepository {
  /// POST `/status` — ngữ cảnh AI đang dùng + ý chính bài giảng.
  Future<ApiResult<LiveAiStatus>> status(String sessionId);

  /// POST `/ask/stream` — SSE giống `/ai/chat/stream`.
  Future<ApiResult<AiChatStream>> openAskStream({
    required String sessionId,
    required String question,
    String? chatSessionId,
    CancelToken? cancelToken,
  });

  /// POST `/document` (multipart) — lấy chữ từ tệp học liệu.
  Future<ApiResult<LiveAiDocument>> extractDocument({
    required String sessionId,
    required String fileName,
    required List<int> bytes,
  });

  /// POST `/context` với `append: true` để giữ lời giảng đã chép trên web,
  /// chỉ thay học liệu.
  Future<ApiResult<LiveAiContextInfo>> saveMaterials({
    required String sessionId,
    required String materials,
  });
}

LiveAiRepository? _instance;

/// Repository dùng Dio đã xác thực của app (không qua injectable để khỏi
/// sinh lại cấu hình DI chung).
LiveAiRepository liveAiRepository() =>
    _instance ??= LiveAiRepositoryImpl(diContainer<Dio>());

class LiveAiRepositoryImpl implements LiveAiRepository {
  LiveAiRepositoryImpl(this._dio);

  final Dio _dio;

  static const _base = '/api/study-assist';
  // Backend chờ model tối đa ~120s cho một lượt hỏi
  static const _streamTimeout = Duration(seconds: 130);
  static const _maxErrorBodyBytes = 16 * 1024;

  @override
  Future<ApiResult<LiveAiStatus>> status(String sessionId) => _guard(() async {
    final res = await _dio.post<dynamic>(
      '$_base/status',
      data: {'session_id': sessionId},
    );
    return LiveAiStatus.fromJson(_data(res.data));
  });

  @override
  Future<ApiResult<AiChatStream>> openAskStream({
    required String sessionId,
    required String question,
    String? chatSessionId,
    CancelToken? cancelToken,
  }) async {
    try {
      final res = await _dio.post<ResponseBody>(
        '$_base/ask/stream',
        data: {
          'session_id': sessionId,
          'question': question,
          if (chatSessionId != null && chatSessionId.isNotEmpty)
            'chat_session_id': chatSessionId,
        },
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

  @override
  Future<ApiResult<LiveAiDocument>> extractDocument({
    required String sessionId,
    required String fileName,
    required List<int> bytes,
  }) => _guard(() async {
    final form = FormData.fromMap({
      'session_id': sessionId,
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
    });
    final res = await _dio.post<dynamic>('$_base/document', data: form);
    final doc = LiveAiDocument.tryParse(_data(res.data));
    if (doc == null) throw const _InvalidResponse();
    return doc;
  }, fileUpload: true);

  @override
  Future<ApiResult<LiveAiContextInfo>> saveMaterials({
    required String sessionId,
    required String materials,
  }) => _guard(() async {
    final res = await _dio.post<dynamic>(
      '$_base/context',
      data: {'session_id': sessionId, 'materials': materials, 'append': true},
    );
    return LiveAiContextInfo.fromJson(_data(res.data));
  });

  Future<ApiResult<T>> _guard<T>(
    Future<T> Function() run, {
    bool fileUpload = false,
  }) async {
    try {
      return Result.success(await run());
    } on DioException catch (e) {
      final failure = await _mapDioError(e);
      // 400 của /document không có mã: tệp không đọc được chữ
      if (fileUpload &&
          failure is ServerFailure &&
          failure.statusCode == 400 &&
          failure.code == null) {
        return Result.failure(
          ServerFailure(
            statusCode: 400,
            code: LiveAiErrorCodes.fileUnreadable,
            message: failure.message,
          ),
        );
      }
      return Result.failure(failure);
    } catch (_) {
      return const Result.failure(aiInvalidResponseFailure);
    }
  }

  static Object? _data(Object? body) =>
      body is Map && body['data'] is Map ? body['data'] : body;

  /// Như AiRepositoryImpl: body lỗi của ResponseType.stream phải tự đọc.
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

class _InvalidResponse implements Exception {
  const _InvalidResponse();
}
