import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/submissions/code_draft_storage.dart';
import 'package:study/features/student/data/submissions/code_submission_api_client.dart';
import 'package:study/features/student/data/submissions/code_submission_errors.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:study/features/student/data/submissions/code_submission_repository_impl.dart';

class _Api extends Mock implements CodeSubmissionApiClient {}

HttpResponse<dynamic> _res(Object? body, {int status = 200}) => HttpResponse(
  body,
  Response(requestOptions: RequestOptions(), statusCode: status, data: body),
);

void main() {
  group('CodeSubmissionRepositoryImpl', () {
    late _Api api;
    late CodeSubmissionRepositoryImpl repo;
    late SharedPreferences prefs;
    var ids = 0;

    setUpAll(() {
      registerFallbackValue(<String, dynamic>{});
      registerFallbackValue(Options());
    });

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      api = _Api();
      ids = 0;
      repo = CodeSubmissionRepositoryImpl(
        api,
        CodeDraftStorage(prefs, userId: () async => 'u1'),
        newId: () => 'req-${++ids}',
      );
    });

    test(
      'should run each lesson sample with its own request id and stdin',
      () async {
        when(() => api.runLesson('l1', 'e1', any())).thenAnswer((inv) async {
          final body = inv.positionalArguments[2] as Map<String, dynamic>;
          final out = body['stdin'] == 'a' ? '1' : '9';
          return _res({
            'data': {
              'status': 'ACCEPTED',
              'tests': [
                {
                  'number': 1,
                  'hidden': false,
                  'status': 'ACCEPTED',
                  'output': out,
                },
              ],
            },
          });
        });
        final res = await repo.runSamples(
          const LessonCodeTarget(lessonId: 'l1', exerciseId: 'e1'),
          language: 'python',
          code: 'print()',
          samples: const [
            CodeSample(input: 'a', expected: '1'),
            CodeSample(input: 'b', expected: '2'),
          ],
        );
        final outs = res.valueOrNull!.outputs;
        expect(outs.map((o) => o.verdict), [
          CodeVerdict.accepted,
          CodeVerdict.wrongAnswer,
        ]);
        final bodies = verify(
          () => api.runLesson('l1', 'e1', captureAny()),
        ).captured.cast<Map<String, dynamic>>();
        expect(bodies.map((b) => b['request_id']), ['req-1', 'req-2']);
      },
    );

    test('should stop running samples after a compilation error', () async {
      when(() => api.contestRun('c1', any())).thenAnswer(
        (_) async => _res({
          'data': {
            'status': 'COMPILATION_ERROR',
            'tests': [
              {
                'number': 1,
                'hidden': false,
                'status': 'COMPILATION_ERROR',
                'error': 'boom',
              },
            ],
          },
        }),
      );
      final res = await repo.runSamples(
        const ContestCodeTarget(contestId: 'c1', problemId: 'p1'),
        language: 'cpp',
        code: 'x',
        samples: const [
          CodeSample(input: '1', expected: '1'),
          CodeSample(input: '2', expected: '2'),
        ],
      );
      expect(
        res.valueOrNull!.outputs.single.verdict,
        CodeVerdict.compilationError,
      );
      final body =
          verify(() => api.contestRun('c1', captureAny())).captured.single
              as Map<String, dynamic>;
      expect(body['problem_id'], 'p1');
    });

    test(
      'should submit assignment with backend field names and parse pending',
      () async {
        when(
          () => api.submitAssignment(any(), options: any(named: 'options')),
        ).thenAnswer(
          (_) async => _res({
            'message': 'Submission created, processing...',
            'data': {
              'id': 's1',
              'language': 'python',
              'verdict': 'pending',
              'score': 0,
            },
          }, status: 201),
        );
        final res = await repo.submit(
          const AssignmentCodeTarget('a1'),
          language: 'python',
          code: 'print(1)',
          requestId: 'r',
        );
        expect(res.valueOrNull!.verdict, CodeVerdict.pending);
        final body =
            verify(
                  () => api.submitAssignment(
                    captureAny(),
                    options: any(named: 'options'),
                  ),
                ).captured.single
                as Map<String, dynamic>;
        expect(body, {
          'assignment_id': 'a1',
          'language': 'python',
          'code': 'print(1)',
        });
      },
    );

    test('should map Dio error to ServerFailure with backend code', () async {
      when(
        () =>
            api.submitLesson('l1', 'e1', any(), options: any(named: 'options')),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(),
            statusCode: 409,
            data: {'code': 'JUDGE_BUSY', 'message': 'busy'},
          ),
        ),
      );
      final res = await repo.submit(
        const LessonCodeTarget(lessonId: 'l1', exerciseId: 'e1'),
        language: 'python',
        code: 'x',
        requestId: 'r',
      );
      final f = res.errorOrNull;
      expect(f, isA<ServerFailure>());
      expect(f!.code, 'JUDGE_BUSY');
    });

    test('should keep finished samples and retry_after on 429', () async {
      var calls = 0;
      when(() => api.contestRun('c1', any())).thenAnswer((_) async {
        if (++calls == 1) {
          return _res({
            'data': {
              'status': 'ACCEPTED',
              'tests': [
                {
                  'number': 1,
                  'hidden': false,
                  'status': 'ACCEPTED',
                  'output': '1',
                },
              ],
            },
          });
        }
        throw DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(),
            statusCode: 429,
            data: {'error': 'Too many requests', 'retry_after': 42},
          ),
        );
      });
      final res = await repo.runSamples(
        const ContestCodeTarget(contestId: 'c1', problemId: 'p1'),
        language: 'python',
        code: 'x',
        samples: const [
          CodeSample(input: 'a', expected: '1'),
          CodeSample(input: 'b', expected: '2'),
          CodeSample(input: 'c', expected: '3'),
        ],
      );
      final run = res.valueOrNull!;
      expect(run.outputs.single.verdict, CodeVerdict.accepted);
      expect(codeErrorOf(run.stoppedBy!), CodeErrorKind.rateLimited);
      expect(codeRetryAfter(run.stoppedBy!), 42);
      expect(calls, 2);
    });

    test('should send submit with a long receive timeout', () async {
      when(
        () => api.contestSubmit('c1', any(), options: any(named: 'options')),
      ).thenAnswer(
        (_) async => _res({
          'data': {'status': 'ACCEPTED', 'score': 100, 'max_score': 100},
        }),
      );
      await repo.submit(
        const ContestCodeTarget(contestId: 'c1', problemId: 'p1'),
        language: 'python',
        code: 'x',
        requestId: 'r1',
      );
      final options =
          verify(
                () => api.contestSubmit(
                  'c1',
                  any(),
                  options: captureAny(named: 'options'),
                ),
              ).captured.single
              as Options;
      expect(options.receiveTimeout, codeSubmitReceiveTimeout);
      expect(codeSubmitReceiveTimeout.inSeconds, greaterThan(90));
    });

    test('should keep drafts per user and target', () async {
      const target = AssignmentCodeTarget('a1');
      await repo.saveDraft(target, 'cpp', 'int main(){}');
      expect((await repo.loadDraft(target))!.code, 'int main(){}');
      final other = CodeSubmissionRepositoryImpl(
        api,
        CodeDraftStorage(prefs, userId: () async => 'u2'),
      );
      expect(await other.loadDraft(target), isNull);
    });
  });
}
