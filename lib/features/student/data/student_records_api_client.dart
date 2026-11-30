import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'student_records_api_client.g.dart';

@RestApi()
abstract class StudentRecordsApiClient {
  factory StudentRecordsApiClient(Dio dio, {String baseUrl}) =
      _StudentRecordsApiClient;

  @GET('/api/me/grades')
  Future<HttpResponse<dynamic>> getMyGrades();

  @GET('/api/me/grades/class/{classId}')
  Future<HttpResponse<dynamic>> getMyGradesByClass(
    @Path('classId') String classId,
  );

  @GET('/api/me/attendances')
  Future<HttpResponse<dynamic>> getMyAttendances({
    @Query('page') int page = 1,
    @Query('page_size') int pageSize = 20,
  });
}
