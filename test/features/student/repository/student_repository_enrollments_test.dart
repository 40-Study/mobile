import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/repository/student_repository_impl.dart';

class _StudentApi extends Mock implements StudentApiClient {}

class _CourseApi extends Mock implements CourseApiClient {}

class _AuthRepository extends Mock implements AuthRepository {}

class _LastAccessed extends Mock implements LastAccessedCourseStorage {}

class _QuizStorage extends Mock implements QuizResultStorage {}

final _options = RequestOptions(path: '/api/enrollments');

HttpResponse<dynamic> _ok(Object? body) => HttpResponse<dynamic>(
  body,
  Response<dynamic>(requestOptions: _options, data: body, statusCode: 200),
);

// Shape thật EnrollmentListResponseDTO trong envelope data
HttpResponse<dynamic> _page(int from, int count, int total) => _ok({
  'data': {
    'enrollments': [
      for (var i = from; i < from + count; i++)
        {
          'id': 'e$i',
          'course_id': 'c$i',
          'course_title': 'Khoá $i',
          'pending_assignments': [
            {'id': 'a$i', 'title': 'Bài $i'},
          ],
        },
    ],
    'total': total,
    'page_size': 100,
  },
});

void main() {
  group('StudentRepositoryImpl enrollments', () {
    late _CourseApi courseApi;
    late StudentRepositoryImpl repo;

    setUp(() {
      courseApi = _CourseApi();
      repo = StudentRepositoryImpl(
        studentApi: _StudentApi(),
        courseApi: courseApi,
        authRepository: _AuthRepository(),
        lastAccessedStorage: _LastAccessed(),
        quizResultStorage: _QuizStorage(),
      );
      when(
        () => courseApi.getMyEnrollments(page: 1, pageSize: 100),
      ).thenAnswer((_) async => _page(0, 100, 130));
      when(
        () => courseApi.getMyEnrollments(page: 2, pageSize: 100),
      ).thenAnswer((_) async => _page(100, 30, 130));
    });

    test('active enrollments should include every page', () async {
      final result = await repo.getActiveEnrollments();
      expect(result.valueOrNull?.length, 130);
      verifyNever(() => courseApi.getMyEnrollments(page: 3, pageSize: 100));
    });

    test('should stop and dedupe when BE ignores page', () async {
      // Không total + mọi trang trả cùng 100 dòng
      HttpResponse<dynamic> same() => _ok({
        'data': {
          'enrollments': [
            for (var i = 0; i < 100; i++)
              {'id': 'e$i', 'course_id': 'c$i', 'course_title': 'Khoá $i'},
          ],
        },
      });
      when(
        () => courseApi.getMyEnrollments(page: 1, pageSize: 100),
      ).thenAnswer((_) async => same());
      when(
        () => courseApi.getMyEnrollments(page: 2, pageSize: 100),
      ).thenAnswer((_) async => same());
      final result = await repo.getActiveEnrollments();
      expect(result.valueOrNull?.length, 100);
      verifyNever(() => courseApi.getMyEnrollments(page: 3, pageSize: 100));
    });

    test('pending assignments should come from every page', () async {
      final result = await repo.getPendingAssignments();
      expect(result.valueOrNull?.length, 130);
      expect(result.valueOrNull?.last.id, 'a129');
    });
  });
}
