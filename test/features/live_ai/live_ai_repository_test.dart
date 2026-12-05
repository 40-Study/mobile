import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/live_ai/data/live_ai_models.dart';
import 'package:study/features/live_ai/data/live_ai_repository.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

const _json = {
  'content-type': ['application/json'],
};

ResponseBody _body(
  String text,
  int status, {
  Map<String, List<String>> headers = _json,
}) => ResponseBody.fromString(text, status, headers: headers);

void main() {
  late _Adapter adapter;

  LiveAiRepositoryImpl repo(ResponseBody Function(RequestOptions) handler) {
    adapter = _Adapter(handler);
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    return LiveAiRepositoryImpl(dio);
  }

  group('LiveAiRepositoryImpl', () {
    test('should parse status context and pool summary', () async {
      final r = repo(
        (_) => _body(
          jsonEncode({
            'data': {
              'pool': {
                'is_teachable': true,
                'summary': ['Vòng lặp lồng', ' ', 'break / continue'],
                'questions': <dynamic>[],
              },
              'ticket': null,
              'lesson_id': '',
              'context': {
                'segment_count': 18,
                'has_materials': true,
                'last_end': 1450.4,
              },
            },
          }),
          200,
        ),
      );
      final result = await r.status('live-1');
      expect(adapter.last!.path, '/api/study-assist/status');
      expect(adapter.last!.method, 'POST');
      expect(adapter.last!.data, {'session_id': 'live-1'});
      final status = result.valueOrNull!;
      expect(status.summary, ['Vòng lặp lồng', 'break / continue']);
      expect(
        status.context,
        const LiveAiContextInfo(
          segmentCount: 18,
          hasMaterials: true,
          lastEnd: 1450.4,
        ),
      );
      expect(liveAiTimestamp(status.context.lastEnd), '24:10');
    });

    test('should treat null pool and context as empty', () async {
      final r = repo(
        (_) => _body(
          '{"data":{"pool":null,"ticket":null,"context":{"segment_count":0,'
          '"has_materials":false,"last_end":0}}}',
          200,
        ),
      );
      final status = (await r.status('live-1')).valueOrNull!;
      expect(status.summary, isEmpty);
      expect(status.context.isEmpty, isTrue);
    });

    test('should stream ask answer with session_id scope', () async {
      final r = repo(
        (_) => _body(
          'data: {"chunk":"break thoát vòng trong","is_final":false}\n\n'
          'data: {"chunk":"","is_final":true,"session_id":"c1"}\n\n',
          200,
          headers: {
            'content-type': ['text/event-stream; charset=utf-8'],
            'x-ai-session-id': ['c1'],
          },
        ),
      );
      final result = await r.openAskStream(
        sessionId: 'live-1',
        question: 'break thoát vòng nào?',
        chatSessionId: 'c1',
      );
      final stream = result.valueOrNull!;
      expect(stream.sessionId, 'c1');
      expect(await stream.events.toList(), [
        const AiStreamChunk('break thoát vòng trong'),
        const AiStreamDone('c1'),
      ]);
      expect(adapter.last!.path, '/api/study-assist/ask/stream');
      expect(adapter.last!.data, {
        'session_id': 'live-1',
        'question': 'break thoát vòng nào?',
        'chat_session_id': 'c1',
      });
    });

    test('should map 429 and 503 before the stream opens', () async {
      final limited = repo(
        (_) => _body(
          '{"message":"quá nhanh"}',
          429,
          headers: {
            ..._json,
            'retry-after': ['30'],
          },
        ),
      );
      final f429 = (await limited.openAskStream(
        sessionId: 'live-1',
        question: 'hi',
      )).errorOrNull!;
      expect(aiErrorKindOf(f429), AiErrorKind.rateLimited);
      expect(aiRetryAfterSeconds(f429), 30);

      final down = repo(
        (_) => _body('{"code":"ai_unavailable","error":"ai_unavailable"}', 503),
      );
      final f503 = (await down.openAskStream(
        sessionId: 'live-1',
        question: 'hi',
      )).errorOrNull!;
      expect(f503, aiUnavailableFailure);
    });

    test('should upload document as multipart with session_id', () async {
      final r = repo(
        (_) => _body(
          '{"data":{"name":"Chuong5.pdf","text":"Vòng lặp lồng"}}',
          200,
        ),
      );
      final result = await r.extractDocument(
        sessionId: 'live-1',
        fileName: 'Chuong5.pdf',
        bytes: utf8.encode('%PDF'),
      );
      expect(
        result.valueOrNull,
        const LiveAiDocument(name: 'Chuong5.pdf', text: 'Vòng lặp lồng'),
      );
      expect(adapter.last!.path, '/api/study-assist/document');
      final form = adapter.last!.data as FormData;
      expect(form.fields.single.key, 'session_id');
      expect(form.fields.single.value, 'live-1');
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.filename, 'Chuong5.pdf');
    });

    test('should map unreadable document 400 to its own code', () async {
      final r = repo(
        (_) => _body('{"message":"Không đọc được tài liệu."}', 400),
      );
      final failure = (await r.extractDocument(
        sessionId: 'live-1',
        fileName: 'scan.pdf',
        bytes: const [1, 2, 3],
      )).errorOrNull!;
      expect(failure, isA<ServerFailure>());
      expect((failure as ServerFailure).code, LiveAiErrorCodes.fileUnreadable);
    });

    test('should save materials with append so transcript is kept', () async {
      final r = repo(
        (_) => _body(
          '{"data":{"segment_count":3,"has_materials":true,"last_end":61}}',
          200,
        ),
      );
      final info = (await r.saveMaterials(
        sessionId: 'live-1',
        materials: 'Dàn ý',
      )).valueOrNull!;
      expect(adapter.last!.path, '/api/study-assist/context');
      expect(adapter.last!.data, {
        'session_id': 'live-1',
        'materials': 'Dàn ý',
        'append': true,
      });
      expect(info.segmentCount, 3);
      expect(info.hasMaterials, isTrue);
    });

    test('should keep host-only code from 403', () async {
      final r = repo(
        (_) => _body('{"code":"STUDY_TEACHER_ONLY","message":"x"}', 403),
      );
      final failure = (await r.saveMaterials(
        sessionId: 'live-1',
        materials: 'a',
      )).errorOrNull!;
      expect((failure as ServerFailure).code, LiveAiErrorCodes.teacherOnly);
    });
  });

  test('liveAiTimestamp should format like backend', () {
    expect(liveAiTimestamp(0), '00:00');
    expect(liveAiTimestamp(65.9), '01:05');
    expect(liveAiTimestamp(3725), '1:02:05');
    expect(liveAiTimestamp(double.nan), '00:00');
  });
}
