import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/student_stats_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/features/student/presentation/achievement/widgets/academic_honor_overview_card.dart';

void main() {
  group('AcademicHonorOverviewCard & OverviewStatistics Test Suite', () {
    testWidgets('renders correctly with default stats and level 1 title', (
      tester,
    ) async {
      const stats = StudentStatsModel(
        level: 1,
        currentXp: 350,
        levelProgressPercent: 70,
        streakDays: 7,
        totalStudyMinutes: 240, // 4 hours
        completedLessons: 12,
        totalLessons: 20,
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: const Scaffold(
            body: AcademicHonorOverviewCard(stats: stats, earnedBadgesCount: 3),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tầng 1: Vị thế & Tiến trình
      expect(find.text('Tân Khoa Nhập Môn'), findsOneWidget);
      expect(find.text('350 XP tích lũy'), findsOneWidget);
      expect(find.text('CẤP ĐỘ 1'), findsOneWidget);
      expect(find.text('Tiến độ lên cấp 2'), findsOneWidget);
      // level_progress = 70 (%), không có mẫu số XP bịa.
      expect(find.text('70%'), findsOneWidget);
      expect(find.textContaining('XP nữa'), findsNothing);

      // Tầng 2: 4 Micro Pods
      expect(find.text('7'), findsOneWidget); // Streak
      expect(find.text('4'), findsOneWidget); // Study hours (240 / 60)
      expect(find.text('12'), findsOneWidget); // Completed lessons
      expect(
        find.text('3'),
        findsOneWidget,
      ); // Badges earned (not hardcoded 18!)
    });

    testWidgets('AcademicHonorOverviewCard renders level 2 properly', (
      tester,
    ) async {
      const stats = StudentStatsModel(
        level: 2,
        currentXp: 800,
        levelProgressPercent: 70,
        streakDays: 14,
        totalStudyMinutes: 480, // 8 hours
        completedLessons: 18,
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: const Scaffold(
            body: AcademicHonorOverviewCard(stats: stats, earnedBadgesCount: 6),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tân Khoa Nhập Môn'), findsOneWidget);
      expect(find.text('CẤP ĐỘ 2'), findsOneWidget);
      expect(find.text('8'), findsOneWidget); // Study hours
      expect(find.text('6'), findsOneWidget); // Badges count
    });

    testWidgets('dynamic academic titles resolve properly across levels', (
      tester,
    ) async {
      expect(
        AcademicHonorOverviewCard.resolveAcademicTitle(1),
        'Tân Khoa Nhập Môn',
      );
      expect(
        AcademicHonorOverviewCard.resolveAcademicTitle(2),
        'Tân Khoa Nhập Môn',
      );
      expect(
        AcademicHonorOverviewCard.resolveAcademicTitle(3),
        'Học Giả Tiến Bộ',
      );
      expect(
        AcademicHonorOverviewCard.resolveAcademicTitle(4),
        'Học Giả Tiến Bộ',
      );
      expect(
        AcademicHonorOverviewCard.resolveAcademicTitle(5),
        'Học Giả Tinh Hoa',
      );
      expect(
        AcademicHonorOverviewCard.resolveAcademicTitle(6),
        'Học Giả Tinh Hoa',
      );
      expect(
        AcademicHonorOverviewCard.resolveAcademicTitle(7),
        'Học Viện Danh Dự',
      );
      expect(
        AcademicHonorOverviewCard.resolveAcademicTitle(8),
        'Học Viện Danh Dự',
      );
      expect(
        AcademicHonorOverviewCard.resolveAcademicTitle(9),
        'Đại Học Sĩ ForteX',
      );
      expect(
        AcademicHonorOverviewCard.resolveAcademicTitle(12),
        'Đại Học Sĩ ForteX',
      );
    });

    testWidgets('handles level_progress 100% cleanly', (tester) async {
      const stats = StudentStatsModel(
        level: 5,
        currentXp: 2000,
        levelProgressPercent: 100,
        streakDays: 30,
        totalStudyMinutes: 600,
        completedLessons: 25,
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: const Scaffold(
            body: AcademicHonorOverviewCard(
              stats: stats,
              earnedBadgesCount: 15,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Học Giả Tinh Hoa'), findsOneWidget);
      expect(find.text('CẤP ĐỘ 5'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);
    });

    testWidgets('renders cleanly on narrow 360px device without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const stats = StudentStatsModel(
        level: 6,
        currentXp: 3500,
        levelProgressPercent: 70,
        streakDays: 45,
        totalStudyMinutes: 1500, // 25 hours
        completedLessons: 60,
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: AcademicHonorOverviewCard(
                stats: stats,
                earnedBadgesCount: 20,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Học Giả Tinh Hoa'), findsOneWidget);
      expect(find.text('CẤP ĐỘ 6'), findsOneWidget);
      expect(find.text('45'), findsOneWidget);
      expect(find.text('25'), findsOneWidget);
      expect(find.text('60'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
    });
  });
}
