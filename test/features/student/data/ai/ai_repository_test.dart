import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  RequestOptions? last;
  Object? lastBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    lastBody = options.data;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _body(
  String text,
  int status, {
  Map<String, List<String>> headers = const {},
}) {
  final bytes = utf8.encode(text);
  // Chia nhỏ từng 7 byte để giống mạng thật
  final chunks = <Uint8List>[
    for (var i = 0; i < bytes.length; i += 7)
      Uint8List.fromList(bytes.sublist(i, (i + 7).clamp(0, bytes.length))),
  ];
  return ResponseBody(Stream.fromIterable(chunks), status, headers: headers);
}

void main() {
  group('AiRepositoryImpl', () {
    late Dio dio;
    late _Adapter adapter;

    AiRepositoryImpl repo(ResponseBody Function(RequestOptions) handler) {
      adapter = _Adapter(handler);
      dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      return AiRepositoryImpl(dio);
    }

    test('should stream SSE events and expose session header', () async {
      final r = repo(
        (_) => _body(
          'data: {"chunk":"Chào bạn","is_final":false}\n\n'
          'data: {"chunk":"","is_final":true,"session_id":"s1"}\n\n',
          200,
          headers: {
            'content-type': ['text/event-stream; charset=utf-8'],
            'x-ai-session-id': ['s1'],
          },
        ),
      );
      final result = await r.openChatStream(
        const AiChatRequest(message: 'hi', sessionId: 'old', context: 'ctx'),
      );
      final stream = result.valueOrNull!;
      expect(stream.sessionId, 's1');
      expect(await stream.events.toList(), [
        const AiStreamChunk('Chào bạn'),
        const AiStreamDone('s1'),
      ]);
      expect(adapter.last!.path, '/api/ai/chat/stream');
      expect(adapter.last!.responseType, ResponseType.stream);
      expect(adapter.lastBody, {
        'message': 'hi',
        'session_id': 'old',
        'context': 'ctx',
      });
    });

    test(
      'should map 429 with Retry-After header from stream request',
      () async {
        final r = repo(
          (_) => _body(
            '{"error":"Bạn gửi quá nhanh","retry_after":30}',
            429,
            headers: {
              'content-type': ['application/json'],
              'retry-after': ['42'],
            },
          ),
        );
        final failure = (await r.openChatStream(
          const AiChatRequest(message: 'hi'),
        )).errorOrNull!;
        expect(aiErrorKindOf(failure), AiErrorKind.rateLimited);
        expect(aiRetryAfterSeconds(failure), 42);
      },
    );

    test('should fall back to retry_after body when header missing', () async {
      final r = repo(
        (_) => _body(
          '{"error":"x","retry_after":17}',
          429,
          headers: {
            'content-type': ['application/json'],
          },
        ),
      );
      final failure = (await r.chat(
        const AiChatRequest(message: 'hi'),
      )).errorOrNull!;
      expect(aiRetryAfterSeconds(failure), 17);
    });

    test('should map 503 ai_unavailable JSON on stream request', () async {
      final r = repo(
        (_) => _body(
          '{"message":"m","code":"ai_unavailable","error":"ai_unavailable"}',
          503,
          headers: {
            'content-type': ['application/json'],
          },
        ),
      );
      final failure = (await r.openChatStream(
        const AiChatRequest(message: 'hi'),
      )).errorOrNull!;
      expect(failure, aiUnavailableFailure);
    });

    test('should reject non-SSE 200 so caller can fall back', () async {
      final r = repo(
        (_) => _body(
          '<html></html>',
          200,
          headers: {
            'content-type': ['text/html'],
          },
        ),
      );
      final failure = (await r.openChatStream(
        const AiChatRequest(message: 'hi'),
      )).errorOrNull!;
      expect(failure, aiInvalidResponseFailure);
      expect(aiShouldFallback(failure), isTrue);
    });

    test('should parse chat reply and health', () async {
      final r = repo(
        (o) => o.path == '/api/ai/health'
            ? _body(
                '{"message":"success","data":{"healthy":false,"models_status":{}}}',
                200,
                headers: {
                  'content-type': ['application/json'],
                },
              )
            : _body(
                '{"message":"success","data":{"session_id":"s2","response":"Ok","tokens_used":3}}',
                200,
                headers: {
                  'content-type': ['application/json'],
                },
              ),
      );
      expect(
        (await r.chat(const AiChatRequest(message: 'hi'))).valueOrNull,
        const AiChatReply(response: 'Ok', sessionId: 's2'),
      );
      expect((await r.health()).valueOrNull, const AiHealth(healthy: false));
    });

    test('should map 400 validation to invalid request', () async {
      final r = repo(
        (_) => _body(
          '{"code":"ERR_VALIDATION","message":"m"}',
          400,
          headers: {
            'content-type': ['application/json'],
          },
        ),
      );
      final failure = (await r.chat(
        const AiChatRequest(message: 'hi'),
      )).errorOrNull!;
      expect(failure, isA<ServerFailure>());
      expect(aiErrorKindOf(failure), AiErrorKind.invalidRequest);
      expect(aiShouldFallback(failure), isFalse);
    });
  });
}
