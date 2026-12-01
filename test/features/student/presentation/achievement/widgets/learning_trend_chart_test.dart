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

    testWidgets('có dữ liệu thật → nhãn ngày kết thúc ở hôm nay (giờ VN)', (
      tester,
    ) async {
      const stats = StudentStatsModel(
        totalStudyMinutes: 60,
        weeklyStudyMinutes: [10, 0, 20, 0, 0, 30, 200],
      );
      // 20:00 UTC thứ Ba = 03:00 thứ Tư giờ VN
      final now = DateTime.utc(2026, 12, 1, 20);
      await tester.pumpWidget(
        achievementTestApp(LearningTrendChart(stats: stats, now: now)),
      );
      expect(find.byKey(const ValueKey('learning_trend_empty')), findsNothing);
      final labels = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(Row).last,
              matching: find.byType(Text),
            ),
          )
          .map((t) => t.data)
          .toList();
      expect(labels, ['T5', 'T6', 'T7', 'CN', 'T2', 'T3', 'T4']);
      // Trục y nới theo max (200 phút), không cắt ở 150
      expect(find.text('210 phút'), findsOneWidget);

      await tester.pumpWidget(
        achievementTestApp(
          LearningTrendChart(stats: stats, now: now),
          locale: const Locale('en'),
        ),
      );
      await tester.pump();
      expect(find.text('Wed'), findsOneWidget);
      expect(find.text('Thu'), findsOneWidget);
    });

    testWidgets('mảng rỗng cũng là trạng thái rỗng', (tester) async {
      await tester.pumpWidget(
        achievementTestApp(
          const LearningTrendChart(
            stats: StudentStatsModel(weeklyStudyMinutes: []),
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
