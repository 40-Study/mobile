import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository_impl.dart';

import '_teacher_api_mock.dart';

void main() {
  late MockTeacherApi api;
  late TeacherAssignmentTodoRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherAssignmentTodoRepositoryImpl(api);
  });

  group('TeacherAssignmentTodoRepositoryImpl', () {
    test('should return todo count on success', () async {
      api
          .whenGet('/teacher/assignments/todo/count')
          .thenAnswer(
            (_) async => {
              'data': {'badge_count': 3, 'overdue_missing': 2},
            },
          );
      final result = await repo.todoCount(scope: TeacherTodoScope.org);
      expect(result.valueOrNull?.badgeCount, 3);
      expect(result.valueOrNull?.overdue, 2);
      verify(
        () =>
            api.get('/teacher/assignments/todo/count', query: {'scope': 'org'}),
      ).called(1);
    });

    test('should return remind counts on success', () async {
      api
          .whenPost('/assignments/a1/reminders')
          .thenAnswer(
            (_) async => {
              'data': {
                'reminded': ['s1', 's2'],
                'skipped': ['s3'],
              },
            },
          );
      final result = await repo.remind('a1');
      expect(result.valueOrNull, (reminded: 2, skipped: 1));
    });

    test('should map dio error to ServerFailure', () async {
      api.whenPost().thenThrow(
        teacherDioError(409, {'code': 'GRADES_FINALIZED'}),
      );
      final result = await repo.finalizeGrades(
        'a1',
        mode: TeacherFinalizeMode.accepted,
        dryRun: false,
      );
      expect(
        result.errorOrNull,
        const ServerFailure(code: 'GRADES_FINALIZED', statusCode: 409),
      );
    });

    test('should map timeout to NetworkFailure', () async {
      api.whenGet().thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/x'),
          type: DioExceptionType.receiveTimeout,
        ),
      );
      final result = await repo.todo();
      expect(result.errorOrNull, const NetworkFailure.timeout());
    });

    test('should map format error to failure', () async {
      api.whenPost().thenThrow(
        TeacherFormatException(TeacherErrorCode.videoMismatch),
      );
      final result = await repo.regrade('a1');
      expect(
        result.errorOrNull,
        const ServerFailure(code: 'teacher.videoMismatch'),
      );
    });
  });
}
