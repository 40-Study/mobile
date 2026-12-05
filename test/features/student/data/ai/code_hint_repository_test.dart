import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/code_hint_repository.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.status, this.body, {this.headers = const {}});

  final int status;
  final Object body;
  final Map<String, List<String>> headers;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        ...headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('CodeHintRepositoryImpl', () {
    late _Adapter adapter;

    CodeHintRepositoryImpl repo(
      int status,
      Object body, {
      Map<String, List<String>> headers = const {},
    }) {
      adapter = _Adapter(status, body, headers: headers);
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      return CodeHintRepositoryImpl(dio);
    }

    const request = CodeHintRequest(
      assignmentId: 'a1',
      language: 'python',
      sourceCode: 'print(1)',
      hintLevel: 2,
    );

    test('should post the contract body and parse hint', () async {
      final r = repo(200, {
        'message': 'success',
        'data': {
          'hint': 'Xem lại điều kiện ở dòng 4.',
          'error_category': 'wrong_answer',
          'hint_level': 2,
        },
      });

      final res = await r.codeHint(request);

      expect(adapter.last!.path, '/api/ai/code-hint');
      expect(adapter.last!.method, 'POST');
      // Không gửi khoá null: backend cần đúng một trong hai id
      expect(adapter.last!.data, {
        'assignment_id': 'a1',
        'language': 'python',
        'source_code': 'print(1)',
        'hint_level': 2,
      });
      expect(
        res.valueOrNull,
        const CodeHint(
          level: 2,
          hint: 'Xem lại điều kiện ở dòng 4.',
          category: CodeHintCategory.wrongAnswer,
        ),
      );
    });

    test('should send lesson content id and last submission', () async {
      final r = repo(200, {
        'data': {'hint': 'h', 'error_category': null, 'hint_level': 1},
      });

      await r.codeHint(
        const CodeHintRequest(
          lessonContentId: 'c1',
          language: 'cpp',
          sourceCode: 'int main(){}',
          lastSubmissionId: 's1',
          hintLevel: 1,
        ),
      );

      expect(adapter.last!.data, {
        'lesson_content_id': 'c1',
        'language': 'cpp',
        'source_code': 'int main(){}',
        'last_submission_id': 's1',
        'hint_level': 1,
      });
    });

    test('should keep error category when AI is unavailable', () async {
      final r = repo(503, {
        'message': 'AI tạm thời không khả dụng',
        'code': 'ai_unavailable',
        'error': 'ai_unavailable',
        'error_category': 'tle',
        'hint_level': 2,
      });

      final hint = (await r.codeHint(request)).valueOrNull!;

      expect(hint.available, isFalse);
      expect(hint.category, CodeHintCategory.timeLimit);
    });

    test('should map 429 to rate limited', () async {
      final r = repo(
        429,
        {'message': 'Too many requests'},
        headers: {
          'retry-after': ['42'],
        },
      );

      final failure = (await r.codeHint(request)).errorOrNull!;

      expect(aiErrorKindOf(failure), AiErrorKind.rateLimited);
      expect(aiRetryAfterSeconds(failure), 42);
    });

    test('should keep backend error code for locked lessons', () async {
      final r = repo(403, {
        'code': 'LESSON_LOCKED',
        'message': 'Bạn chưa được phép làm bài tập này.',
      });

      final failure = (await r.codeHint(request)).errorOrNull;

      expect(failure, isA<ServerFailure>());
      expect(failure!.code, 'LESSON_LOCKED');
    });
  });

  test('should parse every backend error category', () {
    expect(CodeHintCategory.parse('syntax'), CodeHintCategory.syntax);
    expect(CodeHintCategory.parse('runtime'), CodeHintCategory.runtime);
    expect(CodeHintCategory.parse('mle'), CodeHintCategory.memoryLimit);
    expect(CodeHintCategory.parse('tle'), CodeHintCategory.timeLimit);
    expect(
      CodeHintCategory.parse('wrong_answer'),
      CodeHintCategory.wrongAnswer,
    );
    expect(CodeHintCategory.parse(null), isNull);
  });
}
