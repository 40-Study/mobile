import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/student_stats_model.dart';
import 'package:study/features/student/presentation/home/widgets/weekly_achievement_card.dart';
import 'package:study/l10n/app_localizations.dart';

Widget _app(Widget child, {Locale locale = const Locale('vi')}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: locale,
  home: Scaffold(body: child),
);

void main() {
  const stats = StudentStatsModel(
    level: 4,
    currentXp: 1850,
    levelProgressPercent: 70,
    streakDays: 3,
  );

  testWidgets('XP theo level_progress %, không "X/Y XP" bịa (vi)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const WeeklyAchievementCard(stats: stats, earnedBadgeCount: 2)),
    );

    expect(find.text('Chuỗi học 3 ngày'), findsOneWidget);
    expect(find.text('2 huy hiệu đã mở khóa'), findsOneWidget);
    expect(find.text('Cấp độ 4'), findsOneWidget);
    expect(find.text('1850 XP • 70%'), findsOneWidget);
    expect(find.textContaining('/'), findsNothing);
    expect(find.text('T2'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(0.7, 1e-9));
  });

  testWidgets('tiếng Anh', (tester) async {
    await tester.pumpWidget(
      _app(
        const WeeklyAchievementCard(stats: stats, earnedBadgeCount: 1),
        locale: const Locale('en'),
      ),
    );
    expect(find.text('3-day learning streak'), findsOneWidget);
    expect(find.text('1 badge unlocked'), findsOneWidget);
    expect(find.text('Level 4'), findsOneWidget);
    expect(find.text('Mon'), findsOneWidget);
  });
}
