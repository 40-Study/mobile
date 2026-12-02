import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/presentation/widgets/widgets.dart';

import '../../../../support/app_fonts.dart';
import 'parent_widget_harness.dart';

void main() {
  group('ParentSectionHeader', () {
    setUpAll(loadAppFonts);

    testWidgets('should use Nunito 900 17, padding 14/18/6 and 12.5 link', (
      tester,
    ) async {
      var taps = 0;
      await pumpParentWidget(
        tester,
        Scaffold(
          body: ParentSectionHeader(
            'Cần xử lý',
            actionLabel: 'Xem tất cả (5)',
            onAction: () => taps++,
          ),
        ),
      );
      final title = tester.widget<Text>(find.text('Cần xử lý'));
      expect(title.style?.fontSize, 17);
      expect(title.style?.fontWeight, FontWeight.w900);
      expect(title.style?.fontFamily, 'Nunito');
      final pad = tester.widget<Padding>(
        find
            .ancestor(
              of: find.text('Cần xử lý'),
              matching: find.byType(Padding),
            )
            .last,
      );
      expect(pad.padding, const EdgeInsets.fromLTRB(18, 14, 18, 6));
      final link = tester.widget<TextButton>(find.byType(TextButton));
      expect(link.style?.textStyle?.resolve({})?.fontSize, 12.5);
      await tester.tap(find.text('Xem tất cả (5)'));
      expect(taps, 1);
    });

    for (final (width, scale) in parentLayoutMatrix) {
      testWidgets('should not overflow at ${width}dp text x$scale', (
        tester,
      ) async {
        await pumpParentWidget(
          tester,
          Scaffold(
            body: ParentSectionHeader(
              'Nhận xét mới từ giáo viên chủ nhiệm',
              actionLabel: 'Phân tích',
              onAction: () {},
            ),
          ),
          width: width,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
