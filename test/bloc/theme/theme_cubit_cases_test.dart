// T1 — ThemeCubit: lưu/khôi phục giao diện sáng/tối (UT, SharedPreferences mock).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/bloc/theme/app_theme.dart';
import 'package:study/bloc/theme/theme_cubit.dart';
import 'package:study/data/theme_storage.dart';
import 'package:study/repository/theme_repository.dart';

void main() {
  group('ThemeCubit', () {
    Future<(ThemeCubit, SharedPreferences)> build(
      Map<String, Object> seed,
    ) async {
      SharedPreferences.setMockInitialValues(seed);
      final prefs = await SharedPreferences.getInstance();
      final cubit = ThemeCubit(
        ThemeRepositoryImpl(SharedPreferencesThemeStorage(prefs)),
      );
      addTearDown(cubit.close);
      return (cubit, prefs);
    }

    test('should follow the system when nothing is saved', () async {
      final (cubit, _) = await build({});
      await cubit.loadTheme();
      expect(cubit.themeMode, ThemeMode.system);
    });

    test('should persist dark mode and restore it on next start', () async {
      final (cubit, prefs) = await build({});
      await cubit.setThemeMode(AppThemeMode.dark);

      expect(cubit.state.isDarkMode, isTrue);
      expect(prefs.getInt('app_theme'), AppThemeMode.dark.index);

      final restarted = ThemeCubit(
        ThemeRepositoryImpl(SharedPreferencesThemeStorage(prefs)),
      );
      addTearDown(restarted.close);
      await restarted.loadTheme();
      expect(restarted.themeMode, ThemeMode.dark);
    });

    test('should migrate legacy dark_theme value', () async {
      final (cubit, _) = await build({'dark_theme': 2});
      await cubit.loadTheme();
      expect(cubit.state.mode, AppThemeMode.dark);
    });

    test('should fall back to system for a corrupt saved index', () async {
      final (cubit, _) = await build({'app_theme': 42});
      await cubit.loadTheme();
      expect(cubit.state.mode, AppThemeMode.system);
    });

    test('should keep high contrast when switching mode', () async {
      final (cubit, prefs) = await build({});
      await cubit.setHighContrast(enabled: true);
      await cubit.setThemeMode(AppThemeMode.dark);

      expect(cubit.state.highContrast, isTrue);
      expect(prefs.getBool('is_high_contrast_mode_enabled'), isTrue);
    });
  });
}
