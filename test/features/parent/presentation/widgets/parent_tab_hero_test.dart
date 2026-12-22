import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/presentation/widgets/widgets.dart';

import '../../../../support/app_fonts.dart';
import 'parent_widget_harness.dart';

Widget _hero({List<ParentHeroStat>? stats, VoidCallback? onTap}) => Scaffold(
  body: ListView(
    children: [
      ParentTabHero(
        topBar: ParentTopBar(
          title: 'Chào chị Nguyễn Thị Lan Hương',
          eyebrow: 'Thứ Tư, 2/12',
          onMenuTap: () {},
          onSearchTap: () {},
          onNotificationTap: () {},
        ),
        stats:
            stats ??
            [
              ParentHeroStat(
                key: const Key('stat_att'),
                value: '92%',
                label: 'Chuyên cần',
                onTap: onTap,
              ),
              const ParentHeroStat(value: '8,1', label: 'Điểm trung bình'),
              const ParentHeroStat(
                value: '1',
                label: 'Quá hạn',
                tone: ParentTone.danger,
              ),
            ],
      ),
    ],
  ),
);

void main() {
  group('ParentTabHero', () {
    setUpAll(loadAppFonts);

    for (final (width, scale) in parentLayoutMatrix) {
      testWidgets('should not overflow at ${width}dp text x$scale', (
        tester,
      ) async {
        await pumpParentWidget(tester, _hero(), width: width, textScale: scale);
        expect(tester.takeException(), isNull);
        expect(find.text('92%'), findsOneWidget);
      });
    }

    testWidgets('should paint flat teal with light status bar and hero bar', (
      tester,
    ) async {
      await pumpParentWidget(tester, _hero());
      final box = tester.widget<ColoredBox>(
        find.byKey(const Key('parent_tab_hero')),
      );
      expect(box.color, const Color(0xFF0F7A6E));
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
      );
      expect(region.value, SystemUiOverlayStyle.light);
      // Nút 34×34 nền trắng 14%
      expect(
        tester.getSize(find.byKey(const Key('parent_top_bar_search'))),
        const Size(34, 34),
      );
      final title = tester.widget<Text>(
        find.text('Chào chị Nguyễn Thị Lan Hương'),
      );
      expect(title.style?.color, Colors.white);
    });

    testWidgets('should color danger stat and fall back to dash', (
      tester,
    ) async {
      await pumpParentWidget(
        tester,
        _hero(
          stats: const [
            ParentHeroStat(value: null, label: 'Điểm TB'),
            ParentHeroStat(
              value: '1',
              label: 'Quá hạn',
              tone: ParentTone.danger,
            ),
            ParentHeroStat(value: '2', label: 'Vắng', tone: ParentTone.warning),
          ],
        ),
      );
      expect(find.text('—'), findsOneWidget);
      // Màu cảnh báo suy từ theme hiện tại, không còn hằng số
      final hero = ParentHeroColors.of(tester.element(find.text('1')));
      expect(tester.widget<Text>(find.text('1')).style?.color, hero.danger);
      expect(tester.widget<Text>(find.text('2')).style?.color, hero.warning);
      expect(hero.danger, isNot(hero.foreground));
      expect(hero.warning, isNot(hero.foreground));
      final num = tester.widget<Text>(find.text('—'));
      expect(num.style?.fontSize, 30);
      expect(num.style?.fontWeight, FontWeight.w900);
    });

    testWidgets('should call onTap when stat tapped', (tester) async {
      var taps = 0;
      await pumpParentWidget(tester, _hero(onTap: () => taps++));
      await tester.tap(find.byKey(const Key('stat_att')));
      expect(taps, 1);
    });

    testWidgets('should use primaryContainer background in dark mode', (
      tester,
    ) async {
      await pumpParentWidget(tester, _hero(), brightness: Brightness.dark);
      final box = tester.widget<ColoredBox>(
        find.byKey(const Key('parent_tab_hero')),
      );
      expect(box.color, const Color(0xFF164B44));
      expect(
        tester.widget<Text>(find.text('92%')).style?.color,
        const Color(0xFFCFF5EC),
      );
    });

    testWidgets('should render custom child instead of stats', (tester) async {
      await pumpParentWidget(
        tester,
        const Scaffold(
          body: ParentTabHero(
            topBar: ParentTopBar(title: 'Tài khoản', showChildBar: false),
            stats: [ParentHeroStat(value: '9', label: 'x')],
            child: Text('Chị Lan'),
          ),
        ),
      );
      expect(find.text('Chị Lan'), findsOneWidget);
      expect(find.text('9'), findsNothing);
    });
  });
}
