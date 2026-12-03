import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'parent_home_api_client.g.dart';

/// Retrofit client cho Parent Home Dashboard.
@RestApi()
abstract class ParentHomeApiClient {
  factory ParentHomeApiClient(Dio dio, {String baseUrl}) = _ParentHomeApiClient;

  /// Lấy danh sách con của phụ huynh.
  @GET('/api/me/children')
  Future<HttpResponse<dynamic>> getChildren({
    @Query('page') int page = 1,
    // Backend đọc `pageSize`; 50 đủ cho số con thực tế của 1 phụ huynh
    @Query('pageSize') int pageSize = 50,
  });

  /// Tổng quan học tập của 1 con.
  @GET('/api/parent/children/{childId}/overview')
  Future<HttpResponse<dynamic>> getOverview(@Path('childId') String childId);

  /// Khóa học + progress_percent của 1 con (phân trang, page_size <= 50).
  @GET('/api/parent/children/{childId}/courses')
  Future<HttpResponse<dynamic>> getCourses(
    @Path('childId') String childId, {
    @Query('page') int page = 1,
    @Query('page_size') int pageSize = 50,
  });

  /// Lịch học của 1 con. `from`/`to` dạng yyyy-MM-dd (giờ VN, null = không
  /// giới hạn); `upcoming_sessions` phân trang, page_size tối đa 100.
  @GET('/api/parent/children/{childId}/schedule')
  Future<HttpResponse<dynamic>> getSchedule(
    @Path('childId') String childId, {
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });

  /// Bài tập của 1 con (phân trang, page_size <= 50; stats tính trên toàn bộ).
  /// `status` lọc server-side; `total` là tổng sau lọc.
  @GET('/api/parent/children/{childId}/assignments')
  Future<HttpResponse<dynamic>> getAssignments(
    @Path('childId') String childId, {
    @Query('page') int page = 1,
    @Query('page_size') int pageSize = 50,
    @Query('status') String? status,
  });

  /// Chi tiết 1 bài tập của con (đề, hạn, bài nộp mới nhất + điểm).
  @GET('/api/parent/children/{childId}/assignments/{assignmentId}')
  Future<HttpResponse<dynamic>> getAssignmentDetail(
    @Path('childId') String childId,
    @Path('assignmentId') String assignmentId,
  );

  /// Lớp con đang/đã học (phân trang, page_size 1-50).
  @GET('/api/parent/children/{childId}/classes')
  Future<HttpResponse<dynamic>> getClasses(
    @Path('childId') String childId, {
    @Query('page') int page = 1,
    @Query('page_size') int pageSize = 50,
  });

  /// Chi tiết lớp: giáo viên, buổi học + điểm danh, điểm của con.
  @GET('/api/parent/children/{childId}/classes/{classId}')
  Future<HttpResponse<dynamic>> getClassDetail(
    @Path('childId') String childId,
    @Path('classId') String classId,
  );

  /// Insight theo kỳ `week` | `month` (mặc định week).
  @GET('/api/parent/children/{childId}/insights')
  Future<HttpResponse<dynamic>> getInsights(
    @Path('childId') String childId, {
    @Query('period') String? period,
  });

  /// Khóa gợi ý cho con (limit mặc định 10, tối đa 20).
  @GET('/api/parent/children/{childId}/recommended-courses')
  Future<HttpResponse<dynamic>> getRecommendedCourses(
    @Path('childId') String childId, {
    @Query('limit') int? limit,
  });

  /// Điểm số của 1 con.
  @GET('/api/parent/children/{childId}/grades')
  Future<HttpResponse<dynamic>> getGrades(@Path('childId') String childId);

  // === Family Link Requests ===

  /// Gửi yêu cầu liên kết con.
  @POST('/api/family/link-requests')
  Future<HttpResponse<dynamic>> createLinkRequest(
    @Body() Map<String, dynamic> body,
  );

  /// Danh sách yêu cầu đã gửi.
  @GET('/api/family/link-requests/sent')
  Future<HttpResponse<dynamic>> getSentLinkRequests();

  /// Hủy yêu cầu liên kết.
  @POST('/api/family/link-requests/{id}/cancel')
  Future<HttpResponse<dynamic>> cancelLinkRequest(@Path('id') String id);

  /// Hủy liên kết con.
  @DELETE('/api/family/children/{id}')
  Future<HttpResponse<dynamic>> unlinkChild(@Path('id') String id);
}
