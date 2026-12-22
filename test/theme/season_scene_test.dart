// Header Trang chủ: cảnh mùa + Owly chỉ hiện khi đã chọn chủ đề mùa.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_sheet.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/presentation/widgets/parent_top_bar.dart';
import 'package:study/features/student/presentation/widgets/student_tab_header.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_top_bar.dart';
import 'package:study/theme/theme.dart';

import '../integration/student/support/student_it_harness.dart';

Widget _header(AppThemeVariant variant, {ThemeMode mode = ThemeMode.light}) {
  return studentApp(
    Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: StudentTabHeader(
              title: 'Chào buổi sáng',
              onMenuTap: () {},
              onSearchTap: () {},
              onNotificationTap: () {},
              notificationCount: 0,
              showSeasonScene: true,
            ),
          ),
        ],
      ),
    ),
    themeMode: mode,
    variant: variant,
  );
}

/// Trang chủ phụ huynh: hero (thanh trên + 3 số) + tấm trắng.
Widget _parentHome(
  AppThemeVariant variant, {
  ThemeMode mode = ThemeMode.light,
  bool showSeasonScene = true,
  double textScale = 1,
}) {
  return studentApp(
    MediaQuery.withClampedTextScaling(
      minScaleFactor: textScale,
      maxScaleFactor: textScale,
      child: ParentTheme(
        child: Scaffold(
          body: ParentTabScaffold(
            showSeasonScene: showSeasonScene,
            hero: ParentTabHero(
              topBar: ParentTopBar(
                title: 'Chào buổi sáng',
                eyebrow: 'Thứ Hai, 21/12',
                onMenuTap: () {},
                onSearchTap: () {},
                onNotificationTap: () {},
              ),
              stats: const [
                ParentHeroStat(value: '92%', label: 'Chuyên cần'),
                ParentHeroStat(value: '8.5', label: 'Điểm TB'),
                ParentHeroStat(
                  value: '1',
                  label: 'Quá hạn',
                  tone: ParentTone.danger,
                ),
              ],
            ),
            sheetChildren: const [Text('Buổi tiếp theo')],
          ),
        ),
      ),
    ),
    themeMode: mode,
    variant: variant,
  );
}

/// Thanh trên giáo viên (tab Hôm nay khi [showSeasonScene]).
Widget _teacherBar(
  AppThemeVariant variant, {
  ThemeMode mode = ThemeMode.light,
  bool showSeasonScene = true,
  double textScale = 1,
}) {
  return studentApp(
    MediaQuery.withClampedTextScaling(
      minScaleFactor: textScale,
      maxScaleFactor: textScale,
      child: Scaffold(
        body: Column(
          children: [
            TeacherTopBar(
              title: 'Chào cô Lan',
              eyebrow: 'T2 · 21/12',
              workplaceLabel: 'Trung tâm Ánh Dương',
              onMenuTap: () {},
              onMessagesTap: () {},
              onNotificationsTap: () {},
              onAssistantTap: () {},
              showSeasonScene: showSeasonScene,
            ),
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    ),
    themeMode: mode,
    variant: variant,
  );
}

void main() {
  testWidgets('classic keeps the role band and shows no scene', (tester) async {
    await tester.pumpWidget(_header(AppThemeVariant.classic));
    await tester.pump();
    expect(find.byType(SeasonScene), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final variant in AppThemeVariant.values.where((v) => v.isSeasonal)) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        '${variant.name} ${mode.name} paints the scene and animates',
        (tester) async {
          await tester.pumpWidget(_header(variant, mode: mode));
          // Cảnh lặp vô hạn: pump theo thời lượng, không pumpAndSettle
          await tester.pump(const Duration(seconds: 2));
          await tester.pump(const Duration(seconds: 17));
          expect(find.byType(SeasonScene), findsOneWidget);
          expect(find.text('Chào buổi sáng'), findsOneWidget);
          expect(
            tester.getSize(find.byType(StudentTabHeader)).height,
            greaterThanOrEqualTo(206),
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('reduced motion keeps the scene still', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(_header(AppThemeVariant.spring));
    await tester.pump();
    // Không còn frame nào được lên lịch khi giảm chuyển động
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.byType(SeasonScene), findsOneWidget);
  });

  group('parent home hero', () {
    testWidgets('classic keeps the teal hero and shows no scene', (
      tester,
    ) async {
      await tester.pumpWidget(_parentHome(AppThemeVariant.classic));
      await tester.pump();
      expect(find.byType(SeasonScene), findsNothing);
      expect(find.byType(ParentSeasonScope), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('other tabs (flag off) show no scene in a seasonal theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        _parentHome(AppThemeVariant.winter, showSeasonScene: false),
      );
      await tester.pump();
      expect(find.byType(SeasonScene), findsNothing);
    });

    for (final variant in AppThemeVariant.values.where((v) => v.isSeasonal)) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('${variant.name} ${mode.name} paints the scene', (
          tester,
        ) async {
          await tester.pumpWidget(_parentHome(variant, mode: mode));
          await tester.pump(const Duration(seconds: 2));
          expect(find.byType(SeasonScene), findsOneWidget);
          expect(find.text('Chào buổi sáng'), findsOneWidget);
          expect(
            tester.getSize(find.byKey(const Key('parent_tab_hero'))).height,
            greaterThanOrEqualTo(206),
          );
          // Chữ hero theo màu chữ trên nền trời, không còn trắng trên teal
          final decor = Theme.of(
            tester.element(find.text('Chào buổi sáng')),
          ).extension<SeasonDecor>()!;
          final title = tester.widget<Text>(find.text('Chào buổi sáng'));
          expect(title.style?.color, decor.onSky);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('large text over the scene does not overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _parentHome(AppThemeVariant.autumn, textScale: 2),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SeasonScene), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('teacher top bar', () {
    testWidgets('classic keeps the accent band and shows no scene', (
      tester,
    ) async {
      await tester.pumpWidget(_teacherBar(AppThemeVariant.classic));
      await tester.pump();
      expect(find.byType(SeasonScene), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('other tabs (flag off) show no scene in a seasonal theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        _teacherBar(AppThemeVariant.summer, showSeasonScene: false),
      );
      await tester.pump();
      expect(find.byType(SeasonScene), findsNothing);
    });

    for (final variant in AppThemeVariant.values.where((v) => v.isSeasonal)) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('${variant.name} ${mode.name} paints the scene', (
          tester,
        ) async {
          await tester.pumpWidget(_teacherBar(variant, mode: mode));
          await tester.pump(const Duration(seconds: 2));
          expect(find.byType(SeasonScene), findsOneWidget);
          expect(
            tester.getSize(find.byType(TeacherTopBar)).height,
            greaterThanOrEqualTo(206),
          );
          final decor = Theme.of(
            tester.element(find.text('Chào cô Lan')),
          ).extension<SeasonDecor>()!;
          final title = tester.widget<Text>(find.text('Chào cô Lan'));
          expect(title.style?.color, decor.onSky);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('large text over the scene does not overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _teacherBar(AppThemeVariant.spring, textScale: 2),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SeasonScene), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
