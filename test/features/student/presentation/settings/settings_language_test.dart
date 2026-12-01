import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/app/localization.dart';
import 'package:study/bloc/locale/locale_cubit.dart';
import 'package:study/bloc/theme/theme_cubit.dart';
import 'package:study/data/locale_storage.dart';
import 'package:study/data/theme_storage.dart';
import 'package:study/features/student/presentation/settings/settings_screen.dart';
import 'package:study/repository/theme_repository.dart';

void main() {
  group('SettingsScreen language', () {
    late SharedPreferences prefs;
    late LocaleCubit localeCubit;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      localeCubit = LocaleCubit(SharedPreferencesLocaleStorage(prefs));
    });

    tearDown(() => localeCubit.close());

    // Giống App: MaterialApp.locale lấy từ LocaleCubit, null = theo máy
    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.localesTestValue = const [Locale('vi')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: localeCubit),
            BlocProvider(
              create: (_) => ThemeCubit(
                ThemeRepositoryImpl(SharedPreferencesThemeStorage(prefs)),
              ),
            ),
          ],
          child: BlocBuilder<LocaleCubit, Locale?>(
            builder: (context, locale) => MaterialApp(
              locale: locale,
              supportedLocales: appSupportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              home: const SettingsScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> pickLanguage(WidgetTester tester, String key) async {
      await tester.tap(find.byKey(const Key('settings_language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('settings_language_$key')));
      await tester.pumpAndSettle();
    }

    testWidgets('should switch the whole screen to English and persist it', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Ngôn ngữ'), findsOneWidget);
      expect(find.text('Theo ngôn ngữ máy'), findsOneWidget);

      await pickLanguage(tester, 'en');

      expect(find.text('Language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Family'), findsOneWidget);
      expect(find.text('Parent link'), findsOneWidget);
      expect(find.text('Ngôn ngữ'), findsNothing);
      expect(prefs.getString('app_locale'), 'en');
    });

    testWidgets('should go back to Vietnamese from English', (tester) async {
      await localeCubit.setLanguageCode('en');
      await pump(tester);
      expect(find.text('Language'), findsOneWidget);

      await pickLanguage(tester, 'vi');

      expect(find.text('Ngôn ngữ'), findsOneWidget);
      expect(find.text('Tiếng Việt'), findsOneWidget);
      expect(find.text('Gia đình'), findsOneWidget);
      expect(prefs.getString('app_locale'), 'vi');
    });

    testWidgets('should clear choice when picking device language', (
      tester,
    ) async {
      await localeCubit.setLanguageCode('en');
      await pump(tester);

      await pickLanguage(tester, 'system');

      // Máy đang ở vi → quay về tiếng Việt, không còn lưu lựa chọn
      expect(find.text('Ngôn ngữ'), findsOneWidget);
      expect(find.text('Theo ngôn ngữ máy'), findsOneWidget);
      expect(prefs.containsKey('app_locale'), isFalse);
    });

    testWidgets('should keep language when sheet is dismissed', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('settings_language')));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('Ngôn ngữ'), findsOneWidget);
      expect(prefs.containsKey('app_locale'), isFalse);
    });
  });
}
