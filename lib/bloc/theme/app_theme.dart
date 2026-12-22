import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:study/theme/seasonal/theme_variant.dart';

export 'package:study/theme/seasonal/theme_variant.dart';

enum AppThemeMode {
  light,
  dark,
  system;

  ThemeMode toFlutterThemeMode() {
    switch (this) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  static AppThemeMode fromIndex(int? value) {
    // Chưa chọn/giá trị hỏng → theo hệ thống
    if (value == null || value < 0 || value >= AppThemeMode.values.length) {
      return AppThemeMode.system;
    }
    return AppThemeMode.values[value];
  }

  static AppThemeMode fromLegacyDarkThemeValue(int? value) {
    switch (value) {
      case 2:
        return AppThemeMode.dark;
      case 3:
        return AppThemeMode.light;
      default:
        return AppThemeMode.system;
    }
  }
}

class AppThemeSettings extends Equatable {
  const AppThemeSettings({
    this.mode = AppThemeMode.system,
    this.highContrast = false,
    this.variant = AppThemeVariant.classic,
  });

  final AppThemeMode mode;
  final bool highContrast;

  /// Chủ đề theo mùa user chọn; mặc định giao diện gốc.
  final AppThemeVariant variant;

  ThemeMode get themeMode => mode.toFlutterThemeMode();

  bool get isDarkMode => mode == AppThemeMode.dark;

  AppThemeSettings copyWith({
    AppThemeMode? mode,
    bool? highContrast,
    AppThemeVariant? variant,
  }) {
    return AppThemeSettings(
      mode: mode ?? this.mode,
      highContrast: highContrast ?? this.highContrast,
      variant: variant ?? this.variant,
    );
  }

  @override
  List<Object?> get props => [mode, highContrast, variant];
}
