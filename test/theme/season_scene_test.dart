// Header Trang chủ: cảnh mùa + Owly chỉ hiện khi đã chọn chủ đề mùa.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/presentation/widgets/student_tab_header.dart';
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
}
