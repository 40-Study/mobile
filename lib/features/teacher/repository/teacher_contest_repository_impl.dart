import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/course_api.dart';
import 'package:study/features/teacher/data/models/teacher_contest_input.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository.dart';

class TeacherContestRepositoryImpl implements TeacherContestRepository {
  TeacherContestRepositoryImpl(this._api);

  final TeacherApi _api;

  TeacherContestPage _page(dynamic raw) {
    final items = teacherList(raw);

    return TeacherContestPage(
      items,
      int.tryParse('${teacherMap(raw)['total_count']}') ?? items.length,
    );
  }

  @override
  Future<ApiResult<TeacherContestPage>> contests({int page = 1}) =>
      teacherGuard(
        () async => _page(
          await _api.get(
            '/contests/manage',
            query: {'page': page, 'limit': TeacherContestRepository.pageSize},
          ),
        ),
      );

  @override
  Future<ApiResult<Map<String, dynamic>>> contest(String contestId) =>
      teacherGuard(
        () async => teacherMap(await _api.get('/contests/manage/$contestId')),
      );

  @override
  Future<ApiResult<TeacherContestPage>> participants(
    String contestId, {
    int page = 1,
  }) => teacherGuard(
    () async => _page(
      await _api.get(
        '/contests/manage/$contestId/participants',
        query: {'page': page, 'limit': TeacherContestRepository.pageSize},
      ),
    ),
  );

  @override
  Future<ApiResult<Map<String, dynamic>>> leaderboard(String contestId) =>
      teacherGuard(
        () => teacherCoursePages(
          _api,
          '/contests/$contestId/leaderboard',
          keys: const ['items'],
          pageSizeKey: 'limit',
          totalKey: 'total_count',
        ),
      );

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> quizOptions() => teacherGuard(
    () async => teacherList(
      await _api.get('/contests/manage/quiz-options'),
      keys: const ['quizzes'],
    ),
  );

  @override
  Future<ApiResult<void>> save(TeacherContestInput input) {
    final id = input.contestId;
    final body = input.toMap();

    return teacherGuard(
      () => id == null
          ? _api.post('/contests', data: body)
          : _api.put('/contests/$id', data: body),
    );
  }

  @override
  Future<ApiResult<void>> submitReview(String contestId) =>
      teacherGuard(() => _api.post('/contests/$contestId/submit-review'));

  @override
  Future<ApiResult<void>> delete(String contestId) =>
      teacherGuard(() => _api.delete('/contests/$contestId'));
}
