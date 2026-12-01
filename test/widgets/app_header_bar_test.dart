import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/widgets/app_header_bar.dart';

void main() {
  group('AppHeaderBar', () {
    const searchKey = Key('app_header_search');

    Future<void> pump(WidgetTester tester, AppHeaderBar bar) =>
        tester.pumpWidget(MaterialApp(home: Scaffold(appBar: bar)));

    testWidgets('should hide search button without onSearchTap', (
      tester,
    ) async {
      await pump(tester, const AppHeaderBar(title: 'T', showSearch: true));

      expect(find.byKey(searchKey), findsNothing);
    });

    testWidgets('should call onSearchTap when search is tapped', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        AppHeaderBar(title: 'T', showSearch: true, onSearchTap: () => taps++),
      );

      await tester.tap(find.byKey(searchKey));
      expect(taps, 1);
    });
  });
}
