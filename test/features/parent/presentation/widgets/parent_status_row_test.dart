import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/presentation/widgets/widgets.dart';

import '../../../../support/app_fonts.dart';
import 'parent_widget_harness.dart';

Widget _rows({VoidCallback? onTap}) => Scaffold(
  body: ListView(
    children: [
      ParentStatusRows(
        children: [
          ParentStatusRow(
            key: const Key('row_overdue'),
            title:
                'Hình học tuần 12 — bài tập về nhà chương tam giác đồng dạng',
            subtitle: 'Hạn 30/11',
            tone: ParentTone.danger,
            trailingLabel: 'Quá hạn',
            onTap: onTap,
          ),
          const ParentStatusRow(
            key: Key('row_session'),
            leading: ParentTimeCell(start: '19:00', end: '20:30'),
            title: 'Toán 9A',
            subtitle: 'Đã xin phép nghỉ',
            tone: ParentTone.warning,
          ),
          const ParentStatusRow(title: 'Học phí', tone: ParentTone.success),
        ],
      ),
    ],
  ),
);

void main() {
  group('ParentStatusRow', () {
    setUpAll(loadAppFonts);

    for (final (width, scale) in parentLayoutMatrix) {
      testWidgets('should not overflow at ${width}dp text x$scale', (
        tester,
      ) async {
        await pumpParentWidget(
          tester,
          _rows(onTap: () {}),
          width: width,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('should draw 4dp tone bar spanning row and v7 text sizes', (
      tester,
    ) async {
      await pumpParentWidget(tester, _rows(onTap: () {}));
      final bars = find.byKey(const Key('parent_status_row_bar'));
      expect(bars, findsNWidgets(3));
      final bar = tester.widget<Container>(bars.first);
      final deco = bar.decoration! as BoxDecoration;
      final ctx = tester.element(bars.first);
      expect(deco.color, Theme.of(ctx).colorScheme.error);
      expect(tester.getSize(bars.first).width, 4);
      // Vạch cao bằng nội dung (dòng cao trừ padding 10×2)
      final rowHeight = tester
          .getSize(find.byKey(const Key('row_overdue')))
          .height;
      expect(tester.getSize(bars.first).height, rowHeight - 20);

      final title = tester.widget<Text>(find.textContaining('Hình học'));
      expect(title.style?.fontSize, 13.5);
      expect(title.style?.fontWeight, FontWeight.w700);
      final trailing = tester.widget<Text>(find.text('Quá hạn ›'));
      expect(trailing.style?.fontSize, 11.5);
      expect(trailing.style?.color, Theme.of(ctx).colorScheme.error);
      // Ngăn 1dp giữa 3 dòng
      expect(find.byType(Divider), findsNWidgets(2));
    });

    testWidgets('should render time cell min 44 wide and call onTap', (
      tester,
    ) async {
      var taps = 0;
      await pumpParentWidget(tester, _rows(onTap: () => taps++));
      expect(
        tester.getSize(find.byType(ParentTimeCell)).width,
        greaterThanOrEqualTo(44),
      );
      expect(find.text('20:30'), findsOneWidget);
      await tester.tap(find.byKey(const Key('row_overdue')));
      expect(taps, 1);
    });

    testWidgets('should draw custom trailing instead of label and chevron', (
      tester,
    ) async {
      var pays = 0;
      await pumpParentWidget(
        tester,
        Scaffold(
          body: ParentStatusRow(
            title: 'Toán 6',
            trailingLabel: 'Chờ trả',
            onTap: () {},
            trailing: TextButton(
              key: const Key('custom_trailing'),
              onPressed: () => pays++,
              child: const Text('Thanh toán hộ'),
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('custom_trailing')), findsOneWidget);
      expect(find.text('Chờ trả ›'), findsNothing);
      expect(find.text('›'), findsNothing);
      await tester.tap(find.byKey(const Key('custom_trailing')));
      expect(pays, 1);
    });
  });
}
