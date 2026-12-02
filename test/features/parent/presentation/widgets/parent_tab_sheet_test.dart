import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/presentation/widgets/widgets.dart';

import '../../../../support/app_fonts.dart';
import 'parent_widget_harness.dart';

const _stats = [
  ParentHeroStat(value: '4', label: 'Buổi tuần này'),
  ParentHeroStat(value: '92%', label: 'Chuyên cần'),
  ParentHeroStat(value: '1', label: 'Vắng chưa phép', tone: ParentTone.warning),
];

Widget _scaffold({RefreshCallback? onRefresh, int rows = 3}) => Scaffold(
  body: ParentTabScaffold(
    hero: const ParentTabHero(
      topBar: ParentTopBar(title: 'Lịch học', eyebrow: 'Tuần 30/11 – 06/12'),
      stats: _stats,
    ),
    onRefresh: onRefresh,
    sheetChildren: [
      const ParentSectionHeader('Hôm nay · Thứ Tư 02/12'),
      for (var i = 0; i < rows; i++)
        ParentStatusRow(
          key: Key('row_$i'),
          leading: const ParentTimeCell(start: '19:00', end: '20:30'),
          title: 'Toán 9A',
          subtitle: 'Phòng 203 · Cô Hạnh',
          tone: ParentTone.info,
        ),
    ],
  ),
);

void main() {
  group('ParentTabScaffold', () {
    setUpAll(loadAppFonts);

    for (final (width, scale) in parentLayoutMatrix) {
      testWidgets('should not overflow at ${width}dp text x$scale', (
        tester,
      ) async {
        await pumpParentWidget(
          tester,
          _scaffold(rows: 12),
          width: width,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        // Cuộn cả hero cùng tấm
        await tester.drag(
          find.byKey(const Key('parent_tab_scroll')),
          const Offset(0, -400),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('should overlap sheet 30dp onto hero bottom padding 44', (
      tester,
    ) async {
      await pumpParentWidget(tester, _scaffold());
      final heroRect = tester.getRect(find.byKey(const Key('parent_tab_hero')));
      final statBottom = tester.getRect(find.text('Buổi tuần này')).bottom;
      // Vùng teal lộ 14dp dưới số; tấm bắt đầu ngay sau
      expect(heroRect.bottom - statBottom, closeTo(44 - 30, 0.5));
      // Nội dung tấm cách mép tấm 6dp
      final header = tester.getRect(find.byType(ParentSectionHeader));
      expect(header.top - heroRect.bottom, closeTo(6, 0.5));
    });

    testWidgets('should refresh on pull down', (tester) async {
      var refreshed = 0;
      await pumpParentWidget(
        tester,
        _scaffold(
          onRefresh: () async {
            refreshed++;
          },
        ),
      );
      await tester.fling(
        find.byKey(const Key('parent_tab_scroll')),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(refreshed, 1);
    });

    testWidgets('should report hero attach/detach to shell scope', (
      tester,
    ) async {
      final events = <bool>[];
      void onHero(bool v) => events.add(v);
      final show = ValueNotifier(true);
      addTearDown(show.dispose);
      await pumpParentWidget(
        tester,
        ParentTabHeroScope(
          topBar: const ParentTopBar(title: 'Học phí'),
          onHeroAttached: onHero,
          child: ValueListenableBuilder<bool>(
            valueListenable: show,
            builder: (_, visible, _) => visible
                ? const Scaffold(
                    body: ParentTabScaffold(
                      hero: ParentTabHero(stats: _stats),
                      sheetChildren: [SizedBox(height: 10)],
                    ),
                  )
                : const SizedBox(),
          ),
        ),
      );
      expect(events, [true]);
      // Hero lấy thanh trên từ scope
      expect(find.text('Học phí'), findsOneWidget);
      show.value = false;
      await tester.pumpAndSettle();
      expect(events, [true, false]);
    });
  });

  group('ParentTabSheet', () {
    testWidgets('should round top corners 22 over hero color', (tester) async {
      await pumpParentWidget(
        tester,
        const Scaffold(body: ParentTabSheet(child: Text('x'))),
      );
      final sheet = tester.widget<DecoratedBox>(
        find.byKey(const Key('parent_tab_sheet')),
      );
      final deco = sheet.decoration as BoxDecoration;
      expect(
        deco.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(22)),
      );
      final behind = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byKey(const Key('parent_tab_sheet')),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (behind.decoration as BoxDecoration).color,
        const Color(0xFF0F7A6E),
      );
    });
  });
}
