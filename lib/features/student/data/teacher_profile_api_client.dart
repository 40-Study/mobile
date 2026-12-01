import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'teacher_profile_api_client.g.dart';

/// Hồ sơ giảng viên công khai, cùng contract với web (`/teachers/[id]`).
@RestApi()
abstract class TeacherProfileApiClient {
  factory TeacherProfileApiClient(Dio dio, {String baseUrl}) =
      _TeacherProfileApiClient;

  /// Public route, `{data: PublicTeacherPageDTO}`; 400 id hỏng, 404 không phải giảng viên
  @GET('/api/teachers/{id}/public-profile')
  Future<HttpResponse<dynamic>> getPublicProfile(@Path('id') String teacherId);

  /// Đánh giá mọi khoá published của giảng viên, mới nhất trước.
  /// `{data: {data, total, page, page_size, average_rating}}`; page_size 1..50
  @GET('/api/teachers/{id}/reviews')
  Future<HttpResponse<dynamic>> getReviews(
    @Path('id') String teacherId, {
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });
}
