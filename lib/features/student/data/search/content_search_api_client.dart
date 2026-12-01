import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'content_search_api_client.g.dart';

/// Tìm bài học/quiz (API §20c), public; khoá học vẫn tìm qua `/api/courses`.
@RestApi()
abstract class ContentSearchApiClient {
  factory ContentSearchApiClient(Dio dio, {String baseUrl}) =
      _ContentSearchApiClient;

  /// `{data: {data, total, page, page_size}}`
  /// keyword 1..100 ký tự, sai → 400 ERR_VALIDATION
  @GET('/api/search/lessons')
  Future<HttpResponse<dynamic>> searchLessons({
    @Query('keyword') required String keyword,
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });

  @GET('/api/search/quizzes')
  Future<HttpResponse<dynamic>> searchQuizzes({
    @Query('keyword') required String keyword,
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });
}
