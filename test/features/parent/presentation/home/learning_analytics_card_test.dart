import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/models/parent_analytics_data.dart';
import 'package:study/features/parent/presentation/home/widgets/learning_analytics_card.dart';

void main() {
  group('LearningAnalyticsCard', () {
    Future<void> pump(
      WidgetTester tester, {
      ParentAnalyticsData? analytics,
      HomeSectionStatus status = HomeSectionStatus.success,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: LearningAnalyticsCard(
                analytics: analytics,
                analyticsList: [?analytics],
                selectedChildId: 'c1',
                status: status,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('should show real average without fake trend or insight', (
      tester,
    ) async {
      await pump(
        tester,
        analytics: const ParentAnalyticsData(
          childId: 'c1',
          childName: 'An',
          reportLabel: 'Điểm tổng kết · 2 lớp',
          averageScore: 7.5,
        ),
      );

      expect(find.text('7.5'), findsOneWidget);
      expect(find.text('Điểm tổng kết · 2 lớp'), findsOneWidget);
      expect(find.textContaining('+'), findsNothing);
      expect(find.text('Tiến bộ tốt'), findsNothing);
      expect(find.textContaining('tuần', findRichText: true), findsNothing);
      expect(
        find.textContaining('Chưa có nhận xét tự động', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('should render 0.0 average as a value', (tester) async {
      await pump(
        tester,
        analytics: const ParentAnalyticsData(
          childId: 'c1',
          childName: 'An',
          averageScore: 0,
        ),
      );

      expect(find.text('0.0'), findsOneWidget);
      expect(find.text('Chưa có dữ liệu điểm tổng kết'), findsNothing);
    });

    testWidgets('should show empty state when no data', (tester) async {
      await pump(tester);

      expect(find.text('Chưa có dữ liệu điểm tổng kết'), findsOneWidget);
    });

    testWidgets('should show error card on failure', (tester) async {
      await pump(tester, status: HomeSectionStatus.failure);

      expect(find.text('Không thể tải phân tích học tập'), findsOneWidget);
      expect(find.text('Chưa có dữ liệu điểm tổng kết'), findsNothing);
    });

    testWidgets('should show class grades with scale and no final score', (
      tester,
    ) async {
      await pump(
        tester,
        analytics: const ParentAnalyticsData(
          childId: 'c1',
          childName: 'An',
          reportLabel: 'Điểm đã chấm · 2 lớp',
          classGrades: [
            ParentClassGrade(
              className: 'Toán 6',
              score: 8.5,
              maxScore: 10,
              gradeCount: 2,
            ),
            ParentClassGrade(
              className: 'Văn 6',
              score: 40,
              maxScore: 50,
              gradeCount: 1,
            ),
          ],
        ),
      );

      expect(find.text('Toán 6'), findsOneWidget);
      expect(find.text('8.5/10'), findsOneWidget);
      expect(find.text('40.0/50'), findsOneWidget);
      expect(find.text('Điểm tổng kết'), findsOneWidget);
      expect(find.text('Chưa có dữ liệu'), findsOneWidget);
      expect(find.text('Điểm TB: '), findsNothing);
    });

    testWidgets('should label demo per report in all-children view', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: LearningAnalyticsCard(
                analytics: null,
                analyticsList: [
                  ParentAnalyticsData(
                    childId: 'real',
                    childName: 'An',
                    reportLabel: 'Báo cáo thật',
                    averageScore: 7.0,
                  ),
                  ParentAnalyticsData(
                    childId: 'demo',
                    childName: 'Minh',
                    reportLabel: 'Báo cáo mẫu',
                    averageScore: 8.4,
                    isPreview: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Danh sách lẫn thật + demo vẫn phải có nhãn demo đúng 1 báo cáo
      expect(find.text('Dữ liệu demo'), findsOneWidget);
      final demoBadge = find.text('Dữ liệu demo');
      final demoReport = find.ancestor(
        of: find.text('Báo cáo mẫu'),
        matching: find.byType(Column),
      );
      expect(
        find.descendant(of: demoReport.first, matching: demoBadge),
        findsOneWidget,
      );
    });

    testWidgets('should label preview analytics as demo', (tester) async {
      await pump(
        tester,
        analytics: const ParentAnalyticsData(
          childId: 'c1',
          childName: 'An',
          averageScore: 8.4,
          progressPercent: 15,
          insightText: 'Mẫu',
          isPreview: true,
        ),
      );

      expect(find.text('Dữ liệu demo'), findsOneWidget);
      expect(find.text('(+15%)'), findsOneWidget);
    });
  });
}
