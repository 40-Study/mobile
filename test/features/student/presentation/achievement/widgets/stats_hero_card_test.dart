import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/student_stats_model.dart';
import 'package:study/features/student/presentation/achievement/widgets/stats_hero_card.dart';

import '../achievement_test_app.dart';

void main() {
  const stats = StudentStatsModel(
    level: 3,
    currentXp: 1250,
    levelProgressPercent: 40,
    streakDays: 5,
    completedCourses: 2,
    totalStudyMinutes: 180,
  );

  testWidgets('thanh XP theo level_progress %, không có mẫu số XP (vi)', (
    tester,
  ) async {
    await tester.pumpWidget(
      achievementTestApp(const StatsHeroCard(stats: stats)),
    );

    expect(find.text('Cấp độ 3'), findsOneWidget);
    expect(find.text('Đã hoàn thành 40% cấp 3'), findsOneWidget);
    expect(find.text('1250 XP'), findsOneWidget);
    expect(find.textContaining('/'), findsNothing);
    expect(find.textContaining('để lên cấp'), findsNothing);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(0.4, 1e-9));
  });

  testWidgets('tiếng Anh + 100%', (tester) async {
    await tester.pumpWidget(
      achievementTestApp(
        const StatsHeroCard(
          stats: StudentStatsModel(level: 2, levelProgressPercent: 100),
        ),
        locale: const Locale('en'),
      ),
    );
    expect(find.text('Level 2'), findsOneWidget);
    expect(find.text('Current level goal completed!'), findsOneWidget);
    expect(find.text('day streak'), findsOneWidget);
  });
}
