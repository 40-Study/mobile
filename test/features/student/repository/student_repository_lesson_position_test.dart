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

class _CourseApi extends Mock implements CourseApiClient {}

class _StudentApi extends Mock implements StudentApiClient {}

class _Auth extends Mock implements AuthRepository {}

class _LastAccessed extends Mock implements LastAccessedCourseStorage {}

class _QuizStorage extends Mock implements QuizResultStorage {}

void main() {
  group('StudentRepositoryImpl.saveLessonPosition', () {
    late _CourseApi courseApi;
    late StudentRepositoryImpl repo;

    setUp(() {
      courseApi = _CourseApi();
      repo = StudentRepositoryImpl(
        studentApi: _StudentApi(),
        courseApi: courseApi,
        authRepository: _Auth(),
        lastAccessedStorage: _LastAccessed(),
        quizResultStorage: _QuizStorage(),
      );
    });

    test('should PUT position without status', () async {
      when(() => courseApi.updateLessonProgress(any(), any())).thenAnswer(
        (_) async => HttpResponse<dynamic>({
          'data': <String, dynamic>{},
        }, Response(requestOptions: RequestOptions(), statusCode: 200)),
      );

      final result = await repo.saveLessonPosition(
        'l1',
        positionSeconds: 372,
        durationSeconds: 845,
      );

      expect(result.isSuccess, isTrue);
      final body =
          verify(
                () => courseApi.updateLessonProgress('l1', captureAny()),
              ).captured.single
              as Map<String, dynamic>;
      // Không gửi status/progress_percentage để không đè trạng thái bài
      expect(body, {'position_seconds': 372, 'duration_seconds': 845});
    });

    test('should return failure when request fails', () async {
      when(() => courseApi.updateLessonProgress(any(), any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionError,
        ),
      );

      final result = await repo.saveLessonPosition('l1', positionSeconds: 5);

      expect(result.isFailure, isTrue);
    });
  });
}
