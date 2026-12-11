import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/bloc/theme/app_theme.dart';

void main() {
  group('AppThemeSettings', () {
    test('follows the system by default', () {
      expect(const AppThemeSettings().themeMode, ThemeMode.system);
    });

    test('falls back to system for an invalid persisted value', () {
      expect(AppThemeMode.fromIndex(null), AppThemeMode.system);
      expect(AppThemeMode.fromIndex(-1), AppThemeMode.system);
    });

    test('uses system when no legacy preference exists', () {
      expect(AppThemeMode.fromLegacyDarkThemeValue(null), AppThemeMode.system);
    });
  });
}
