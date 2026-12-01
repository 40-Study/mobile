import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/bloc/locale/locale_cubit.dart';
import 'package:study/bloc/theme/app_theme.dart';
import 'package:study/bloc/theme/theme_cubit.dart';
import 'package:study/data/locale_storage.dart';
import 'package:study/data/theme_storage.dart';
import 'package:study/features/student/presentation/settings/settings_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/repository/theme_repository.dart';

import '../../../../integration/student/support/student_it_harness.dart';

void main() {
  group('SettingsScreen', () {
    late SharedPreferences prefs;
    late LocaleCubit locale;
    late ThemeCubit theme;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'app_locale': 'vi'});
      PackageInfo.setMockInitialValues(
        appName: '40Study',
        packageName: 'com.example.study',
        version: '2.3.4',
        buildNumber: '56',
        buildSignature: '',
      );
      prefs = await SharedPreferences.getInstance();
      locale = LocaleCubit(SharedPreferencesLocaleStorage(prefs));
      theme = ThemeCubit(
        ThemeRepositoryImpl(SharedPreferencesThemeStorage(prefs)),
      );
    });

    tearDown(() async {
      await locale.close();
      await theme.close();
    });

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: locale),
            BlocProvider.value(value: theme),
          ],
          child: BlocBuilder<LocaleCubit, Locale?>(
            builder: (context, language) =>
                BlocBuilder<ThemeCubit, AppThemeSettings>(
                  builder: (context, settings) => studentApp(
                    const SettingsScreen(),
                    locale: language ?? const Locale('vi'),
                    themeMode: settings.themeMode,
                  ),
                ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should persist English and rebuild settings copy', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('settings_language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings_language_en')));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(SettingsScreen));
      final copy = AppLocalizations.of(context)!;
      expect(Localizations.localeOf(context).languageCode, 'en');
      expect(prefs.getString('app_locale'), 'en');
      expect(find.text(copy.settingsTitle), findsOneWidget);
      expect(find.text('Cài đặt'), findsNothing);
    }, timeout: const Timeout(Duration(seconds: 60)));

    testWidgets('should keep locale when language sheet is dismissed', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('settings_language')));
      await tester.pumpAndSettle();
      Navigator.of(
        tester.element(find.byKey(const Key('settings_language_en'))),
      ).pop();
      await tester.pumpAndSettle();

      expect(locale.state, const Locale('vi'));
      expect(prefs.getString('app_locale'), 'vi');
    }, timeout: const Timeout(Duration(seconds: 60)));

    testWidgets('should clear saved locale when selecting system language', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('settings_language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings_language_system')));
      await tester.pumpAndSettle();

      expect(locale.state, isNull);
      expect(prefs.containsKey('app_locale'), isFalse);
    }, timeout: const Timeout(Duration(seconds: 60)));

    testWidgets('should persist dark theme when appearance switch is tapped', (
      tester,
    ) async {
      await pump(tester);
      final copy = AppLocalizations.of(
        tester.element(find.byType(SettingsScreen)),
      )!;
      final tile = find.ancestor(
        of: find.text(copy.settingsDarkTheme),
        matching: find.byType(ListTile),
      );
      await tester.tap(
        find.descendant(of: tile, matching: find.byType(Switch)),
      );
      await tester.pumpAndSettle();

      expect(theme.state.mode, AppThemeMode.dark);
      expect(prefs.getInt('app_theme'), AppThemeMode.dark.index);
      expect(
        Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
        Brightness.dark,
      );
    }, timeout: const Timeout(Duration(seconds: 60)));

    testWidgets('should show real app version from package info', (
      tester,
    ) async {
      await pump(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('settings_version')),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('2.3.4 (56)'), findsOneWidget);
      expect(find.text('1.0.0'), findsNothing);
    }, timeout: const Timeout(Duration(seconds: 60)));

    testWidgets('should hide items that have no real effect', (tester) async {
      await pump(tester);
      final copy = AppLocalizations.of(
        tester.element(find.byType(SettingsScreen)),
      )!;

      for (final label in [
        copy.settingsPlaybackSpeed,
        copy.settingsClearCache,
        copy.settingsPushNotifications,
        copy.settingsEmailNotifications,
        copy.settingsScheduleReminders,
        copy.settingsAutoplayVideo,
        copy.settingsWifiDownload,
      ]) {
        expect(find.text(label), findsNothing, reason: label);
      }
      expect(find.text('1.0x'), findsNothing);
      expect(find.text('24 MB'), findsNothing);
      // Còn lại đúng 1 switch thật: dark theme
      expect(find.byType(Switch), findsOneWidget);
    }, timeout: const Timeout(Duration(seconds: 60)));

    for (final language in ['vi', 'en']) {
      for (final entry in kStudentViewports.entries) {
        for (final scale in [1.0, 1.3, 2.0]) {
          testWidgets(
            'should render $language at ${entry.key} x$scale in dark theme',
            (tester) async {
              setViewport(tester, entry.value, textScale: scale);
              await locale.setLanguageCode(language);
              await theme.setThemeMode(AppThemeMode.dark);
              await pump(tester);
              final copy = AppLocalizations.of(
                tester.element(find.byType(SettingsScreen)),
              )!;
              await tester.scrollUntilVisible(
                find.text(copy.settingsVersion),
                200,
                scrollable: find.byType(Scrollable).first,
              );
              expect(find.text(copy.settingsVersion), findsOneWidget);
              expectNoRenderErrors(tester);
            },
            timeout: const Timeout(Duration(seconds: 60)),
          );
        }
      }
    }
  });
}
