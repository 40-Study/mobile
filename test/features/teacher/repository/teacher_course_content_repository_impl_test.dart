import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';

import '_teacher_api_mock.dart';

void main() {
  late MockTeacherApi api;
  late TeacherCourseContentRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(FormData());
    registerFallbackValue(CancelToken());
  });

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherCourseContentRepositoryImpl(api);
    api.whenPost().thenAnswer(
      (_) async => {
        'data': {'id': 'new'},
      },
    );
    when(
      () => api.put(any(), data: any<dynamic>(named: 'data')),
    ).thenAnswer((_) async => <String, dynamic>{});
    when(() => api.delete(any())).thenAnswer((_) async => <String, dynamic>{});
  });

  test('outline routes keep the legacy paths and reorder payload', () async {
    await repo.saveSection('c1', {'title': 'A'});
    await repo.saveSection('c1', {'title': 'B'}, sectionId: 's1');
    await repo.saveLesson('s1', {'title': 'L'});
    await repo.saveLesson('s1', {'title': 'L2'}, lessonId: 'l1');
    await repo.deleteSection('c1', 's1');
    await repo.deleteLesson('l1');
    await repo.reorderSections('c1', [
      {'id': 'b'},
      {'id': 'a'},
    ]);
    await repo.reorderLessons('s1', [
      {'id': 'x'},
    ]);
    verify(
      () => api.post('/courses/c1/sections/', data: {'title': 'A'}),
    ).called(1);
    verify(
      () => api.put('/courses/c1/sections/s1', data: {'title': 'B'}),
    ).called(1);
    verify(
      () => api.post('/sections/s1/lessons/', data: {'title': 'L'}),
    ).called(1);
    verify(() => api.put('/lessons/l1', data: {'title': 'L2'})).called(1);
    verify(() => api.delete('/courses/c1/sections/s1')).called(1);
    verify(() => api.delete('/lessons/l1')).called(1);
    verify(
      () => api.put(
        '/courses/c1/sections/reorder',
        data: {
          'items': [
            {'id': 'b', 'display_order': 0},
            {'id': 'a', 'display_order': 1},
          ],
        },
      ),
    ).called(1);
    verify(
      () => api.put(
        '/sections/s1/lessons/reorder',
        data: {
          'items': [
            {'id': 'x', 'display_order': 0},
          ],
        },
      ),
    ).called(1);
  });

  test('form saves return the raw BE body (pop value)', () async {
    final created = await repo.saveLessonContent('l1', {'type': 'article'});
    expect(created.valueOrNull, {
      'data': {'id': 'new'},
    });
    await repo.saveLessonContent('l1', {'title': 'x'}, contentId: 'k1');
    await repo.saveQuiz({'title': 'Q'}, quizId: 'q1');
    await repo.saveQuestion('q1', {'question_text': '?'});
    await repo.saveExercise({'title': 'E'});
    verify(
      () => api.post('/lessons/l1/contents/', data: {'type': 'article'}),
    ).called(1);
    verify(
      () => api.put('/lessons/l1/contents/k1', data: {'title': 'x'}),
    ).called(1);
    verify(() => api.put('/quizzes/q1', data: {'title': 'Q'})).called(1);
    verify(
      () => api.post('/quizzes/q1/questions/', data: {'question_text': '?'}),
    ).called(1);
    verify(() => api.post('/exercises/', data: {'title': 'E'})).called(1);
  });

  test('quiz manage: duplicate id, attempts, reorder ids', () async {
    expect((await repo.duplicateQuiz('q1')).valueOrNull, 'new');
    api
        .whenGet('/quizzes/q1/statistics')
        .thenAnswer(
          (_) async => {
            'data': {'total_attempts': 42},
          },
        );
    expect((await repo.quizAttempts('q1')).valueOrNull, 42);
    await repo.reorderQuestions('q1', ['b', 'a']);
    verify(
      () => api.put(
        '/quizzes/q1/questions/reorder',
        data: {
          'question_ids': ['b', 'a'],
        },
      ),
    ).called(1);
  });

  test('testcases: add, import, update only changes, delete', () async {
    await repo.addTestcase('e1', {'input': '1'});
    await repo.importTestcases('e1', [
      {'input': '1', 'expected_output': '2'},
    ]);
    await repo.updateTestcase('e1', 't1', {'is_hidden': true});
    await repo.deleteTestcase('e1', 't1');
    verify(
      () => api.post('/exercises/e1/testcases', data: {'input': '1'}),
    ).called(1);
    verify(
      () => api.post(
        '/exercises/e1/testcases/import',
        data: {
          'test_cases': [
            {'input': '1', 'expected_output': '2'},
          ],
        },
      ),
    ).called(1);
    verify(
      () => api.put('/exercises/e1/testcases/t1', data: {'is_hidden': true}),
    ).called(1);
    verify(() => api.delete('/exercises/e1/testcases/t1')).called(1);
  });

  test('exercise loads statement and testcases together', () async {
    api
        .whenGet('/exercises/e1')
        .thenAnswer(
          (_) async => {
            'data': {'id': 'e1', 'title': 'Tổng'},
          },
        );
    api
        .whenGet('/exercises/e1/testcases')
        .thenAnswer(
          (_) async => {
            'data': {
              'test_cases': [
                {'id': 't1'},
              ],
            },
          },
        );
    final data = (await repo.exercise('e1')).valueOrNull!;
    expect(data.exercise['title'], 'Tổng');
    expect(data.testcases.single['id'], 't1');
  });

  test('submissions read the nested envelope; total may be absent', () async {
    when(
      () => api.get('/exercises/e1/submissions', query: any(named: 'query')),
    ).thenAnswer(
      (_) async => {
        'message': 'ok',
        'data': {
          'data': [
            {'id': 's1'},
          ],
          'page': 2,
        },
      },
    );
    final page = (await repo.exerciseSubmissions(
      'e1',
      page: 2,
      pageSize: 20,
    )).valueOrNull!;
    expect(page.rows.single['id'], 's1');
    expect(page.total, isNull);
    verify(
      () => api.get(
        '/exercises/e1/submissions',
        query: {'page': 2, 'page_size': 20},
      ),
    ).called(1);
  });

  test('resources pick quiz or exercise route', () async {
    when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
      (_) async => {
        'data': {
          'quizzes': [
            {'id': 'q'},
          ],
          'total': 1,
        },
      },
    );
    await repo.resources('quiz', lessonId: 'l1', page: 2);
    await repo.resources('exercise', lessonId: 'l1');
    verify(
      () => api.get('/lessons/l1/quizzes', query: {'page': 2, 'page_size': 20}),
    ).called(1);
    verify(
      () => api.get('/exercises/', query: {'page': 1, 'page_size': 20}),
    ).called(1);
  });

  test(
    'upload forwards progress + cancel token to the multipart request',
    () async {
      final dir = await Directory.systemTemp.createTemp('attach');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/a.pdf')..writeAsBytesSync([1, 2, 3]);
      final token = CancelToken();
      final progress = <int>[];
      when(
        () => api.upload(
          any(),
          any(),
          onSendProgress: any(named: 'onSendProgress'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((call) async {
        (call.namedArguments[#onSendProgress] as ProgressCallback)(3, 3);
        return {
          'data': {'id': 'a1', 'file_name': 'a.pdf'},
        };
      });
      final result = await repo.uploadAttachment(
        'l1',
        path: file.path,
        fileName: 'a.pdf',
        onProgress: (sent, _) => progress.add(sent),
        cancelToken: token,
      );
      expect(result.valueOrNull?.id, 'a1');
      expect(progress, [3]);
      final captured = verify(
        () => api.upload(
          '/lessons/l1/attachments',
          captureAny(),
          onSendProgress: any(named: 'onSendProgress'),
          cancelToken: captureAny(named: 'cancelToken'),
        ),
      ).captured;
      expect((captured[0] as FormData).files.single.key, 'file');
      expect(identical(captured[1], token), isTrue);
    },
  );
}
