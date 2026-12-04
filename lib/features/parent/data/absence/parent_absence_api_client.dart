import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'parent_absence_api_client.g.dart';

/// Xin phép vắng cho con (phía phụ huynh).
@RestApi()
abstract class ParentAbsenceApiClient {
  factory ParentAbsenceApiClient(Dio dio, {String baseUrl}) =
      _ParentAbsenceApiClient;

  @GET('/api/parent/children/{childId}/absence-requests')
  Future<HttpResponse<dynamic>> getAbsenceRequests(
    @Path('childId') String childId, {
    @Query('page') int page = 1,
    @Query('page_size') int pageSize = 20,
    @Query('status') String? status,
  });

  /// Thống kê vắng nếu gửi đơn cho buổi [sessionId] (cảnh báo nghỉ nhiều).
  @GET('/api/parent/children/{childId}/absence-requests/preview')
  Future<HttpResponse<dynamic>> previewAbsenceRequest(
    @Path('childId') String childId,
    @Query('session_id') String sessionId,
  );

  @POST('/api/parent/children/{childId}/absence-requests')
  Future<HttpResponse<dynamic>> createAbsenceRequest(
    @Path('childId') String childId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/parent/children/{childId}/absence-requests/{requestId}/cancel')
  Future<HttpResponse<dynamic>> cancelAbsenceRequest(
    @Path('childId') String childId,
    @Path('requestId') String requestId,
  );

  /// Lấy `upcoming_sessions` để chọn buổi xin phép (không có API riêng).
  @GET('/api/parent/children/{childId}/schedule')
  Future<HttpResponse<dynamic>> getSchedule(
    @Path('childId') String childId, {
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });

  /// Tuần hiện tại: thêm buổi vừa diễn ra trong tuần (giống web).
  @GET('/api/parent/children/{childId}/timetable')
  Future<HttpResponse<dynamic>> getTimetable(@Path('childId') String childId);

  /// Mọi buổi của lớp (kể cả đã qua) để khớp bản ghi điểm danh cũ.
  @GET('/api/parent/children/{childId}/classes/{classId}')
  Future<HttpResponse<dynamic>> getClassDetail(
    @Path('childId') String childId,
    @Path('classId') String classId,
  );
}
