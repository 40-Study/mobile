import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';

part 'student_stats_model.freezed.dart';
part 'student_stats_model.g.dart';

@freezed
abstract class StudentStatsModel with _$StudentStatsModel {
  const StudentStatsModel._();

  const factory StudentStatsModel({
    @Default(0) int level,
    @JsonKey(name: 'total_points') @Default(0) int currentXp,
    // level_progress: % trong cấp hiện tại (0–99), backend suy từ total_points.
    @JsonKey(name: 'level_progress') @Default(0) int levelProgressPercent,
    @JsonKey(name: 'current_streak') @Default(0) int streakDays,
    @JsonKey(name: 'total_courses') @Default(0) int totalCourses,
    @JsonKey(name: 'courses_completed') @Default(0) int completedCourses,
    @JsonKey(name: 'total_lessons') @Default(0) int totalLessons,
    @JsonKey(name: 'lessons_completed') @Default(0) int completedLessons,
    @JsonKey(name: 'total_quiz_score') @Default(0) double totalQuizScore,
    @JsonKey(name: 'total_study_time_minutes')
    @Default(0)
    int totalStudyMinutes,
    // 7 ngày gần nhất (cuối = hôm nay giờ VN); sai shape/hồ sơ rút gọn → [].
    @JsonKey(name: 'weekly_study_minutes', fromJson: weeklyStudyMinutesFrom)
    @Default(<int>[])
    List<int> weeklyStudyMinutes,
  }) = _StudentStatsModel;

  // Convert minutes to hours for display
  double get totalStudyHours => totalStudyMinutes / 60.0;

  /// Level progress percent clamped to 0..100 (phần trăm trong cấp).
  int get levelProgressClamped => levelProgressPercent.clamp(0, 100);

  /// Level progress ratio 0.0..1.0 cho thanh tiến độ.
  double get levelProgressRatio => levelProgressClamped / 100.0;

  /// Level hiển thị: backend mặc định 1, model mặc định 0 khi thiếu dữ liệu.
  int get displayLevel => level > 0 ? level : 1;

  factory StudentStatsModel.fromJson(Map<String, dynamic> json) =>
      _$StudentStatsModelFromJson(json);
}
