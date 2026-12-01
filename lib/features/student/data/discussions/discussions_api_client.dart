import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'discussions_api_client.g.dart';

/// Diễn đàn + hỏi đáp theo bài, cùng contract web `discussion.service.ts`.
@RestApi()
abstract class DiscussionsApiClient {
  factory DiscussionsApiClient(Dio dio, {String baseUrl}) =
      _DiscussionsApiClient;

  /// Public; `{data: {posts,total,page,page_size}}`, page_size tối đa 50
  @GET('/api/discussions')
  Future<HttpResponse<dynamic>> listPosts({
    @Query('category') String? category,
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });

  /// Auth; phân trang bằng `limit`. 403 chưa enroll, 404 lesson
  @GET('/api/lessons/{lessonId}/discussions')
  Future<HttpResponse<dynamic>> listByLesson(
    @Path('lessonId') String lessonId, {
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  /// OptionalAuth; chi tiết + toàn bộ comment, 404 khi bị ẩn/xoá
  @GET('/api/discussions/{slug}')
  Future<HttpResponse<dynamic>> getPost(@Path('slug') String slug);

  /// Body: `{title, content, category, lesson_id?}`; 201 `{data: post}`
  @POST('/api/discussions')
  Future<HttpResponse<dynamic>> createPost(@Body() Map<String, dynamic> body);

  /// Body: `{content, parent_id?}`
  @POST('/api/discussions/{slug}/comments')
  Future<HttpResponse<dynamic>> addComment(
    @Path('slug') String slug,
    @Body() Map<String, dynamic> body,
  );

  /// id là bài hoặc comment; trùng loại vote → 400
  @POST('/api/discussions/{id}/vote')
  Future<HttpResponse<dynamic>> vote(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  /// Chưa vote → 400
  @DELETE('/api/discussions/{id}/vote')
  Future<HttpResponse<dynamic>> removeVote(@Path('id') String id);

  /// Chỉ chủ bài/comment; 403 khác chủ, 404 không có
  @DELETE('/api/discussions/{id}')
  Future<HttpResponse<dynamic>> deletePost(@Path('id') String id);
}
