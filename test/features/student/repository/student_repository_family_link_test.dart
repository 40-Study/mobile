import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/repository/student_repository_impl.dart';

class _StudentApi extends Mock implements StudentApiClient {}

class _CourseApi extends Mock implements CourseApiClient {}

class _Auth extends Mock implements AuthRepository {}

class _LastAccessed extends Mock implements LastAccessedCourseStorage {}

class _QuizStorage extends Mock implements QuizResultStorage {}

HttpResponse<dynamic> _ok(Object? body) => HttpResponse<dynamic>(
  body,
  Response<dynamic>(requestOptions: RequestOptions(), data: body, statusCode: 200),
);

DioException _http(int status, Map<String, dynamic> body) => DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.badResponse,
  response: Response<dynamic>(
    requestOptions: RequestOptions(),
    statusCode: status,
    data: body,
  ),
);

void main() {
  group('StudentRepositoryImpl family link', () {
    late _StudentApi api;
    late StudentRepositoryImpl repo;

    setUp(() {
      api = _StudentApi();
      repo = StudentRepositoryImpl(
        studentApi: api,
        courseApi: _CourseApi(),
        authRepository: _Auth(),
        lastAccessedStorage: _LastAccessed(),
        quizResultStorage: _QuizStorage(),
      );
      when(() => api.respondLinkRequest(any(), any()))
          .thenAnswer((_) async => _ok({'message': 'ok'}));
    });

    test('respondLinkRequest should send action=accept per backend DTO', () async {
      final result = await repo.respondLinkRequest('r1', accept: true);

      expect(result.isSuccess, isTrue);
      verify(() => api.respondLinkRequest('r1', {'action': 'accept'})).called(1);
    });

    test('respondLinkRequest should send action=reject when declining', () async {
      await repo.respondLinkRequest('r1', accept: false);

      verify(() => api.respondLinkRequest('r1', {'action': 'reject'})).called(1);
    });

    test('respondLinkRequest should keep backend code on 409', () async {
      when(() => api.respondLinkRequest(any(), any())).thenThrow(
        _http(409, {'message': 'Yêu cầu này đã được xử lý trước đó.', 'code': 'LINK_REQUEST_NOT_PENDING'}),
      );

      final result = await repo.respondLinkRequest('r1', accept: true);

      final failure = result.errorOrNull! as ServerFailure;
      expect(failure.code, FamilyLinkErrorCode.requestNotPending);
      expect(failure.message, 'Yêu cầu này đã được xử lý trước đó.');
    });

    test('getIncomingLinkRequests should return empty list when data is null', () async {
      when(() => api.getIncomingLinkRequests())
          .thenAnswer((_) async => _ok({'message': 'success', 'data': null}));

      final result = await repo.getIncomingLinkRequests();

      expect(result.valueOrNull, isEmpty);
    });

    test('getLinkedParents should parse flattened LinkedParentDto', () async {
      when(() => api.getLinkedParents()).thenAnswer(
        (_) async => _ok({
          'data': [
            {'id': 'p1', 'username': 'me', 'email': 'me@x.vn', 'relationship': 'guardian'},
          ],
        }),
      );

      final result = await repo.getLinkedParents();

      expect(result.valueOrNull!.single.relationship, 'guardian');
    });
  });
}
