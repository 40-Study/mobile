import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/student_stats_model.dart';

void main() {
  test('map UserStatsDTO: level_progress là % trong cấp', () {
    final m = StudentStatsModel.fromJson({
      'total_points': 1850,
      'level': 4,
      'level_progress': 70,
      'current_streak': 3,
      'total_study_time_minutes': 125,
    });
    expect(m.currentXp, 1850);
    expect(m.level, 4);
    expect(m.levelProgressPercent, 70);
    expect(m.levelProgressRatio, closeTo(0.7, 1e-9));
    expect(m.totalStudyMinutes, 125);
    // Backend không trả weekly_study_hours → null (UI hiện trạng thái rỗng).
    expect(m.weeklyStudyHours, isNull);
  });

  test('clamp % và level mặc định', () {
    const m = StudentStatsModel(levelProgressPercent: -5);
    expect(m.levelProgressClamped, 0);
    expect(m.displayLevel, 1);
    expect(
      const StudentStatsModel(levelProgressPercent: 150).levelProgressRatio,
      1.0,
    );
  });
}
