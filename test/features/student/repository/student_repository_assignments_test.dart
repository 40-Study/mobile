import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/repository/student_repository_impl.dart';

class _StudentApi extends Mock implements StudentApiClient {}

class _CourseApi extends Mock implements CourseApiClient {}

class _AuthRepository extends Mock implements AuthRepository {}

class _LastAccessed extends Mock implements LastAccessedCourseStorage {}

class _QuizStorage extends Mock implements QuizResultStorage {}

final _options = RequestOptions(path: '/api/me/assignments');

HttpResponse<dynamic> _ok(Object? body) => HttpResponse<dynamic>(
  body,
  Response<dynamic>(requestOptions: _options, data: body, statusCode: 200),
);

// Shape thật của AssignmentListDTO (data là list, total ở top-level)
Map<String, dynamic> _page(List<Map<String, dynamic>> items, int total) => {
  'data': items,
  'total': total,
  'page': 1,
  'page_size': 100,
};

Map<String, dynamic> _item(String id, {Map<String, dynamic>? sub}) => {
  'id': id,
  'title': 'Bài $id',
  'type': 'homework',
  'description': 'Đề $id',
  'class_id': 'class-1',
  'end_time': '2026-12-01T23:59:00+07:00',
  'allow_late_submission': true,
  'my_submission': sub,
};

void main() {
  group('StudentRepositoryImpl getMyAssignments', () {
    late _StudentApi api;
    late StudentRepositoryImpl repo;

    setUp(() {
      api = _StudentApi();
      repo = StudentRepositoryImpl(
        studentApi: api,
        courseApi: _CourseApi(),
        authRepository: _AuthRepository(),
        lastAccessedStorage: _LastAccessed(),
        quizResultStorage: _QuizStorage(),
      );
    });

    test('should parse submission status submitted and graded', () async {
      when(() => api.getMyAssignments(page: 1, pageSize: 100)).thenAnswer(
        (_) async => _ok(
          _page([
            _item('a'),
            _item(
              'b',
              sub: {
                'id': 's1',
                'status': 'submitted',
                'score': null,
                'max_score': null,
                'submitted_at': '2026-11-29T23:40:17+07:00',
              },
            ),
            _item(
              'c',
              sub: {
                'id': 's2',
                'status': 'graded',
                'score': 9.5,
                'max_score': 10,
                'submitted_at': '2026-11-21T20:59:00+07:00',
              },
            ),
          ], 3),
        ),
      );

      final items = (await repo.getMyAssignments()).valueOrNull!;
      final now = DateTime.parse('2026-11-30T00:00:00+07:00');

      expect(items.map((a) => a.statusAt(now)), [
        StudentAssignmentStatus.todo,
        StudentAssignmentStatus.submitted,
        StudentAssignmentStatus.graded,
      ]);
      expect(items[1].submission!.submittedAt, isNotNull);
      expect(items[2].submission!.score, 9.5);
      expect(items[2].submission!.maxScore, 10);
      expect(items[0].description, 'Đề a');
      expect(items[0].allowLateSubmission, isTrue);
    });

    test('should load every page until total', () async {
      final first = List.generate(100, (i) => _item('p1-$i'));
      when(
        () => api.getMyAssignments(page: 1, pageSize: 100),
      ).thenAnswer((_) async => _ok(_page(first, 101)));
      when(
        () => api.getMyAssignments(page: 2, pageSize: 100),
      ).thenAnswer((_) async => _ok(_page([_item('p2-0')], 101)));

      final items = (await repo.getMyAssignments()).valueOrNull!;

      expect(items, hasLength(101));
      verify(() => api.getMyAssignments(page: 2, pageSize: 100)).called(1);
      verifyNever(() => api.getMyAssignments(page: 3, pageSize: 100));
    });

    test('should skip malformed items instead of failing', () async {
      when(() => api.getMyAssignments(page: 1, pageSize: 100)).thenAnswer(
        (_) async => _ok(
          _page([
            _item('ok'),
            {'id': '', 'title': 'no id'},
            {'title': 'missing id'},
          ], 3),
        ),
      );

      final items = (await repo.getMyAssignments()).valueOrNull!;

      expect(items.map((a) => a.id), ['ok']);
    });

    test('should map 401 to UnauthorizedFailure', () async {
      when(() => api.getMyAssignments(page: 1, pageSize: 100)).thenThrow(
        DioException(
          requestOptions: _options,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: _options,
            statusCode: 401,
            data: {'error': 'unauthorized'},
          ),
        ),
      );

      final result = await repo.getMyAssignments();

      expect(result.errorOrNull, isA<UnauthorizedFailure>());
    });
  });
}
