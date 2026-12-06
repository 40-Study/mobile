import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/course_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';

class TeacherCourseRepositoryImpl implements TeacherCourseRepository {
  TeacherCourseRepositoryImpl(this._api);

  final TeacherApi _api;

  TeacherCoursePage _page(dynamic raw, String key) {
    final items = teacherList(raw, keys: [key]);

    return TeacherCoursePage(
      items,
      int.tryParse('${teacherMap(raw)['total']}') ?? items.length,
    );
  }

  @override
  Future<ApiResult<TeacherCoursePage>> myCourses({
    String status = '',
    String keyword = '',
    int page = 1,
  }) => teacherGuard(
    () async => _page(
      await _api.get(
        '/courses/mine',
        query: {
          'status': status,
          'keyword': keyword,
          'page': page,
          'page_size': TeacherCourseRepository.pageSize,
        },
      ),
      'courses',
    ),
  );

  @override
  Future<ApiResult<Map<String, dynamic>>> course(String courseId) =>
      teacherGuard(
        () async => teacherMap(await _api.get('/courses/$courseId')),
      );

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> categories() => teacherGuard(
    () async =>
        teacherList(await _api.get('/categories'), keys: const ['categories']),
  );

  @override
  Future<ApiResult<dynamic>> saveCourse(
    Map<String, dynamic> payload, {
    String? courseId,
  }) => teacherGuard<dynamic>(
    () => courseId == null
        ? _api.post('/courses/', data: payload)
        : _api.put('/courses/$courseId', data: payload),
  );

  @override
  Future<ApiResult<TeacherCoursePage>> tags({
    int page = 1,
    String keyword = '',
  }) => teacherGuard(
    () async => _page(
      await _api.get(
        '/tags/',
        query: {
          'page': page,
          'page_size': TeacherCourseRepository.pageSize,
          'keyword': keyword,
        },
      ),
      'tags',
    ),
  );

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> enrollments(String courseId) =>
      teacherGuard(
        () async => teacherList(
          (await teacherCoursePages(
            _api,
            '/courses/$courseId/enrollments',
            keys: const ['enrollments'],
          ))['rows'],
        ),
      );

  @override
  Future<ApiResult<TeacherCourseReviews>> reviews(String courseId) =>
      teacherGuard(() async {
        final data = teacherMap(
          await teacherCoursePages(
            _api,
            '/courses/$courseId/reviews',
            keys: const ['data'],
          ),
        );

        return TeacherCourseReviews(teacherList(data['rows']), data);
      });
}
