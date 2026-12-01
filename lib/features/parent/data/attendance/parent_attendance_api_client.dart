import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'parent_attendance_api_client.g.dart';

/// Điểm danh của con (phía phụ huynh).
@RestApi()
abstract class ParentAttendanceApiClient {
  factory ParentAttendanceApiClient(Dio dio, {String baseUrl}) =
      _ParentAttendanceApiClient;

  /// Records phân trang; `stats` tính trên toàn bộ buổi của con.
  @GET('/api/parent/children/{childId}/attendance')
  Future<HttpResponse<dynamic>> getAttendance(
    @Path('childId') String childId, {
    @Query('page') int page = 1,
    @Query('page_size') int pageSize = 20,
  });
}
