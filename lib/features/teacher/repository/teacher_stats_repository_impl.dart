import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/stats_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_stats_repository.dart';

class TeacherStatsRepositoryImpl implements TeacherStatsRepository {
  TeacherStatsRepositoryImpl(this._api);

  final TeacherApi _api;

  @override
  Future<ApiResult<List<TeacherStatsOption>>> liveSessions() =>
      teacherGuard(() => teacherStatsLiveSessions(_api));

  @override
  Future<ApiResult<TeacherLiveStats>> liveStats(String sessionId) =>
      teacherGuard(() => teacherLiveStats(_api, sessionId));

  @override
  Future<ApiResult<List<TeacherStatsOption>>> quizzes() =>
      teacherGuard(() => teacherStatsQuizzes(_api));

  @override
  Future<ApiResult<TeacherQuizStats>> quizStats(String quizId) =>
      teacherGuard(() => teacherQuizStats(_api, quizId));

  @override
  Future<ApiResult<List<TeacherStatsOption>>> courses() =>
      teacherGuard(() => teacherStatsCourses(_api));

  @override
  Future<ApiResult<List<TeacherStatsOption>>> lessons(String courseId) =>
      teacherGuard(() => teacherStatsLessons(_api, courseId));

  @override
  Future<ApiResult<TeacherRewindHeatmap>> rewindHeatmap(
    String courseId,
    String lessonId,
  ) => teacherGuard(() => teacherRewindHeatmap(_api, courseId, lessonId));
}
