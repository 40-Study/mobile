import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'contest_api_client.g.dart';

/// Route thí sinh của `router/contest_routes.go` (QUIZ); route `/code/*` chỉ web dùng.
@RestApi()
abstract class ContestApiClient {
  factory ContestApiClient(Dio dio, {String baseUrl}) = _ContestApiClient;

  /// Công khai; `phase` ∈ UPCOMING|ACTIVE|ENDED|FINALIZED, limit tối đa 50
  @GET('/api/contests')
  Future<HttpResponse<dynamic>> listContests({
    @Query('phase') String? phase,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET('/api/contests/me')
  Future<HttpResponse<dynamic>> myContests({
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  /// Nhận slug hoặc id (UUID); không thấy → 404 `CONTEST_NOT_FOUND`
  @GET('/api/contests/{slug}')
  Future<HttpResponse<dynamic>> getContest(@Path('slug') String slug);

  @POST('/api/contests/{id}/join')
  Future<HttpResponse<dynamic>> join(@Path('id') String id);

  /// Idempotent: vào lại trả đúng attempt cũ + deadline
  @POST('/api/contests/{id}/start')
  Future<HttpResponse<dynamic>> start(@Path('id') String id);

  /// Body `{attempt_id, answers: [{question_id, selected_answer_ids}]}`
  @POST('/api/contests/{id}/submit')
  Future<HttpResponse<dynamic>> submit(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  /// Lưu nháp (ghi đè cả bộ), body như /submit; 60 lần/phút
  @PUT('/api/contests/{id}/draft')
  Future<HttpResponse<dynamic>> saveDraft(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/api/contests/{id}/my-result')
  Future<HttpResponse<dynamic>> myResult(@Path('id') String id);

  @GET('/api/contests/{id}/leaderboard')
  Future<HttpResponse<dynamic>> leaderboard(
    @Path('id') String id, {
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET('/api/contests/{id}/certificate')
  Future<HttpResponse<dynamic>> certificate(@Path('id') String id);
}
