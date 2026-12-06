import 'package:dio/dio.dart' show CancelToken, ProgressCallback;
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/lesson_attachments_api.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';

export 'package:study/features/teacher/repository/teacher_course_repository.dart'
    show TeacherCoursePage;

/// Bài code + testcase (màn soạn bài code).
class TeacherExerciseData {
  const TeacherExerciseData(this.exercise, this.testcases);
  final Map<String, dynamic> exercise;
  final List<Map<String, dynamic>> testcases;
}

/// Một trang bài nộp bài code; `total` null khi BE không báo tổng.
typedef TeacherExerciseSubmissionsPage = ({
  List<Map<String, dynamic>> rows,
  int? total,
});

/// Nội dung khoá học: giáo trình (chương/bài), nội dung bài học, tài liệu đính
/// kèm, quiz + câu hỏi, bài code + testcase + bài nộp.
///
/// Lệnh lưu của form trả body thô của BE (giá trị pop của form giữ nguyên).
abstract class TeacherCourseContentRepository {
  // ---------- Giáo trình ----------

  /// GET /courses/:id/sections/ (chương kèm `lessons`).
  Future<ApiResult<List<Map<String, dynamic>>>> sections(String courseId);

  /// POST /courses/:id/sections/ | PUT /courses/:id/sections/:sectionId.
  Future<ApiResult<dynamic>> saveSection(
    String courseId,
    Map<String, dynamic> payload, {
    String? sectionId,
  });

  /// POST /sections/:id/lessons/ | PUT /lessons/:lessonId.
  Future<ApiResult<dynamic>> saveLesson(
    String sectionId,
    Map<String, dynamic> payload, {
    String? lessonId,
  });

  Future<ApiResult<void>> deleteSection(String courseId, String sectionId);

  Future<ApiResult<void>> deleteLesson(String lessonId);

  /// PUT /courses/:id/sections/reorder theo thứ tự [ordered].
  Future<ApiResult<void>> reorderSections(
    String courseId,
    List<Map<String, dynamic>> ordered,
  );

  /// PUT /sections/:id/lessons/reorder theo thứ tự [ordered].
  Future<ApiResult<void>> reorderLessons(
    String sectionId,
    List<Map<String, dynamic>> ordered,
  );

  // ---------- Nội dung bài học ----------

  /// GET /lessons/:id/contents/.
  Future<ApiResult<List<Map<String, dynamic>>>> lessonContents(String lessonId);

  /// POST /lessons/:id/contents/ | PUT /lessons/:id/contents/:contentId.
  Future<ApiResult<dynamic>> saveLessonContent(
    String lessonId,
    Map<String, dynamic> data, {
    String? contentId,
  });

  Future<ApiResult<void>> deleteLessonContent(
    String lessonId,
    String contentId,
  );

  /// PUT /lessons/:id/contents/reorder theo thứ tự [ordered].
  Future<ApiResult<void>> reorderLessonContents(
    String lessonId,
    List<Map<String, dynamic>> ordered,
  );

  /// Chọn quiz (GET /lessons/:id/quizzes) hoặc bài code (GET /exercises/)
  /// gắn vào nội dung, [TeacherCourseRepository.pageSize]/trang.
  Future<ApiResult<TeacherCoursePage>> resources(
    String type, {
    required String lessonId,
    int page = 1,
  });

  // ---------- Tài liệu đính kèm ----------

  /// GET /lessons/:id/attachments.
  Future<ApiResult<List<TeacherLessonAttachment>>> attachments(String lessonId);

  /// POST multipart /lessons/:id/attachments; [cancelToken] huỷ request thật.
  Future<ApiResult<TeacherLessonAttachment>> uploadAttachment(
    String lessonId, {
    required String path,
    required String fileName,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  });

  Future<ApiResult<void>> deleteAttachment(
    String lessonId,
    String attachmentId,
  );

  // ---------- Quiz ----------

  /// GET /quizzes/:id (kèm `questions`).
  Future<ApiResult<Map<String, dynamic>>> quiz(String quizId);

  /// POST /quizzes/ | PUT /quizzes/:id.
  Future<ApiResult<dynamic>> saveQuiz(
    Map<String, dynamic> data, {
    String? quizId,
  });

  /// POST /quizzes/:id/duplicate → id bản sao (null nếu BE không trả id).
  Future<ApiResult<String?>> duplicateQuiz(String quizId);

  /// Số lượt làm (GET /quizzes/:id/statistics `total_attempts`).
  Future<ApiResult<int?>> quizAttempts(String quizId);

  Future<ApiResult<void>> deleteQuiz(String quizId);

  /// POST /quizzes/:id/questions/ | PUT /quizzes/:id/questions/:questionId.
  Future<ApiResult<dynamic>> saveQuestion(
    String quizId,
    Map<String, dynamic> data, {
    String? questionId,
  });

  Future<ApiResult<void>> deleteQuestion(String quizId, String questionId);

  /// PUT /quizzes/:id/questions/reorder `{question_ids}`.
  Future<ApiResult<void>> reorderQuestions(String quizId, List<String> ids);

  // ---------- Bài code ----------

  /// GET /exercises/:id + /exercises/:id/testcases (song song).
  Future<ApiResult<TeacherExerciseData>> exercise(String exerciseId);

  /// POST /exercises/ | PUT /exercises/:id.
  Future<ApiResult<dynamic>> saveExercise(
    Map<String, dynamic> data, {
    String? exerciseId,
  });

  Future<ApiResult<void>> deleteExercise(String exerciseId);

  /// POST /exercises/:id/testcases.
  Future<ApiResult<dynamic>> addTestcase(
    String exerciseId,
    Map<String, dynamic> data,
  );

  /// POST /exercises/:id/testcases/import `{test_cases}`.
  Future<ApiResult<dynamic>> importTestcases(
    String exerciseId,
    List<dynamic> testcases,
  );

  /// PUT /exercises/:id/testcases/:testcaseId (chỉ trường đã đổi).
  Future<ApiResult<dynamic>> updateTestcase(
    String exerciseId,
    String testcaseId,
    Map<String, dynamic> changes,
  );

  Future<ApiResult<void>> deleteTestcase(String exerciseId, String testcaseId);

  /// GET /exercises/:id/submissions trang [page] (mới nhất trước);
  /// `total` null khi BE không báo tổng.
  Future<ApiResult<TeacherExerciseSubmissionsPage>> exerciseSubmissions(
    String exerciseId, {
    required int page,
    required int pageSize,
  });
}
