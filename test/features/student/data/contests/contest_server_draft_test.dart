import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/features/student/data/contests/contest_api_client.dart';
import 'package:study/features/student/data/contests/contest_draft_storage.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository_impl.dart';

import '../../fixtures/contest_fixture.dart';

/// Ghi lại request + body, trả status/body cố định.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.status, this.body);

  final int status;
  final Object? body;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Adapter adapter;

  Future<ContestRepositoryImpl> build(int status, Object? body) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    adapter = _Adapter(status, body);
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    return ContestRepositoryImpl(
      ContestApiClient(dio),
      ContestDraftStorage(prefs, userId: () async => 'user-1'),
    );
  }

  group('saved_answers from POST /start', () {
    test('should parse saved answers keyed by question id', () {
      final session = ContestSession.tryParse({
        ...startJson(),
        'saved_answers': [
          {
            'question_id': q2,
            'selected_answer_ids': [o2a, o2b],
          },
          {'question_id': q3, 'text_answer': 'const'},
          // Hỏng/không trả lời → bỏ qua, không hỏng cả session
          {
            'selected_answer_ids': <String>[o1a],
          },
          {'question_id': q1},
          'broken',
        ],
      })!;

      expect(session.savedAnswers, {
        q2: const ContestAnswerDraft(selected: [o2a, o2b]),
        q3: const ContestAnswerDraft(text: 'const'),
      });
    });

    test('should default to empty map when saved_answers missing', () {
      expect(ContestSession.tryParse(startJson())!.savedAnswers, isEmpty);
    });
  });

  group('saveServerDraft', () {
    test('should PUT /draft with attempt_id and answered questions', () async {
      final repo = await build(200, {
        'message': 'Draft saved',
        'data': {
          'attempt_id': attemptId,
          'saved_at': '2026-11-30T02:05:00Z',
          'answer_count': 2,
        },
      });
      final session = ContestSession.tryParse(startJson())!;

      final result = await repo.saveServerDraft(
        contestId,
        attemptId: attemptId,
        questions: session.questions,
        answers: {
          q1: const ContestAnswerDraft(selected: [o1b]),
          q2: const ContestAnswerDraft(),
          q3: const ContestAnswerDraft(text: ' const '),
        },
      );

      expect(result.isSuccess, isTrue);
      final req = adapter.requests.single;
      expect(req.method, 'PUT');
      expect(req.uri.path, '/api/contests/$contestId/draft');
      expect(req.data, {
        'attempt_id': attemptId,
        'answers': [
          {
            'question_id': q1,
            'selected_answer_ids': [o1b],
          },
          {'question_id': q3, 'text_answer': 'const'},
        ],
      });
    });

    test('should map CONTEST_* error code into failure', () async {
      final repo = await build(409, {
        'code': 'CONTEST_ALREADY_SUBMITTED',
        'message': 'Đã nộp',
      });

      final result = await repo.saveServerDraft(
        contestId,
        attemptId: attemptId,
        questions: const [],
        answers: const {},
      );

      expect(result.errorOrNull?.code, 'CONTEST_ALREADY_SUBMITTED');
    });
  });
}
