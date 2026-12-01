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
}
