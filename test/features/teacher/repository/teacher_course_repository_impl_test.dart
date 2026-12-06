import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/repository/teacher_course_repository_impl.dart';

import '_teacher_api_mock.dart';

void main() {
  late MockTeacherApi api;
  late TeacherCourseRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherCourseRepositoryImpl(api);
  });

  test('myCourses sends filters + page and reads courses/total', () async {
    api
        .whenGet('/courses/mine')
        .thenAnswer(
          (_) async => {
            'data': {
              'courses': [
                {'id': 'c1'},
              ],
              'total': 41,
            },
          },
        );
    final page = (await repo.myCourses(
      status: 'draft',
      keyword: 'py',
      page: 3,
    )).valueOrNull!;
    expect(page.items.single['id'], 'c1');
    expect(page.total, 41);
    verify(
      () => api.get(
        '/courses/mine',
        query: {'status': 'draft', 'keyword': 'py', 'page': 3, 'page_size': 20},
      ),
    ).called(1);
  });

  test(
    'saveCourse posts when new and puts when editing, returns raw',
    () async {
      api
          .whenPost('/courses/')
          .thenAnswer(
            (_) async => {
              'data': {'id': 'n'},
            },
          );
      when(
        () => api.put('/courses/c1', data: any<dynamic>(named: 'data')),
      ).thenAnswer((_) async => {'message': 'ok'});
      expect((await repo.saveCourse({'title': 'A'})).valueOrNull, {
        'data': {'id': 'n'},
      });
      expect(
        (await repo.saveCourse({'title': 'B'}, courseId: 'c1')).valueOrNull,
        {'message': 'ok'},
      );
      verify(() => api.post('/courses/', data: {'title': 'A'})).called(1);
      verify(() => api.put('/courses/c1', data: {'title': 'B'})).called(1);
    },
  );

  test('enrollments read every page before filtering', () async {
    when(
      () => api.get('/courses/c1/enrollments', query: any(named: 'query')),
    ).thenAnswer((call) async {
      final page = (call.namedArguments[#query] as Map)['page'] as int;
      return {
        'data': {
          'enrollments': [
            for (var i = 0; i < (page == 1 ? 100 : 3); i++) {'id': '$page-$i'},
          ],
          'total': 103,
        },
      };
    });
    final rows = (await repo.enrollments('c1')).valueOrNull!;
    expect(rows, hasLength(103));
  });

  test('reviews expose totals and rating counts', () async {
    when(
      () => api.get('/courses/c1/reviews', query: any(named: 'query')),
    ).thenAnswer(
      (_) async => {
        'data': [
          {'id': 'r1', 'rating': 5},
        ],
        'total': 1,
        'average_rating': 4.5,
        'rating_counts': {'5': 1},
      },
    );
    final reviews = (await repo.reviews('c1')).valueOrNull!;
    expect(reviews.rows.single['id'], 'r1');
    expect(reviews.total, 1);
    expect(reviews.average, 4.5);
    expect(reviews.ratingCounts['5'], 1);
  });

  test('errors become failures', () async {
    api
        .whenGet('/courses/c1')
        .thenThrow(teacherDioError(403, {'code': 'FORBIDDEN', 'error': 'no'}));
    final failure = (await repo.course('c1')).errorOrNull;
    expect(failure, isA<ServerFailure>());
    expect((failure! as ServerFailure).statusCode, 403);
  });
}
