import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/l10n/app_localizations.dart';

void main() {
  group('appSupportedLocales', () {
    test('should only ship en and vi', () {
      expect(appSupportedLocales.map((l) => l.languageCode), ['en', 'vi']);
      expect(
        AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
        {'en', 'vi'},
      );
    });
  });

  // App để Flutter tự resolve (basicLocaleListResolution) trên cả danh sách
  // ngôn ngữ máy: de/pt/uk đã bỏ nên rơi xuống ngôn ngữ kế tiếp hoặc en.
  group('device locale resolution', () {
    Future<Locale> resolve(WidgetTester tester, List<Locale> device) async {
      tester.platformDispatcher.localesTestValue = device;
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      late Locale resolved;
      await tester.pumpWidget(
        MaterialApp(
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Builder(
            builder: (context) {
              resolved = Localizations.localeOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      return resolved;
    }

    testWidgets('[de, vi] should pick vi', (tester) async {
      final locale = await resolve(tester, const [Locale('de'), Locale('vi')]);
      expect(locale.languageCode, 'vi');
    });

    testWidgets('[de] should fall back to en', (tester) async {
      final locale = await resolve(tester, const [Locale('de')]);
      expect(locale.languageCode, 'en');
    });

    testWidgets('[vi-VN] should pick vi', (tester) async {
      final locale = await resolve(tester, const [Locale('vi', 'VN')]);
      expect(locale.languageCode, 'vi');
    });
  });
}
