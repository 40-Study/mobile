import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'session_checkin_api_client.g.dart';

/// Học viên tự điểm danh buổi học (ScheduleHandler.StudentCheckIn/Out).
@RestApi()
abstract class SessionCheckInApiClient {
  factory SessionCheckInApiClient(Dio dio, {String baseUrl}) =
      _SessionCheckInApiClient;

  @POST('/api/sessions/{sessionId}/check-in')
  Future<HttpResponse<dynamic>> checkIn(@Path('sessionId') String sessionId);

  @POST('/api/sessions/{sessionId}/check-out')
  Future<HttpResponse<dynamic>> checkOut(@Path('sessionId') String sessionId);

  /// Lịch sử điểm danh của chính mình (mới nhất trước)
  @GET('/api/me/attendances')
  Future<HttpResponse<dynamic>> getMyAttendances({
    @Query('page') int page = 1,
    @Query('page_size') int pageSize = 50,
  });
}
