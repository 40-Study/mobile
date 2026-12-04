import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'student_absence_api_client.g.dart';

/// Học viên tự xin phép vắng (active_role STUDENT/ORG_STUDENT, khác → 403
/// NOT_STUDENT). Danh sách gồm cả đơn phụ huynh gửi cho mình.
@RestApi()
abstract class StudentAbsenceApiClient {
  factory StudentAbsenceApiClient(Dio dio, {String baseUrl}) =
      _StudentAbsenceApiClient;

  @GET('/api/student/absence-requests/preview')
  Future<HttpResponse<dynamic>> previewAbsenceRequest(
    @Query('session_id') String sessionId,
  );

  @POST('/api/student/absence-requests')
  Future<HttpResponse<dynamic>> createAbsenceRequest(
    @Body() Map<String, dynamic> body,
  );

  @GET('/api/student/absence-requests')
  Future<HttpResponse<dynamic>> getAbsenceRequests({
    @Query('page') int page = 1,
    @Query('page_size') int pageSize = 20,
    @Query('status') String? status,
  });

  @POST('/api/student/absence-requests/{requestId}/cancel')
  Future<HttpResponse<dynamic>> cancelAbsenceRequest(
    @Path('requestId') String requestId,
  );
}
