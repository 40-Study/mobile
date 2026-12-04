import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/profile_model.dart';
import 'package:study/features/auth/data/models/role_model.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/student/data/models/quiz_attempt_draft.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/data/models/quiz_submit_result.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/repository/student_repository_impl.dart';

class _CourseApi extends Mock implements CourseApiClient {}

class _AuthRepository extends Mock implements AuthRepository {}

class _AuthStorage extends Mock implements AuthStorage {}

class _LastAccessed extends Mock implements LastAccessedCourseStorage {}

/// Fake HTTP: map path → JSON body; path không có → lỗi kết nối.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  final Map<String, Object> routes;
  final List<Uri> requests = [];
  final List<Object?> bodies = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    bodies.add(options.data);
    var body = await routes[options.uri.path];
    if (body == null) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    // `(status, body)` → trả lỗi HTTP
    var status = 200;
    if (body case (final int code, final Object payload)) {
      status = code;
      body = payload;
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

Map<String, dynamic> _attempt(
  String id, {
  String? mode = 'official',
  bool passed = true,
  String? completedAt = '2026-11-20T08:00:00Z',
  num percentage = 80,
}) => {
  'id': id,
  'quiz_id': 'quiz-1',
  'user_id': 'user-a',
  if (mode != null) 'mode': mode,
  'percentage': percentage,
  'is_passed': passed,
  'started_at': '2026-11-20T07:50:00Z',
  if (completedAt != null) 'completed_at': completedAt,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  group('StudentRepositoryImpl quiz progress', () {
    late _AuthRepository auth;
    late _AuthStorage authStorage;
    late String session;
    late _FakeAdapter adapter;
    late QuizResultStorage storage;
    late StudentRepositoryImpl repo;
    var currentUser = 'user-a';
    var currentProfile = 'profile-a';
    var currentRole = 'role-a';
    var authenticated = true;

    StudentRepositoryImpl build(Map<String, Object> routes) {
      adapter = _FakeAdapter(routes);
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      return StudentRepositoryImpl(
        studentApi: StudentApiClient(dio, baseUrl: 'https://api.test'),
        courseApi: _CourseApi(),
        authRepository: auth,
        lastAccessedStorage: _LastAccessed(),
        quizResultStorage: storage,
        quizAuthStorage: authStorage,
      );
    }

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      currentUser = 'user-a';
      currentProfile = 'profile-a';
      currentRole = 'role-a';
      authenticated = true;
      session = 'test-session-a';
      authStorage = _AuthStorage();
      when(
        () => authStorage.getRefreshToken(),
      ).thenAnswer((_) async => session);
      when(() => authStorage.hasToken()).thenAnswer((_) async => authenticated);
      auth = _AuthRepository();
      when(
        () => auth.getSavedRole(),
      ).thenAnswer((_) async => RoleModel(id: currentRole, name: 'STUDENT'));
      when(
        () => auth.getSavedProfile(),
      ).thenAnswer((_) async => ProfileModel(id: currentProfile));
      when(
        () => auth.getSavedUser(),
      ).thenAnswer((_) async => UserModel(id: currentUser));
      storage = QuizResultStorage();
    });

    test('should load every quiz of the lesson via the lesson route', () async {
      final quizzes = List.generate(
        25,
        (i) => {'id': 'quiz-$i', 'title': 'Quiz $i'},
      );
      repo = build({
        '/api/lessons/lesson-1/quizzes': {'data': quizzes},
      });

      final result = await repo.getQuizzesByLesson('lesson-1');

      expect(result.when(success: (q) => q.length, failure: (_) => -1), 25);
      expect(adapter.requests.single.path, '/api/lessons/lesson-1/quizzes');
    });

    test('should report empty history as not completed', () async {
      repo = build({
        '/api/quizzes/quiz-1/attempts': {'data': <Object>[]},
      });

      final result = await repo.getQuizProgress('quiz-1');
      final progress = (result as Success<QuizProgress, Failure>).value;

      expect(progress.isVerified, isTrue);
      expect(progress.hasSubmitted, isFalse);
      expect(progress.isCompleted, isFalse);
      verifyNever(() => authStorage.getRefreshToken());
      verify(() => authStorage.hasToken()).called(1);
    });

    test('should count only submitted official passed attempts', () async {
      repo = build({
        '/api/quizzes/quiz-1/attempts': {
          'data': [
            // Server trả created_at DESC
            _attempt('practice-pass', mode: 'practice'),
            _attempt('official-fail', passed: false, percentage: 40),
            _attempt('in-progress', completedAt: null),
          ],
        },
      });

      final progress =
          (await repo.getQuizProgress('quiz-1')
                  as Success<QuizProgress, Failure>)
              .value;

      expect(
        progress.attempts.map((a) => a.id),
        containsAll(['practice-pass', 'official-fail']),
      );
      expect(progress.attempts.any((a) => a.id == 'in-progress'), isFalse);
      expect(progress.isCompleted, isFalse);
    });

    test('should mark completed when an official attempt passed', () async {
      repo = build({
        '/api/quizzes/quiz-1/attempts': {
          'data': [
            _attempt(
              'latest-fail',
              passed: false,
              completedAt: '2026-11-22T08:00:00Z',
            ),
            _attempt('older-pass', completedAt: '2026-11-21T08:00:00Z'),
            // Thiếu mode → mặc định official như cột DB
            _attempt(
              'no-mode',
              mode: null,
              passed: false,
              completedAt: '2026-11-19T08:00:00Z',
            ),
          ],
        },
      });

      final progress =
          (await repo.getQuizProgress('quiz-1')
                  as Success<QuizProgress, Failure>)
              .value;

      expect(progress.isCompleted, isTrue);
      expect(progress.displayAttempt?.id, 'older-pass');
      expect(progress.attempts.first.id, 'latest-fail');
      expect(progress.attempts.last.mode, QuizAttemptMode.official);
    });

    test(
      'should return failure on network error and never mark cache verified',
      () async {
        repo = build({
          '/api/quizzes/quiz-1/attempts': {
            'data': [_attempt('pass')],
          },
        });
        await repo.getQuizProgress('quiz-1');

        // Mất mạng: route không còn
        adapter.routes.clear();
        final result = await repo.getQuizProgress('quiz-1');
        final cached = await repo.getCachedQuizProgress('quiz-1');

        expect(result, isA<FailureResult<QuizProgress, Failure>>());
        expect(cached?.hasSubmitted, isTrue);
        expect(cached?.isVerified, isFalse);
        expect(cached?.isCompleted, isFalse);
      },
    );

    test(
      'should not show user A cached result to user B on the same device',
      () async {
        repo = build({
          '/api/quizzes/quiz-1/attempts': {
            'data': [_attempt('a-pass')],
          },
        });
        await repo.getQuizProgress('quiz-1');

        currentUser = 'user-b';
        expect(await repo.getCachedQuizProgress('quiz-1'), isNull);

        adapter.routes['/api/quizzes/quiz-1/attempts'] = {'data': <Object>[]};
        final bResult = await repo.getQuizProgress('quiz-1');
        expect(
          (bResult as Success<QuizProgress, Failure>).value.isCompleted,
          isFalse,
        );
      },
    );

    for (final change in ['user', 'profile', 'role', 'logout', 'refresh']) {
      test('should accept token rotation and reject identity changes '
          '(change=$change)', () async {
        final response = Completer<Object>();
        repo = build({'/api/quizzes/quiz-1/attempts': response.future});
        final request = repo.getQuizProgress('quiz-1');
        while (adapter.requests.isEmpty) {
          await Future<void>.delayed(Duration.zero);
        }

        session = 'test-session-b';
        if (change == 'user') currentUser = 'user-b';
        if (change == 'profile') currentProfile = 'profile-b';
        if (change == 'role') currentRole = 'role-b';
        if (change == 'logout') {
          authenticated = false;
          currentUser = '';
        }
        response.complete({
          'data': [_attempt('a-pass')],
        });

        if (change == 'refresh') {
          expect(await request, isA<Success<QuizProgress, Failure>>());
          expect(await storage.getProgress('user-a', 'quiz-1'), isNotNull);
          return;
        }
        expect(
          await request,
          isA<FailureResult<QuizProgress, Failure>>().having(
            (r) => r.error,
            'error',
            isA<UnauthorizedFailure>(),
          ),
        );
        expect(await storage.getProgress('user-a', 'quiz-1'), isNull);
        expect(await storage.getProgress('user-b', 'quiz-1'), isNull);
      });
    }

    for (final changeUser in [false, true]) {
      test(
        'should preserve server submit receipt across refresh/session change ($changeUser)',
        () async {
          final response = Completer<Object>();
          repo = build({'/api/quizzes/quiz-1/submit': response.future});
          final request = repo.submitQuiz('quiz-1', 'attempt-1', []);
          while (adapter.requests.isEmpty) {
            await Future<void>.delayed(Duration.zero);
          }
          session = 'rotated';
          if (changeUser) currentUser = 'user-b';
          response.complete({
            'data': {'percentage': 80},
          });
          expect(
            await request,
            isA<Success<QuizSubmitResult, Failure>>().having(
              (r) => r.value.percentage,
              'score',
              80,
            ),
          );
          expect(await storage.getProgress('user-a', 'quiz-1'), isNull);
          expect(await storage.getProgress('user-b', 'quiz-1'), isNull);
        },
      );
    }

    test('should pick the newest submitted attempt for review', () async {
      repo = build({
        '/api/quizzes/quiz-1/attempts': {
          'data': [
            _attempt('in-progress', completedAt: null),
            _attempt('newest', completedAt: '2026-11-22T08:00:00Z'),
            _attempt('oldest', completedAt: '2026-11-01T08:00:00Z'),
          ],
        },
        '/api/quizzes/quiz-1/questions': {'data': <Object>[]},
        '/api/quizzes/quiz-1/attempts/newest': {
          'data': {'answers': <Object>[]},
        },
      });

      final result = await repo.getQuizReviewDetails('quiz-1');

      expect(result, isA<Success<dynamic, Failure>>());
      verify(() => authStorage.hasToken()).called(1);
      verifyNever(() => authStorage.getRefreshToken());
      expect(
        adapter.requests.map((u) => u.path),
        contains('/api/quizzes/quiz-1/attempts/newest'),
      );
    });

    test('should mark review items hidden when answers_hidden', () async {
      repo = build({
        '/api/quizzes/quiz-1/questions': {
          'data': [
            {
              'id': 'q1',
              'question_text': 'Câu 1',
              'answers': [
                {'id': 'a1'},
              ],
            },
          ],
        },
        // Shape backend QuizAttemptAnswerDTO.MarshalJSON khi ẩn đáp án
        '/api/quizzes/quiz-1/attempts/att-1': {
          'data': {
            'answers_hidden': true,
            'answers': [
              {
                'question_id': 'q1',
                'selected_answer_ids': ['a1'],
                'correct_answer_ids': null,
                'explanation': null,
                'is_correct': null,
                'points_earned': null,
              },
            ],
          },
        },
      });

      final items = (await repo.getQuizReviewDetails(
        'quiz-1',
        attemptId: 'att-1',
      )).valueOrNull!;

      expect(items.single.answersHidden, isTrue);
      expect(items.single.isCorrect, isFalse);
      expect(items.single.isSkipped, isFalse);
      expect(items.single.correctAnswerIds, isEmpty);
    });

    group('resume draft', () {
      final startRoute = {
        'data': {
          'attempt_id': 'att-1',
          'time_limit_minutes': 15,
          'questions': [
            {
              'id': 'q1',
              'answers': [
                {'id': 'a1'},
              ],
            },
          ],
        },
      };
      final questionsRoute = {
        'data': [
          {
            'id': 'q1',
            'answers': [
              {'id': 'a1'},
            ],
          },
        ],
      };

      test('should return null when no attempt is remembered', () async {
        repo = build({});

        final result = await repo.resumeQuiz('quiz-1');

        expect(result.valueOrNull, isNull);
        expect(result.isSuccess, isTrue);
        expect(adapter.requests, isEmpty);
      });

      test('should resume started attempt with saved answers', () async {
        repo = build({
          '/api/quizzes/quiz-1/start': startRoute,
          '/api/attempts/att-1/progress': {
            'data': {
              'id': 'att-1',
              'started_at': '2026-12-01T08:00:00Z',
              'saved_answers': [
                {
                  'question_id': 'q1',
                  'selected_answer_ids': ['a1'],
                },
              ],
            },
          },
          '/api/quizzes/quiz-1/questions': questionsRoute,
        });
        await repo.startQuiz('quiz-1');

        final data = (await repo.resumeQuiz('quiz-1')).valueOrNull!;

        expect(data.attemptId, 'att-1');
        expect(data.timeLimitMinutes, 15);
        expect(data.questions.single.id, 'q1');
        expect(data.startedAt, DateTime.utc(2026, 12, 1, 8));
        expect(data.savedAnswers, const [
          QuizSavedAnswer(questionId: 'q1', selectedAnswerIds: ['a1']),
        ]);
      });

      test('startQuiz should treat missing time_limit as unlimited', () async {
        // Backend omitempty time_limit_minutes khi quiz không giới hạn
        repo = build({
          '/api/quizzes/quiz-1/start': {
            'data': {'attempt_id': 'att-1', 'questions': <Object>[]},
          },
        });

        final data = (await repo.startQuiz('quiz-1')).valueOrNull!;

        expect(data.timeLimitMinutes, 0);
      });

      test('startQuiz should map ERR_QUIZ_MAX_ATTEMPTS code', () async {
        // Backend mới: mã ổn định, câu chữ message đổi được
        repo = build({
          '/api/quizzes/quiz-1/start': (
            400,
            {
              'code': 'ERR_QUIZ_MAX_ATTEMPTS',
              'message': 'Bạn đã dùng hết số lần làm bài kiểm tra này.',
            },
          ),
        });

        final failure = (await repo.startQuiz('quiz-1')).errorOrNull;

        expect(failure, isA<ServerFailure>());
        expect((failure! as ServerFailure).code, 'QUIZ_MAX_ATTEMPTS');
      });

      test('startQuiz should keep legacy max attempts message', () async {
        repo = build({
          '/api/quizzes/quiz-1/start': (400, {'error': 'max attempts reached'}),
        });

        final failure = (await repo.startQuiz('quiz-1')).errorOrNull;

        expect((failure! as ServerFailure).code, 'QUIZ_MAX_ATTEMPTS');
      });

      test('should forget attempt once it was submitted', () async {
        repo = build({
          '/api/quizzes/quiz-1/start': startRoute,
          '/api/attempts/att-1/progress': {
            'data': {
              'id': 'att-1',
              'completed_at': '2026-12-01T08:10:00Z',
              'saved_answers': <Object>[],
            },
          },
        });
        await repo.startQuiz('quiz-1');

        expect((await repo.resumeQuiz('quiz-1')).valueOrNull, isNull);
        adapter.requests.clear();
        // Đã quên → lần sau không gọi progress nữa
        expect((await repo.resumeQuiz('quiz-1')).valueOrNull, isNull);
        expect(adapter.requests, isEmpty);
      });

      test('should keep remembered attempt when progress fails 500', () async {
        repo = build({
          '/api/quizzes/quiz-1/start': startRoute,
          '/api/attempts/att-1/progress': (500, {'error': 'boom'}),
        });
        await repo.startQuiz('quiz-1');

        final first = await repo.resumeQuiz('quiz-1');

        expect(first.errorOrNull, isA<ServerFailure>());
        expect(
          await storage.getActiveAttempt('user-a', 'quiz-1'),
          const QuizActiveAttempt(attemptId: 'att-1', timeLimitMinutes: 15),
        );
      });

      test('should not resume when progress has no started_at', () async {
        repo = build({
          '/api/quizzes/quiz-1/start': startRoute,
          '/api/attempts/att-1/progress': {
            'data': {'id': 'att-1', 'saved_answers': <Object>[]},
          },
          '/api/quizzes/quiz-1/questions': questionsRoute,
        });
        await repo.startQuiz('quiz-1');

        final result = await repo.resumeQuiz('quiz-1');

        expect(result.isSuccess, isTrue);
        expect(result.valueOrNull, isNull);
        expect(await storage.getActiveAttempt('user-a', 'quiz-1'), isNull);
      });

      test('should surface contest lock and forget the attempt', () async {
        repo = build({
          '/api/quizzes/quiz-1/start': startRoute,
          '/api/attempts/att-1/progress': (
            403,
            {
              'code': 'QUIZ_LOCKED_BY_CONTEST',
              'message': 'Quiz đang được dùng cho một cuộc thi',
            },
          ),
        });
        await repo.startQuiz('quiz-1');

        final failure = (await repo.resumeQuiz('quiz-1')).errorOrNull;

        expect(failure, isA<ServerFailure>());
        expect((failure! as ServerFailure).code, quizLockedByContestCode);
        expect((await repo.resumeQuiz('quiz-1')).valueOrNull, isNull);
      });

      test('should forget remembered attempt after submit', () async {
        repo = build({
          '/api/quizzes/quiz-1/start': startRoute,
          '/api/quizzes/quiz-1/submit': {
            'data': {'percentage': 100},
          },
        });
        await repo.startQuiz('quiz-1');
        await repo.submitQuiz('quiz-1', 'att-1', const []);
        adapter.requests.clear();

        expect((await repo.resumeQuiz('quiz-1')).valueOrNull, isNull);
        expect(adapter.requests, isEmpty);
      });

      test('should post draft answer to save-answer route', () async {
        repo = build({
          '/api/attempts/att-1/save-answer': {'message': 'ok'},
        });

        final result = await repo.saveQuizAnswer(
          'att-1',
          const QuizSavedAnswer(questionId: 'q1', selectedAnswerIds: ['a1']),
        );

        expect(result.isSuccess, isTrue);
        expect(adapter.requests.single.path, '/api/attempts/att-1/save-answer');
        expect(adapter.bodies.single, {
          'question_id': 'q1',
          'selected_answer_ids': ['a1'],
        });
      });
    });
  });

  group('QuizResultStorage', () {
    test('should drop legacy results that have no verifiable owner', () async {
      SharedPreferences.setMockInitialValues({
        'quiz_result_quiz-1': '{"score":100}',
        'quiz_attempts_v2_user-a_quiz-1': '{"score":100}',
        'quiz_result_user-a_quiz-1': '{"score":100}',
      });
      final storage = QuizResultStorage();

      expect(await storage.getProgress('user-a', 'quiz-1'), isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), isEmpty);
    });

    test(
      'should ignore an entry whose stored owner differs from the key',
      () async {
        FlutterSecureStorage.setMockInitialValues({
          'quiz_attempts_v3_user-a_quiz-1': jsonEncode({
            'user_id': 'user-a',
            'attempts': [_attempt('valid')],
          }),
          'quiz_attempts_v3_user-b_quiz-1': jsonEncode({
            'user_id': 'user-a',
            'attempts': [_attempt('a-pass')],
          }),
        });

        final storage = QuizResultStorage();
        expect(
          (await storage.getProgress('user-a', 'quiz-1'))?.attempts.single.id,
          'valid',
        );
        expect(await storage.getProgress('user-b', 'quiz-1'), isNull);
      },
    );

    test(
      'should wipe every cached result on clear and preserve other keys',
      () async {
        FlutterSecureStorage.setMockInitialValues({
          'auth_access_token': 'unrelated',
        });
        final storage = QuizResultStorage();
        SharedPreferences.setMockInitialValues({});
        await storage.saveProgress(
          'user-a',
          QuizProgress.fromAttempts('quiz-1', [
            _attempt('a'),
          ], isVerified: true),
        );

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getKeys(), isEmpty);
        expect(await storage.getProgress('user-a', 'quiz-1'), isNotNull);

        await storage.clear();

        expect(await storage.getProgress('user-a', 'quiz-1'), isNull);
        expect(
          await const FlutterSecureStorage().read(key: 'auth_access_token'),
          'unrelated',
        );
      },
    );
  });
}
