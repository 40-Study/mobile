import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/presentation/widgets/widgets.dart';

import '../../../../support/app_fonts.dart';
import 'parent_widget_harness.dart';

Widget _block({VoidCallback? onTap}) => Scaffold(
  body: ListView(
    children: [
      ParentSummaryBlock(
        title: 'Chuyên cần của Trần Minh Anh',
        subtitle: 'Tháng 12 · 14 buổi',
        stats: [
          ParentSummaryStat(
            key: const Key('sum_att'),
            value: '92%',
            label: 'Có mặt',
            onTap: onTap,
          ),
          const ParentSummaryStat(
            value: '1',
            label: 'Vắng chưa phép',
            tone: ParentTone.warning,
          ),
          const ParentSummaryStat(value: null, label: 'Muộn'),
        ],
      ),
    ],
  ),
);

void main() {
  group('ParentSummaryBlock', () {
    setUpAll(loadAppFonts);

    for (final (width, scale) in parentLayoutMatrix) {
      testWidgets('should not overflow at ${width}dp text x$scale', (
        tester,
      ) async {
        await pumpParentWidget(
          tester,
          _block(),
          width: width,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('should use primaryContainer r16 and v7 number style', (
      tester,
    ) async {
      var taps = 0;
      await pumpParentWidget(tester, _block(onTap: () => taps++));
      final block = find.byKey(const Key('parent_summary_block'));
      final deco = tester.widget<Container>(block).decoration! as BoxDecoration;
      final cs = Theme.of(tester.element(block)).colorScheme;
      expect(deco.color, cs.primaryContainer);
      expect(deco.borderRadius, BorderRadius.circular(16));
      expect(
        tester.widget<Container>(block).margin,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      );

      final title = tester.widget<Text>(
        find.text('Chuyên cần của Trần Minh Anh'),
      );
      expect(title.style?.fontSize, 20);
      expect(title.style?.fontWeight, FontWeight.w900);
      final num = tester.widget<Text>(find.text('92%'));
      expect(num.style?.fontSize, 22);
      expect(find.text('—'), findsOneWidget);

      await tester.tap(find.byKey(const Key('sum_att')));
      expect(taps, 1);
    });
  });
}
