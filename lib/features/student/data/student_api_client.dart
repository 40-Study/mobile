import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'student_api_client.g.dart';

@RestApi()
abstract class StudentApiClient {
  factory StudentApiClient(Dio dio, {String baseUrl}) = _StudentApiClient;

  // Schedule - need classId from enrollment
  @GET('/api/classes/{classId}/schedules/')
  Future<HttpResponse<dynamic>> getSchedules(
    @Path('classId') String classId, {
    @Query('date') String? date,
  });

  // Notifications
  // Bài tập lớp hiển thị cho học sinh, kèm my_submission (nộp trên web)
  @GET('/api/me/assignments')
  Future<HttpResponse<dynamic>> getMyAssignments({
    @Query('page') int page = 1,
    @Query('page_size') int pageSize = 100,
  });

  @GET('/api/notifications/')
  Future<HttpResponse<dynamic>> getNotifications({
    @Query('page') int page = 1,
    @Query('page_size') int pageSize = 20,
  });

  @GET('/api/notifications/unread-count')
  Future<HttpResponse<dynamic>> getUnreadCount();

  @PATCH('/api/notifications/read-all')
  Future<HttpResponse<dynamic>> markAllRead();

  @PATCH('/api/notifications/{id}/read')
  Future<HttpResponse<dynamic>> markRead(@Path('id') String id);

  @DELETE('/api/notifications/{id}')
  Future<HttpResponse<dynamic>> deleteNotification(@Path('id') String id);

  // Achievements
  @GET('/api/achievements/me')
  Future<HttpResponse<dynamic>> getMyAchievements();

  // Quiz
  @GET('/api/quizzes/{quizId}/questions')
  Future<HttpResponse<dynamic>> getQuizQuestions(@Path('quizId') String quizId);

  // Route theo bài (giống web): trả mảng phẳng tới 50 quiz, không cắt ở page 20
  @GET('/api/lessons/{lessonId}/quizzes')
  Future<HttpResponse<dynamic>> getQuizzesByLesson(
    @Path('lessonId') String lessonId,
  );

  @POST('/api/quizzes/{quizId}/start')
  Future<HttpResponse<dynamic>> startQuiz(@Path('quizId') String quizId);

  @POST('/api/quizzes/{quizId}/submit')
  Future<HttpResponse<dynamic>> submitQuiz(
    @Path('quizId') String quizId,
    @Body() Map<String, dynamic> answers,
  );

  @GET('/api/quizzes/{quizId}/attempts/{attemptId}')
  Future<HttpResponse<dynamic>> getAttemptDetail(
    @Path('quizId') String quizId,
    @Path('attemptId') String attemptId,
  );

  @GET('/api/quizzes/{quizId}/attempts')
  Future<HttpResponse<dynamic>> getMyAttempts(@Path('quizId') String quizId);

  /// Lưu nháp một câu của lượt đang làm (server giữ 24h, xoá khi nộp).
  @POST('/api/attempts/{attemptId}/save-answer')
  Future<HttpResponse<dynamic>> saveAttemptAnswer(
    @Path('attemptId') String attemptId,
    @Body() Map<String, dynamic> answer,
  );

  /// Tiến độ lượt làm + `saved_answers` để khôi phục bài đang làm.
  @GET('/api/attempts/{attemptId}/progress')
  Future<HttpResponse<dynamic>> getAttemptProgress(
    @Path('attemptId') String attemptId,
  );

  // Search courses
  @GET('/api/courses')
  Future<HttpResponse<dynamic>> searchCourses({
    @Query('keyword') String? query,
    @Query('page') int page = 1,
    @Query('page_size') int pageSize = 20,
  });

  // Lịch riêng: BE đọc start/end (RFC3339, bắt buộc), không phải start_date
  @GET('/api/me/events')
  Future<HttpResponse<dynamic>> getMyEvents({
    @Query('start') String? startDate,
    @Query('end') String? endDate,
  });

  // Timetable - student's weekly schedule
  // sessions_from/to (YYYY-MM-DD, ≤120 ngày): kèm buổi cụ thể + ngày bị huỷ
  @GET('/api/me/timetable')
  Future<HttpResponse<dynamic>> getMyTimetable({
    @Query('sessions_from') String? sessionsFrom,
    @Query('sessions_to') String? sessionsTo,
  });

  // Class detail
  @GET('/api/classes/{classId}')
  Future<HttpResponse<dynamic>> getClass(@Path('classId') String classId);

  // Public profile with contribution activity
  @GET('/api/users/{userId}/public-profile')
  Future<HttpResponse<dynamic>> getPublicProfile(@Path('userId') String userId);

  // === Family Link (Student side) ===

  /// Danh sách yêu cầu liên kết từ phụ huynh
  @GET('/api/family/link-requests/incoming')
  Future<HttpResponse<dynamic>> getIncomingLinkRequests();

  /// Trả lời yêu cầu liên kết (accept/reject)
  @POST('/api/family/link-requests/{id}/respond')
  Future<HttpResponse<dynamic>> respondLinkRequest(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  /// Danh sách phụ huynh đã liên kết
  @GET('/api/family/parents')
  Future<HttpResponse<dynamic>> getLinkedParents();

  /// Hủy liên kết phụ huynh
  @DELETE('/api/family/parents/{id}')
  Future<HttpResponse<dynamic>> unlinkParent(@Path('id') String id);

  /// Bật/tắt quyền xem của phụ huynh; [id] là user id phụ huynh
  @PATCH('/api/family/parents/{id}/permissions')
  Future<HttpResponse<dynamic>> updateParentPermissions(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
}
