import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/features/student/data/submissions/code_draft_storage.dart';
import 'package:study/features/student/data/submissions/code_submission_api_client.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository_impl.dart';

class _Api extends Mock implements CodeSubmissionApiClient {}

HttpResponse<dynamic> _res(Object? body) => HttpResponse(
  body,
  Response(requestOptions: RequestOptions(), statusCode: 200, data: body),
);

void main() {
  late _Api api;
  late CodeSubmissionRepositoryImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    api = _Api();
    repo = CodeSubmissionRepositoryImpl(
      api,
      CodeDraftStorage(
        await SharedPreferences.getInstance(),
        userId: () async => 'u1',
      ),
    );
  });

  // Mẫu `ExerciseSubmissionListDTO` trong envelope lồng (exercise_handler.go)
  Map<String, Object?> body({int total = 2, int page = 1}) => {
    'message': 'Submissions retrieved successfully',
    'data': {
      'data': [
        {
          'id': 's2',
          'exercise_id': 'e1',
          'user_id': 'u1',
          'language': 'python',
          'code': 'print(2)',
          'verdict': 'wrong_answer',
          'test_cases_passed': 7,
          'total_test_cases': 10,
          'execution_time_ms': 48,
          'memory_used_kb': 12288,
          'created_at': '2026-12-05T13:30:00Z',
        },
        {
          'id': 's1',
          'exercise_id': 'e1',
          'user_id': 'u1',
          'language': 'python',
          'code': 'x',
          'verdict': 'compilation_error',
          'test_cases_passed': 0,
          'total_test_cases': 10,
          'error_message': 'SyntaxError',
          'created_at': '2026-12-05T13:12:00Z',
        },
      ],
      'total': total,
      'page': page,
      'page_size': 20,
    },
  };

  test('should read the nested envelope and compute score and pass', () async {
    when(
      () => api.myExerciseSubmissions('e1', page: 1, pageSize: 20),
    ).thenAnswer((_) async => _res(body(total: 25)));

    final res = await repo.lessonHistory('e1', passPercentage: 70);
    final page = res.valueOrNull!;

    expect(page.total, 25);
    expect(page.hasMore, isTrue);
    expect(page.items.map((r) => r.id), ['s2', 's1']);
    final first = page.items.first;
    expect(first.verdict, CodeVerdict.wrongAnswer);
    expect(first.score, 70);
    expect(first.isPassed, isTrue);
    expect(first.timeMs, 48);
    expect(first.memoryKb, 12288);
    expect(first.code, 'print(2)');
    final second = page.items.last;
    expect(second.score, 0);
    expect(second.isPassed, isFalse);
    expect(second.errorMessage, 'SyntaxError');
  });

  test('should request the given page and stop at the last one', () async {
    when(
      () => api.myExerciseSubmissions('e1', page: 2, pageSize: 20),
    ).thenAnswer((_) async => _res(body(total: 22, page: 2)));

    final page = (await repo.lessonHistory('e1', page: 2)).valueOrNull!;

    expect(page.page, 2);
    expect(page.hasMore, isFalse);
    // Không biết ngưỡng đạt → không đoán
    expect(page.items.first.isPassed, isNull);
  });

  test('should fail on a flat list body', () async {
    when(
      () => api.myExerciseSubmissions('e1', page: 1, pageSize: 20),
    ).thenAnswer(
      (_) async => _res({
        'data': [
          {'id': 's1'},
        ],
      }),
    );

    final res = await repo.lessonHistory('e1');

    expect(res.errorOrNull, isNotNull);
  });

  test('should read pass_percentage of the lesson exercise', () {
    final ex = LessonCodeExercise.tryParse({
      'exercise': {
        'title': 'T',
        'pass_percentage': 80,
        'language': ['python'],
      },
    });
    expect(ex!.problem.passPercentage, 80);
  });
}
