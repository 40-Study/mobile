import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/contests/contest_api_client.dart';
import 'package:study/features/student/data/contests/contest_draft_storage.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';
import 'package:study/features/student/data/contests/contest_repository_impl.dart';

import '../../fixtures/contest_fixture.dart';

/// Fake adapter: ghi lại request, trả response cố định hoặc lỗi mạng.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, this.body, {this.offline = false});

  final int status;
  final Object? body;
  final bool offline;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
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
  group('ContestRepositoryImpl', () {
    late _FakeAdapter adapter;
    late SharedPreferences prefs;
    var userId = 'user-1';

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      userId = 'user-1';
    });

    ContestRepositoryImpl build(
      int status,
      Object? body, {
      bool offline = false,
    }) {
      adapter = _FakeAdapter(status, body, offline: offline);
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      return ContestRepositoryImpl(
        ContestApiClient(dio),
        ContestDraftStorage(
          prefs,
          userId: () async => userId,
          clock: () => DateTime.utc(2026, 11, 30, 2),
        ),
      );
    }

    test('should list public contests by phase and parse page', () async {
      final repo = build(200, {
        'data': pageJson([
          contestSummaryJson(),
          {'id': 'broken'},
        ], totalPages: 3),
      });

      final result = await repo.list(ContestListTab.upcoming, page: 2);

      final uri = adapter.requests.single.uri;
      expect(uri.path, '/api/contests');
      expect(uri.queryParameters, {
        'phase': 'UPCOMING',
        'page': '2',
        'limit': '12',
      });
      final page = result.valueOrNull!;
      // Item lỗi format bị bỏ, không hỏng cả list
      expect(page.items, hasLength(1));
      expect(page.items.single.slug, contestSlug);
      expect(page.items.single.prizes.single.voucher!.name, 'Giảm 50%');
      expect(page.totalPages, 3);
      expect(page.hasMore, isTrue);
    });

    test('should call /contests/me without phase for mine tab', () async {
      final repo = build(200, {
        'data': pageJson([
          contestSummaryJson(
            participation: participationJson(status: 'SUBMITTED', score: 20),
          ),
        ]),
      });

      final page = (await repo.list(ContestListTab.mine)).valueOrNull!;

      expect(adapter.requests.single.uri.path, '/api/contests/me');
      expect(
        adapter.requests.single.uri.queryParameters.containsKey('phase'),
        isFalse,
      );
      final p = page.items.single.myParticipation!;
      expect(p.attemptStatus, ContestAttemptStatus.submitted);
      expect(p.score, 20);
    });

    test('should map detail viewer into participation and flags', () async {
      final repo = build(200, {
        'data': contestDetailJson(
          canJoin: false,
          blockReason: 'ALREADY_JOINED',
          participation: participationJson(status: 'IN_PROGRESS'),
        ),
      });

      final detail = (await repo.detail(contestSlug)).valueOrNull!;

      expect(adapter.requests.single.uri.path, '/api/contests/$contestSlug');
      expect(detail.canJoin, isFalse);
      expect(detail.joinBlockReason, 'ALREADY_JOINED');
      expect(
        detail.myParticipation!.attemptStatus,
        ContestAttemptStatus.inProgress,
      );
      expect(detail.certificateMinPercentage, 80);
      expect(detail.serverTime, DateTime.utc(2026, 11, 30, 2));
    });

    test('should not call API for empty slug', () async {
      final repo = build(200, {});

      final result = await repo.detail('  ');

      expect(adapter.requests, isEmpty);
      expect((result.errorOrNull! as ServerFailure).statusCode, 404);
    });

    test('should map 404 contest code', () async {
      final repo = build(404, {
        'message': 'Không tìm thấy cuộc thi',
        'code': 'CONTEST_NOT_FOUND',
      });

      final failure = (await repo.detail('x')).errorOrNull!;

      expect(failure, isA<ServerFailure>());
      expect(failure.code, 'CONTEST_NOT_FOUND');
    });

    test('should map 401 to UnauthorizedFailure', () async {
      final repo = build(401, {'message': 'Unauthorized'});

      final failure = (await repo.join(contestId)).errorOrNull;

      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.uri.path, '/api/contests/$contestId/join');
      expect(failure, isA<UnauthorizedFailure>());
    });

    test('should map offline to NetworkFailure', () async {
      final repo = build(200, null, offline: true);

      final failure = (await repo.start(contestId)).errorOrNull;

      expect(failure, isA<NetworkFailure>());
    });

    test('should start and sort questions/options by display_order', () async {
      final repo = build(200, {'data': startJson()});

      final session = (await repo.start(contestId)).valueOrNull!;

      expect(adapter.requests.single.method, 'POST');
      expect(
        adapter.requests.single.uri.path,
        '/api/contests/$contestId/start',
      );
      expect(session.attemptId, attemptId);
      expect(session.questions.map((q) => q.id), [q1, q2, q3]);
      expect(session.questions[1].options.map((o) => o.id), [o2a, o2b]);
      expect(session.questions[2].type, ContestQuestionType.fillBlank);
    });

    test('should submit only answered questions with correct body', () async {
      final repo = build(200, {
        'data': {
          'attempt_id': attemptId,
          'score': 20,
          'total_points': 30,
          'percentage': 66.67,
          'time_spent_seconds': 754,
          'submitted_at': '2026-11-30T02:12:00Z',
        },
      });
      final session = ContestSession.tryParse(startJson())!;

      final result = await repo.submit(
        contestId,
        attemptId: attemptId,
        questions: session.questions,
        answers: const {
          q1: ContestAnswerDraft(selected: [o1b]),
          q2: ContestAnswerDraft(),
          q3: ContestAnswerDraft(text: '  const '),
        },
      );

      final req = adapter.requests.single;
      expect(req.uri.path, '/api/contests/$contestId/submit');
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
      expect(result.valueOrNull!.score, 20);
      expect(result.valueOrNull!.totalPoints, 30);
    });

    test('should map 409 already submitted code on submit', () async {
      final repo = build(409, {
        'message': 'Bạn đã nộp bài',
        'code': 'CONTEST_ALREADY_SUBMITTED',
      });

      final failure = (await repo.submit(
        contestId,
        attemptId: attemptId,
        questions: const [],
        answers: const {},
      )).errorOrNull!;

      expect(failure.code, 'CONTEST_ALREADY_SUBMITTED');
    });

    test('should parse my-result with null questions before close', () async {
      final repo = build(200, {'data': myResultJson()});

      final result = (await repo.myResult(contestId)).valueOrNull!;

      expect(
        adapter.requests.single.uri.path,
        '/api/contests/$contestId/my-result',
      );
      expect(result.questions, isNull);
      expect(result.participation!.rank, isNull);
      expect(result.answersAvailableAt, DateTime.utc(2026, 11, 30, 5, 0, 30));
    });

    test('should parse my-result review when answers open', () async {
      final repo = build(200, {'data': myResultJson(answersOpen: true)});

      final result = (await repo.myResult(contestId)).valueOrNull!;

      final item = result.questions!.single;
      expect(item.isCorrect, isTrue);
      expect(item.correctIds, [o1a]);
      expect(result.participation!.award!.certificateNumber, 'CT-2026-0001');
      expect(result.participation!.award!.voucher!.code, 'WIN50');
    });

    test('should GET leaderboard page with finalized flag', () async {
      final repo = build(200, {'data': leaderboardJson()});

      final lb = (await repo.leaderboard(contestId, page: 2)).valueOrNull!;

      expect(
        adapter.requests.single.uri.path,
        '/api/contests/$contestId/leaderboard',
      );
      expect(adapter.requests.single.uri.queryParameters['page'], '2');
      expect(lb.finalized, isTrue);
      expect(lb.page.items.last.isMe, isTrue);
    });

    test('should map certificate 404 code', () async {
      final repo = build(404, {
        'message': 'Không có chứng nhận',
        'code': 'CONTEST_CERTIFICATE_NOT_FOUND',
      });

      final failure = (await repo.certificate(contestId)).errorOrNull!;

      expect(
        adapter.requests.single.uri.path,
        '/api/contests/$contestId/certificate',
      );
      expect(failure.code, 'CONTEST_CERTIFICATE_NOT_FOUND');
    });

    test('should return UnknownFailure on malformed payload', () async {
      final repo = build(200, {
        'data': {'attempt_id': attemptId},
      });

      final failure = (await repo.start(contestId)).errorOrNull;

      expect(failure, isA<UnknownFailure>());
    });

    test('should restore draft after repository is recreated', () async {
      await build(200, {}).saveDraft(attemptId, const {
        q1: ContestAnswerDraft(selected: [o1a]),
        q3: ContestAnswerDraft(text: 'const'),
        q2: ContestAnswerDraft(),
      }, deadline: DateTime.utc(2026, 11, 30, 2, 30));

      // Giả lập app bị kill: repository mới, cùng SharedPreferences
      final draft = await build(200, {}).loadDraft(attemptId);

      expect(draft[q1]!.selected, [o1a]);
      expect(draft[q3]!.text, 'const');
      expect(draft.containsKey(q2), isFalse);
    });

    test('should not expose draft to another user', () async {
      await build(200, {}).saveDraft(attemptId, const {
        q1: ContestAnswerDraft(selected: [o1a]),
      }, deadline: DateTime.utc(2026, 11, 30, 2, 30));

      userId = 'user-2';
      expect(await build(200, {}).loadDraft(attemptId), isEmpty);
      userId = 'user-1';
      expect(await build(200, {}).loadDraft(attemptId), isNotEmpty);
    });

    test('should clear draft and skip storage without user', () async {
      final repo = build(200, {});
      await repo.saveDraft(attemptId, const {
        q1: ContestAnswerDraft(selected: [o1a]),
      }, deadline: DateTime.utc(2026, 11, 30, 2, 30));
      await repo.clearDraft(attemptId);
      expect(await repo.loadDraft(attemptId), isEmpty);
      expect(prefs.getKeys(), isEmpty);

      userId = '';
      await repo.saveDraft(attemptId, const {
        q1: ContestAnswerDraft(selected: [o1a]),
      });
      expect(prefs.getKeys(), isEmpty);
    });

    test('should prune drafts past deadline retention', () async {
      final repo = build(200, {});
      await repo.saveDraft('old', const {
        q1: ContestAnswerDraft(selected: [o1a]),
      }, deadline: DateTime.utc(2026, 11, 28));
      await repo.saveDraft(attemptId, const {
        q1: ContestAnswerDraft(selected: [o1a]),
      }, deadline: DateTime.utc(2026, 11, 30, 2, 30));

      await repo.loadDraft(attemptId);

      expect(prefs.getKeys(), hasLength(1));
      expect(prefs.getKeys().single, endsWith(attemptId));
      await ContestDraftStorage.clearAll(prefs);
      expect(prefs.getKeys(), isEmpty);
    });
  });
}
