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

    test('should send page + attachments and parse actions on final event only', () async {
      final r = repo(
        (_) => _body(
          // Event giữa có actions (sai contract) → bỏ; chỉ lấy ở event cuối
          'data: {"chunk":"Xem bài 9","is_final":false,"actions":[{"kind":"open_course","target_id":"c0","label":"X"}]}\n\n'
          'data: {"chunk":"","is_final":true,"session_id":"s1","actions":['
          '{"kind":"open_lesson","target_id":"l9","label":"Mở bài học Vòng lặp while","href":"/learn/py/l9"},'
          '{"kind":"open_course","target_id":"c1","label":"Xem khoá học Python","href":"/courses/py"},'
          '{"kind":"message_teacher","target_id":"t1","label":"Gửi tin nhắn cho giảng viên Hà","href":"/messages","text":"Em chào cô","recipient_user_id":"t1"},'
          '{"kind":"message_child","target_id":"k1","label":"Gửi tin nhắn cho Bé","text":"Hi","recipient_user_id":"k1"},'
          '{"kind":"teleport","target_id":"x","label":"?"},'
          '{"kind":"message_teacher","target_id":"t2","label":"Thiếu text","recipient_user_id":"t2"}'
          ']}\n\n',
          200,
          headers: {
            'content-type': ['text/event-stream'],
          },
        ),
      );
      final result = await r.openChatStream(
        AiChatRequest(
          message: 'hi',
          page: AiChatPage.lesson('l9'),
          attachments: [
            for (var i = 0; i < 7; i++)
              AiChatAttachment(kind: 'lesson', id: 'l$i'),
          ],
        ),
      );
      final events = await result.valueOrNull!.events.toList();
      expect(events.first, const AiStreamChunk('Xem bài 9'));
      final done = events.last as AiStreamDone;
      expect(done.sessionId, 's1');
      expect(done.actions, const [
        AiChatAction(
          kind: AiChatActionKind.openLesson,
          targetId: 'l9',
          label: 'Mở bài học Vòng lặp while',
        ),
        AiChatAction(
          kind: AiChatActionKind.openCourse,
          targetId: 'c1',
          label: 'Xem khoá học Python',
        ),
        AiChatAction(
          kind: AiChatActionKind.messageTeacher,
          targetId: 't1',
          label: 'Gửi tin nhắn cho giảng viên Hà',
          text: 'Em chào cô',
          recipientUserId: 't1',
        ),
        // Kind phụ huynh giờ parse được; màn học viên lọc ở AiActionList
        AiChatAction(
          kind: AiChatActionKind.messageChild,
          targetId: 'k1',
          label: 'Gửi tin nhắn cho Bé',
          text: 'Hi',
          recipientUserId: 'k1',
        ),
      ]);
      final body = adapter.lastBody! as Map;
      expect(body['page'], {
        'kind': 'lesson',
        'id': 'l9',
        'path': '/lessons/l9',
      });
      // Backend nhận tối đa 5 đính kèm
      expect(body['attachments'], hasLength(aiChatMaxAttachments));
      expect((body['attachments'] as List).first, {
        'kind': 'lesson',
        'id': 'l0',
      });
    });

    test('should parse actions from chat reply', () async {
      final r = repo(
        (_) => _body(
          '{"message":"success","data":{"session_id":"s2","response":"Ok","tokens_used":3,'
          '"actions":[{"kind":"open_course","target_id":"c1","label":"Xem khoá học A"},'
          '{"kind":"open_course","target_id":"c1","label":"Trùng"}]}}',
          200,
          headers: {
            'content-type': ['application/json'],
          },
        ),
      );
      final reply = (await r.chat(
        const AiChatRequest(message: 'hi'),
      )).valueOrNull!;
      expect(reply.actions, const [
        AiChatAction(
          kind: AiChatActionKind.openCourse,
          targetId: 'c1',
          label: 'Xem khoá học A',
        ),
      ]);
      // Không có page/attachments thì không gửi field
      expect(adapter.lastBody, {'message': 'hi'});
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
