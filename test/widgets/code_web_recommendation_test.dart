import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/widgets/code_web_recommendation.dart';

void main() {
  Widget app({required Locale locale, double textScale = 1}) => MaterialApp(
    locale: locale,
    supportedLocales: appSupportedLocales,
    localizationsDelegates: appLocalizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: const Scaffold(
      body: SingleChildScrollView(child: CodeWebRecommendation()),
    ),
  );

  testWidgets('Vietnamese notice wraps at narrow width with large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(280, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(locale: const Locale('vi'), textScale: 2));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Để làm việc với bài code thuận tiện hơn trên màn hình lớn, '
        'bạn nên dùng bản web.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('English locale uses English notice', (tester) async {
    await tester.pumpWidget(app(locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'For a more comfortable coding experience on a larger screen, '
        'use the web version.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
