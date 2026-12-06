import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/stats_api.dart';

/// Thống kê giáo viên: buổi live, bài kiểm tra, video (bọc `stats_api.dart`).
abstract class TeacherStatsRepository {
  Future<ApiResult<List<TeacherStatsOption>>> liveSessions();

  Future<ApiResult<TeacherLiveStats>> liveStats(String sessionId);

  Future<ApiResult<List<TeacherStatsOption>>> quizzes();

  Future<ApiResult<TeacherQuizStats>> quizStats(String quizId);

  Future<ApiResult<List<TeacherStatsOption>>> courses();

  Future<ApiResult<List<TeacherStatsOption>>> lessons(String courseId);

  Future<ApiResult<TeacherRewindHeatmap>> rewindHeatmap(
    String courseId,
    String lessonId,
  );
}
