import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';

/// Repository cho Student feature — schedule, assignments, enrollments
/// Kết quả gửi tiến độ: bài đã được server chốt completed chưa, khoá học xong chưa
typedef LessonCompletionResult = ({bool lessonCompleted, bool courseCompleted});

typedef NotificationPage = ({
  List<NotificationModel> items,
  bool hasMore,
  int? unreadCount,
});

abstract class StudentRepository {
  // Schedule
  Future<ApiResult<List<ScheduleItemModel>>> getTodaySchedule();
  Future<ApiResult<List<ScheduleItemModel>>> getScheduleByDate(DateTime date);
  Future<ApiResult<Set<DateTime>>> getEventDates(DateTime month);

  // Assignments
  Future<ApiResult<List<AssignmentModel>>> getPendingAssignments();

  /// Mọi bài tập lớp của học sinh, kèm bài nộp trên web (`/api/me/assignments`).
  Future<ApiResult<List<StudentAssignment>>> getMyAssignments();

  // Enrollments
  Future<ApiResult<List<EnrollmentModel>>> getActiveEnrollments();
  Future<ApiResult<EnrollmentModel?>> getContinueLearning();
  Future<ApiResult<EnrollmentModel>> getCourseDetail(String enrollmentId);
  Future<void> setLastAccessedCourse(String enrollmentId);

  // Lesson
  Future<ApiResult<LessonModel>> getLessonDetail(String lessonId);

  /// Gửi tiến độ xem; server tự chốt completed khi đủ watched_pct
  Future<ApiResult<LessonCompletionResult>> markLessonComplete(
    String lessonId, {
    List<List<int>>? playedRanges,
    int? durationSeconds,
  });

  /// Lưu vị trí đang xem (last_position_seconds) để mở lại thì xem tiếp
  Future<ApiResult<void>> saveLessonPosition(
    String lessonId, {
    required int positionSeconds,
    int? durationSeconds,
  });

  // Notifications
  // unreadCount = data.unread_count của list response (null nếu server không trả)
  Future<ApiResult<NotificationPage>> getNotifications({int page = 1});
  Future<ApiResult<int>> getUnreadNotificationCount();
  // Emit sau mỗi read/read-all/delete server đã xác nhận → badge sync lại
  Stream<void> get notificationMutations;
  Future<ApiResult<void>> markNotificationRead(String id);
  Future<ApiResult<void>> markAllNotificationsRead();
  Future<ApiResult<void>> deleteNotification(String id);

  // Achievements
  Future<ApiResult<List<BadgeModel>>> getBadges();
  Future<ApiResult<List<CertificateModel>>> getCertificates();
  Future<ApiResult<StudentStatsModel>> getStats();

  // Quiz
  Future<ApiResult<List<QuizQuestionModel>>> getQuizQuestions(String quizId);
  Future<ApiResult<List<QuizModel>>> getQuizzesByLesson(String lessonId);
  Future<
    ApiResult<
      ({
        String attemptId,
        List<QuizQuestionModel> questions,
        int timeLimitMinutes,
      })
    >
  >
  startQuiz(String quizId);
  Future<ApiResult<QuizSubmitResult>> submitQuiz(
    String quizId,
    String attemptId,
    List<Map<String, dynamic>> answers,
  );
  Future<ApiResult<List<QuizReviewItemModel>>> getQuizAttemptReview(
    String quizId,
    String attemptId,
    List<QuizQuestionModel> questions,
  );
  Future<ApiResult<List<QuizReviewItemModel>>> getQuizReviewDetails(
    String quizId, {
    String? attemptId,
  });

  /// Lịch sử attempt từ server (verified) rồi ghi cache theo user hiện tại.
  Future<ApiResult<QuizProgress>> getQuizProgress(String quizId);

  /// Cache cục bộ của user hiện tại — luôn unverified, null nếu chưa có.
  Future<QuizProgress?> getCachedQuizProgress(String quizId);

  /// Lượt dở đã nhớ trên máy + `saved_answers` từ server để làm tiếp.
  /// `null` = không có lượt dở (hoặc đã nộp / hết quyền) → bắt đầu lượt mới.
  Future<ApiResult<QuizResumeData?>> resumeQuiz(String quizId);

  /// POST `/attempts/:id/save-answer` — lưu nháp một câu, không retry.
  Future<ApiResult<void>> saveQuizAnswer(
    String attemptId,
    QuizSavedAnswer answer,
  );

  /// Quên lượt dở trên máy (không làm tiếp được nữa).
  Future<void> forgetActiveQuiz(String quizId);

  // Search
  Future<ApiResult<List<CourseModel>>> searchCourses(String query);

  // Courses
  Future<ApiResult<List<CourseModel>>> getAllCourses({int page = 1});
  Future<ApiResult<CourseModel>> getCourseById(String courseId);

  // Contributions (activity grid)
  Future<ApiResult<List<ContributionModel>>> getContributions(String userId);

  // Class
  Future<ApiResult<String?>> getCourseIdFromClass(String classId);

  // Family Link (Student side)
  Future<ApiResult<List<ParentLinkRequestModel>>> getIncomingLinkRequests();
  Future<ApiResult<void>> respondLinkRequest(String id, {required bool accept});
  Future<ApiResult<List<LinkedParentModel>>> getLinkedParents();
  Future<ApiResult<void>> unlinkParent(String id);

  /// PATCH quyền xem; chỉ gửi cờ khác null. Trả phụ huynh sau khi đổi.
  Future<ApiResult<LinkedParentModel>> updateParentPermissions(
    String parentId, {
    bool? canViewProgress,
    bool? canViewGrades,
    bool? canViewAttendance,
  });
}
