import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/student_stats_model.dart';
import 'package:study/features/student/presentation/achievement/widgets/learning_trend_chart.dart';

import '../achievement_test_app.dart';

void main() {
  group('LearningTrendChart', () {
    testWidgets(
      'không có weekly data → trạng thái rỗng, không vẽ số giả (vi)',
      (tester) async {
        await tester.pumpWidget(
          achievementTestApp(
            const LearningTrendChart(
              stats: StudentStatsModel(totalStudyMinutes: 135),
            ),
          ),
        );

        expect(
          find.byKey(const ValueKey('learning_trend_empty')),
          findsOneWidget,
        );
        expect(find.text('Chưa có dữ liệu học theo tuần'), findsOneWidget);
        expect(find.text('Tổng thời gian học: 135 phút'), findsOneWidget);
        // Không còn nhãn ngày / trục giả khi không có dữ liệu.
        expect(find.text('T2'), findsNothing);
        expect(find.text('120 phút'), findsNothing);
        expect(find.text('7 ngày qua'), findsNothing);
      },
    );

    testWidgets('empty state tiếng Anh', (tester) async {
      await tester.pumpWidget(
        achievementTestApp(
          const LearningTrendChart(stats: StudentStatsModel()),
          locale: const Locale('en'),
        ),
      );

      expect(find.text('No weekly study data yet'), findsOneWidget);
      expect(find.text('Total study time: 0 min'), findsOneWidget);
    });

    testWidgets('có dữ liệu thật → vẽ biểu đồ, nhãn ngày qua l10n', (
      tester,
    ) async {
      const stats = StudentStatsModel(
        totalStudyMinutes: 60,
        weeklyStudyHours: [10, 0, 20, 0, 0, 30, 0],
      );
      await tester.pumpWidget(
        achievementTestApp(const LearningTrendChart(stats: stats)),
      );
      expect(find.byKey(const ValueKey('learning_trend_empty')), findsNothing);
      expect(find.text('T2'), findsOneWidget);
      expect(find.text('CN'), findsOneWidget);

      await tester.pumpWidget(
        achievementTestApp(
          const LearningTrendChart(stats: stats),
          locale: const Locale('en'),
        ),
      );
      await tester.pump();
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Sun'), findsOneWidget);
    });

    testWidgets('mảng rỗng cũng là trạng thái rỗng', (tester) async {
      await tester.pumpWidget(
        achievementTestApp(
          const LearningTrendChart(
            stats: StudentStatsModel(weeklyStudyHours: []),
          ),
        ),
      );
      expect(
        find.byKey(const ValueKey('learning_trend_empty')),
        findsOneWidget,
      );
    });
  });
}
