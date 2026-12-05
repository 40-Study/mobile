import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'code_submission_api_client.g.dart';

/// Chạy / nộp code: bài tập lớp (`livestream_router.go` SetupSubmissionRoutes),
/// bài tập trong bài học (`exercise_router.go`), cuộc thi code
/// (`contest_routes.go`).
@RestApi()
abstract class CodeSubmissionApiClient {
  factory CodeSubmissionApiClient(Dio dio, {String baseUrl}) =
      _CodeSubmissionApiClient;

  /// Body `{assignment_id, language, code}`; chạy test mẫu đầu tiên,
  /// response không bọc `data`.
  @POST('/api/submissions/run')
  Future<HttpResponse<dynamic>> runAssignment(
    @Body() Map<String, dynamic> body,
  );

  /// Body thêm `custom_input` (bắt buộc, không rỗng).
  @POST('/api/submissions/run-custom')
  Future<HttpResponse<dynamic>> runAssignmentCustom(
    @Body() Map<String, dynamic> body,
  );

  /// 201 `{data: Submission}` verdict `pending`; chấm nền → poll GET /submissions/:id.
  @POST('/api/submissions')
  Future<HttpResponse<dynamic>> submitAssignment(
    @Body() Map<String, dynamic> body, {
    @DioOptions() Options? options,
  });

  @GET('/api/submissions/{id}')
  Future<HttpResponse<dynamic>> submission(@Path('id') String id);

  /// `{data: [Submission]}` mới nhất trước.
  @GET('/api/submissions/my/{assignmentId}')
  Future<HttpResponse<dynamic>> mySubmissions(
    @Path('assignmentId') String assignmentId,
  );

  /// Lịch sử nộp bài tập trong bài học (`exercise_router.go`), mới nhất
  /// trước; `page_size` ≤ 50.
  /// Envelope lồng `{data: {data, total, page, page_size}}`.
  @GET('/api/exercises/{id}/my-submissions')
  Future<HttpResponse<dynamic>> myExerciseSubmissions(
    @Path('id') String exerciseId, {
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });

  /// Test mẫu công khai của bài tập lớp.
  @GET('/api/assignments/{id}/testcases')
  Future<HttpResponse<dynamic>> assignmentTestCases(@Path('id') String id);

  @GET('/api/lessons/{lessonId}/exercises/{id}')
  Future<HttpResponse<dynamic>> lessonExercise(
    @Path('lessonId') String lessonId,
    @Path('id') String id,
  );

  /// Body `ContestCodeRequest {request_id, language, code, stdin}`.
  @POST('/api/lessons/{lessonId}/exercises/{id}/run')
  Future<HttpResponse<dynamic>> runLesson(
    @Path('lessonId') String lessonId,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/lessons/{lessonId}/exercises/{id}/submit')
  Future<HttpResponse<dynamic>> submitLesson(
    @Path('lessonId') String lessonId,
    @Path('id') String id,
    @Body() Map<String, dynamic> body, {
    @DioOptions() Options? options,
  });

  @GET('/api/contests/{id}/code')
  Future<HttpResponse<dynamic>> contestSession(@Path('id') String id);

  @POST('/api/contests/{id}/code/start')
  Future<HttpResponse<dynamic>> contestStart(@Path('id') String id);

  /// Body `ContestCodeRequest {request_id, problem_id, language, code, stdin}`.
  @POST('/api/contests/{id}/code/run')
  Future<HttpResponse<dynamic>> contestRun(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/contests/{id}/code/submit')
  Future<HttpResponse<dynamic>> contestSubmit(
    @Path('id') String id,
    @Body() Map<String, dynamic> body, {
    @DioOptions() Options? options,
  });

  @POST('/api/contests/{id}/code/finish')
  Future<HttpResponse<dynamic>> contestFinish(@Path('id') String id);
}
