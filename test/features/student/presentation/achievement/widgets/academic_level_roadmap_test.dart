import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/student_stats_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/features/student/presentation/achievement/widgets/academic_level_roadmap.dart';
import 'package:study/features/student/presentation/achievement/widgets/overview_statistics.dart';

void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));
  group('AcademicLevelRoadmap Test Suite', () {
    testWidgets(
      'renders RPG progression track with Lv.1 to Lv.5 waypoints cleanly',
      (tester) async {
        const stats = StudentStatsModel(
          level: 4,
          currentXp: 1850,
          levelProgressPercent: 70,
          streakDays: 12,
          totalStudyMinutes: 120, // 2 hours
          completedLessons: 10,
          totalLessons: 20,
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: const Scaffold(
              body: SingleChildScrollView(
                child: AcademicLevelRoadmap(
                  stats: stats,
                  earnedBadgesCount: 4,
                  enableAnimation: false,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Header Mở thoáng
        expect(find.text('Hành trình học thuật'), findsOneWidget);
        expect(find.text('Lộ trình cấp độ'), findsOneWidget);
        expect(find.text('Đang diễn ra'), findsOneWidget);

        // Tầng 1: Dải Waypoints Bản đồ Cấp độ
        expect(find.text('Lv.1'), findsOneWidget);
        expect(find.text('Lv.2'), findsOneWidget);
        expect(find.text('Lv.3'), findsOneWidget);
        expect(find.text('Lv.4'), findsOneWidget);
        expect(find.text('Lv.5'), findsOneWidget);

        expect(find.text('Tân khoa'), findsOneWidget);
        expect(find.text('Tinh thông'), findsOneWidget);
        expect(find.text('Tiến bộ'), findsOneWidget);
        expect(find.text('Vững vàng'), findsOneWidget);
        expect(find.text('Tinh hoa'), findsOneWidget);

        // Tầng 2: Hero Zenith Core
        expect(find.text('Học giả vững vàng'), findsOneWidget);
        expect(find.text('Cấp 4'), findsOneWidget);
        expect(find.text('1,850'), findsOneWidget);
        expect(find.text('XP'), findsOneWidget);
        expect(find.text('4 huy hiệu'), findsOneWidget);

        // Thanh năng lượng thủy dịch XP chính xác 70%
        expect(find.text('Tiến độ lên cấp 5'), findsOneWidget);
        expect(find.textContaining('/ 500 XP'), findsNothing);
        expect(find.text('70%'), findsOneWidget);

        // Dòng thôi thúc hành động
        expect(find.text('Đã hoàn thành 70% cấp 4'), findsOneWidget);
        expect(find.textContaining('XP nữa'), findsNothing);

        // Tầng 3: Satellite Metric Pods
        expect(find.text('12 ngày'), findsOneWidget);
        expect(find.text('Chuỗi ngày học'), findsOneWidget);
        expect(find.text('2 giờ'), findsOneWidget);
        expect(find.text('Đã học'), findsOneWidget);
        expect(find.text('10 bài'), findsOneWidget);
        expect(find.text('Đã hoàn thành'), findsOneWidget);
      },
    );

    testWidgets('OverviewStatistics legacy wrapper delegates properly', (
      tester,
    ) async {
      const stats = StudentStatsModel(
        level: 4,
        currentXp: 1850,
        levelProgressPercent: 70,
        streakDays: 12,
        totalStudyMinutes: 120,
        completedLessons: 10,
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: OverviewStatistics(
                stats: stats,
                earnedBadgesCount: 4,
                enableAnimation: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Học giả vững vàng'), findsOneWidget);
      expect(find.text('Cấp 4'), findsOneWidget);
      expect(find.text('1,850'), findsOneWidget);
      expect(find.text('70%'), findsOneWidget);
      expect(find.text('12 ngày'), findsOneWidget);
    });

    test('LevelProgressData dùng level + level_progress (%) từ backend', () {
      // Không tự suy cấp/XP theo quy ước 500 XP/cấp.
      const stats0 = StudentStatsModel(level: 1, currentXp: 0);
      final p0 = LevelProgressData.fromStats(stats0);
      expect(p0.currentLevel, 1);
      expect(p0.progressRatio, 0.0);
      expect(p0.progressPercent, 0);

      const stats1850 = StudentStatsModel(
        level: 4,
        currentXp: 1850,
        levelProgressPercent: 30,
      );
      final p1850 = LevelProgressData.fromStats(stats1850);
      expect(p1850.currentLevel, 4);
      expect(p1850.totalXp, 1850);
      expect(p1850.progressPercent, 30);
      expect(p1850.progressRatio, closeTo(0.3, 1e-9));

      // Level 0 (thiếu dữ liệu) → hiển thị cấp 1; % vượt biên bị clamp.
      const statsOver = StudentStatsModel(levelProgressPercent: 140);
      final pOver = LevelProgressData.fromStats(statsOver);
      expect(pOver.currentLevel, 1);
      expect(pOver.progressPercent, 100);
      expect(pOver.progressRatio, 1.0);

      // Dynamic titles verification
      expect(
        LevelProgressData.resolveAcademicTitle(vi, 1),
        'Tân khoa nhập môn',
      );
      expect(
        LevelProgressData.resolveAcademicTitle(vi, 2),
        'Tân khoa tinh thông',
      );
      expect(LevelProgressData.resolveAcademicTitle(vi, 3), 'Học giả tiến bộ');
      expect(
        LevelProgressData.resolveAcademicTitle(vi, 4),
        'Học giả vững vàng',
      );
      expect(LevelProgressData.resolveAcademicTitle(vi, 5), 'Học giả tinh hoa');
      expect(LevelProgressData.resolveAcademicTitle(vi, 6), 'Học viện danh dự');
      expect(LevelProgressData.resolveAcademicTitle(vi, 7), 'Học sĩ uyên bác');
      expect(
        LevelProgressData.resolveAcademicTitle(vi, 8),
        'Học sĩ tinh thông',
      );
      expect(
        LevelProgressData.resolveAcademicTitle(vi, 9),
        'Đại học sĩ ForteX',
      );
      // Locale en phải dịch, không còn tiếng Việt cứng
      final en = lookupAppLocalizations(const Locale('en'));
      expect(LevelProgressData.resolveAcademicTitle(en, 1), 'Novice Scholar');
      expect(LevelProgressData.resolveShortTitle(en, 9), 'Scholar');
    });

    testWidgets(
      'renders cleanly on narrow 360px screen without any RenderFlex overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const stats = StudentStatsModel(
          level: 5,
          currentXp: 2200,
          levelProgressPercent: 70,
          streakDays: 30,
          totalStudyMinutes: 900,
          completedLessons: 45,
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: const Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: AcademicLevelRoadmap(
                  stats: stats,
                  earnedBadgesCount: 14,
                  enableAnimation: false,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Học giả tinh hoa'), findsOneWidget);
        expect(find.text('Cấp 5'), findsOneWidget);
        expect(find.text('30 ngày'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders Ambient Honor Canvas with high contrast grading in Light Mode and preserves Dark Mode',
      (tester) async {
        const stats = StudentStatsModel(
          level: 4,
          currentXp: 1850,
          levelProgressPercent: 70,
          streakDays: 12,
          totalStudyMinutes: 120,
          completedLessons: 10,
        );

        // 1. Kiểm thử trên Light Mode
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            theme: ThemeData.light(),
            home: const Scaffold(
              body: SingleChildScrollView(
                child: AcademicLevelRoadmap(
                  stats: stats,
                  earnedBadgesCount: 4,
                  enableAnimation: false,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Kiểm tra đầy đủ nội dung trên Light Mode
        expect(find.text('Học giả vững vàng'), findsOneWidget);
        expect(find.text('Cấp 4'), findsOneWidget);
        expect(find.text('1,850'), findsOneWidget);
        expect(find.text('12 ngày'), findsOneWidget);
        expect(find.text('2 giờ'), findsOneWidget);
        expect(find.text('10 bài'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // 2. Kiểm thử trên Dark Mode
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            theme: ThemeData.dark(),
            home: const Scaffold(
              body: SingleChildScrollView(
                child: AcademicLevelRoadmap(
                  stats: stats,
                  earnedBadgesCount: 4,
                  enableAnimation: false,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Học giả vững vàng'), findsOneWidget);
        expect(find.text('Cấp 4'), findsOneWidget);
        expect(find.text('1,850'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
