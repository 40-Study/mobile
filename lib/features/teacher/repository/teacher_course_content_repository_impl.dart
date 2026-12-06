import 'package:dio/dio.dart' show CancelToken, ProgressCallback;
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/lesson_attachments_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';

class TeacherCourseContentRepositoryImpl
    implements TeacherCourseContentRepository {
  TeacherCourseContentRepositoryImpl(this._api);

  final TeacherApi _api;

  Future<ApiResult<dynamic>> _save(
    String createPath,
    String? updatePath,
    Map<String, dynamic> data,
  ) => teacherGuard<dynamic>(
    () => updatePath == null
        ? _api.post(createPath, data: data)
        : _api.put(updatePath, data: data),
  );

  Future<ApiResult<void>> _delete(String path) =>
      teacherGuard<void>(() => _api.delete(path));

  Future<ApiResult<void>> _reorder(
    String path,
    List<Map<String, dynamic>> ordered,
  ) => teacherGuard<void>(
    () => _api.put(path, data: teacherCourseReorder(ordered)),
  );

  // ---------- Giáo trình ----------

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> sections(String courseId) =>
      teacherGuard(
        () async => teacherList(
          await _api.get('/courses/$courseId/sections/'),
          keys: const ['sections'],
        ),
      );

  @override
  Future<ApiResult<dynamic>> saveSection(
    String courseId,
    Map<String, dynamic> payload, {
    String? sectionId,
  }) => _save(
    '/courses/$courseId/sections/',
    sectionId == null ? null : '/courses/$courseId/sections/$sectionId',
    payload,
  );

  @override
  Future<ApiResult<dynamic>> saveLesson(
    String sectionId,
    Map<String, dynamic> payload, {
    String? lessonId,
  }) => _save(
    '/sections/$sectionId/lessons/',
    lessonId == null ? null : '/lessons/$lessonId',
    payload,
  );

  @override
  Future<ApiResult<void>> deleteSection(String courseId, String sectionId) =>
      _delete('/courses/$courseId/sections/$sectionId');

  @override
  Future<ApiResult<void>> deleteLesson(String lessonId) =>
      _delete('/lessons/$lessonId');

  @override
  Future<ApiResult<void>> reorderSections(
    String courseId,
    List<Map<String, dynamic>> ordered,
  ) => _reorder('/courses/$courseId/sections/reorder', ordered);

  @override
  Future<ApiResult<void>> reorderLessons(
    String sectionId,
    List<Map<String, dynamic>> ordered,
  ) => _reorder('/sections/$sectionId/lessons/reorder', ordered);

  // ---------- Nội dung bài học ----------

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> lessonContents(
    String lessonId,
  ) => teacherGuard(
    () async => teacherList(
      await _api.get('/lessons/$lessonId/contents/'),
      keys: const ['contents'],
    ),
  );

  @override
  Future<ApiResult<dynamic>> saveLessonContent(
    String lessonId,
    Map<String, dynamic> data, {
    String? contentId,
  }) => _save(
    '/lessons/$lessonId/contents/',
    contentId == null ? null : '/lessons/$lessonId/contents/$contentId',
    data,
  );

  @override
  Future<ApiResult<void>> deleteLessonContent(
    String lessonId,
    String contentId,
  ) => _delete('/lessons/$lessonId/contents/$contentId');

  @override
  Future<ApiResult<void>> reorderLessonContents(
    String lessonId,
    List<Map<String, dynamic>> ordered,
  ) => _reorder('/lessons/$lessonId/contents/reorder', ordered);

  @override
  Future<ApiResult<TeacherCoursePage>> resources(
    String type, {
    required String lessonId,
    int page = 1,
  }) => teacherGuard(() async {
    final raw = await _api.get(
      type == 'quiz' ? '/lessons/$lessonId/quizzes' : '/exercises/',
      query: {'page': page, 'page_size': TeacherCourseRepository.pageSize},
    );
    final items = teacherList(raw, keys: const ['quizzes']);

    return TeacherCoursePage(
      items,
      int.tryParse('${teacherMap(raw)['total']}') ?? items.length,
    );
  });

  // ---------- Tài liệu đính kèm ----------

  @override
  Future<ApiResult<List<TeacherLessonAttachment>>> attachments(
    String lessonId,
  ) => teacherGuard(() => teacherLessonAttachments(_api, lessonId));

  @override
  Future<ApiResult<TeacherLessonAttachment>> uploadAttachment(
    String lessonId, {
    required String path,
    required String fileName,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) => teacherGuard(
    () => teacherUploadLessonAttachment(
      _api,
      lessonId,
      path: path,
      fileName: fileName,
      onProgress: onProgress,
      cancelToken: cancelToken,
    ),
  );

  @override
  Future<ApiResult<void>> deleteAttachment(
    String lessonId,
    String attachmentId,
  ) => teacherGuard(
    () => teacherDeleteLessonAttachment(_api, lessonId, attachmentId),
  );

  // ---------- Quiz ----------

  @override
  Future<ApiResult<Map<String, dynamic>>> quiz(String quizId) =>
      teacherGuard(() async => teacherMap(await _api.get('/quizzes/$quizId')));

  @override
  Future<ApiResult<dynamic>> saveQuiz(
    Map<String, dynamic> data, {
    String? quizId,
  }) => _save('/quizzes/', quizId == null ? null : '/quizzes/$quizId', data);

  @override
  Future<ApiResult<String?>> duplicateQuiz(String quizId) =>
      teacherGuard(() async {
        final id = teacherMap(
          await _api.post('/quizzes/$quizId/duplicate'),
        )['id'];

        return id == null ? null : '$id';
      });

  @override
  Future<ApiResult<int?>> quizAttempts(String quizId) => teacherGuard(
    () async =>
        (teacherMap(
                  await _api.get('/quizzes/$quizId/statistics'),
                )['total_attempts']
                as num?)
            ?.toInt(),
  );

  @override
  Future<ApiResult<void>> deleteQuiz(String quizId) =>
      _delete('/quizzes/$quizId');

  @override
  Future<ApiResult<dynamic>> saveQuestion(
    String quizId,
    Map<String, dynamic> data, {
    String? questionId,
  }) => _save(
    '/quizzes/$quizId/questions/',
    questionId == null ? null : '/quizzes/$quizId/questions/$questionId',
    data,
  );

  @override
  Future<ApiResult<void>> deleteQuestion(String quizId, String questionId) =>
      _delete('/quizzes/$quizId/questions/$questionId');

  @override
  Future<ApiResult<void>> reorderQuestions(String quizId, List<String> ids) =>
      teacherGuard<void>(
        () => _api.put(
          '/quizzes/$quizId/questions/reorder',
          data: {'question_ids': ids},
        ),
      );

  // ---------- Bài code ----------

  @override
  Future<ApiResult<TeacherExerciseData>> exercise(String exerciseId) =>
      teacherGuard(() async {
        final results = await Future.wait([
          _api.get('/exercises/$exerciseId'),
          _api.get('/exercises/$exerciseId/testcases'),
        ]);

        return TeacherExerciseData(
          teacherMap(results[0]),
          teacherList(results[1], keys: const ['test_cases', 'testcases']),
        );
      });

  @override
  Future<ApiResult<dynamic>> saveExercise(
    Map<String, dynamic> data, {
    String? exerciseId,
  }) => _save(
    '/exercises/',
    exerciseId == null ? null : '/exercises/$exerciseId',
    data,
  );

  @override
  Future<ApiResult<void>> deleteExercise(String exerciseId) =>
      _delete('/exercises/$exerciseId');

  @override
  Future<ApiResult<dynamic>> addTestcase(
    String exerciseId,
    Map<String, dynamic> data,
  ) => teacherGuard<dynamic>(
    () => _api.post('/exercises/$exerciseId/testcases', data: data),
  );

  @override
  Future<ApiResult<dynamic>> importTestcases(
    String exerciseId,
    List<dynamic> testcases,
  ) => teacherGuard<dynamic>(
    () => _api.post(
      '/exercises/$exerciseId/testcases/import',
      data: {'test_cases': testcases},
    ),
  );

  @override
  Future<ApiResult<dynamic>> updateTestcase(
    String exerciseId,
    String testcaseId,
    Map<String, dynamic> changes,
  ) => teacherGuard<dynamic>(
    () =>
        _api.put('/exercises/$exerciseId/testcases/$testcaseId', data: changes),
  );

  @override
  Future<ApiResult<void>> deleteTestcase(
    String exerciseId,
    String testcaseId,
  ) => _delete('/exercises/$exerciseId/testcases/$testcaseId');

  @override
  Future<ApiResult<TeacherExerciseSubmissionsPage>> exerciseSubmissions(
    String exerciseId, {
    required int page,
    required int pageSize,
  }) => teacherGuard(() async {
    final raw = await _api.get(
      '/exercises/$exerciseId/submissions',
      query: {'page': page, 'page_size': pageSize},
    );
    // Envelope lồng: {message, data: {data: [...], total, page, page_size}}
    final body = teacherMap(raw);

    return (
      rows: teacherList(body['data']),
      total: (body['total'] as num?)?.toInt(),
    );
  });
}
