import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/teacher/data/teacher_api.dart';

class MockTeacherApi extends Mock implements TeacherApi {}

DioException teacherDioError(int status, Object? body) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

extension MockTeacherApiStubs on MockTeacherApi {
  When<Future<dynamic>> whenGet([String? path]) =>
      when(() => get(path ?? any<String>(), query: any(named: 'query')));

  When<Future<dynamic>> whenPost([String? path]) => when(
    () => post(path ?? any<String>(), data: any<dynamic>(named: 'data')),
  );
}
