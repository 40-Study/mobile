import 'package:flutter/material.dart';

import '../app_tokens.dart';
import 'theme_variant.dart';

/// Màu thương hiệu của một chủ đề mùa ở một độ sáng (light hoặc dark).
///
/// Chỉ phủ lên ColorScheme gốc các nhóm primary/secondary, tint nhẹ cho
/// surface và màu nhấn vai trò; error và token ngữ nghĩa giữ nguyên.
@immutable
class SeasonalSpec {
  const SeasonalSpec({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.parent,
    required this.parentContainer,
    required this.teacher,
    required this.teacherContainer,
    this.onSurfaceVariant,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;

  /// Chữ phụ đậm hơn gốc để đủ tương phản trên nền trời gradient.
  final Color? onSurfaceVariant;

  /// Màu nhấn vùng phụ huynh (light: nền dải; dark: chữ trên container).
  final Color parent;
  final Color parentContainer;

  /// Màu nhấn vùng giáo viên.
  final Color teacher;
  final Color teacherContainer;
}

/// Bảng màu các chủ đề mùa (bản nháp, chưa qua designer).
///
/// Mọi cặp chữ/nền chính đạt WCAG AA, xem `test/theme/seasonal_palette_test.dart`.
abstract final class SeasonalPalettes {
  /// null với [AppThemeVariant.classic]: giữ nguyên màu gốc.
  static SeasonalSpec? spec(AppThemeVariant variant, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (variant) {
      AppThemeVariant.classic => null,
      AppThemeVariant.winter => dark ? _winterDark : _winterLight,
      AppThemeVariant.spring => dark ? _springDark : _springLight,
      AppThemeVariant.summer => dark ? _summerDark : _summerLight,
      AppThemeVariant.autumn => dark ? _autumnDark : _autumnLight,
    };
  }

  /// Phủ màu chủ đề lên [base]; classic trả nguyên [base].
  static ColorScheme apply(AppThemeVariant variant, ColorScheme base) {
    final s = spec(variant, base.brightness);
    if (s == null) return base;
    final other = spec(
      variant,
      base.brightness == Brightness.dark ? Brightness.light : Brightness.dark,
    )!;
    // Tint nền theo primary, đủ nhẹ để không đổi tương phản chữ
    final tint = base.brightness == Brightness.dark ? 0.05 : 0.03;
    Color t(Color c) => Color.alphaBlend(s.primary.withValues(alpha: tint), c);
    return base.copyWith(
      primary: s.primary,
      onPrimary: s.onPrimary,
      primaryContainer: s.primaryContainer,
      onPrimaryContainer: s.onPrimaryContainer,
      inversePrimary: other.primary,
      primaryFixed: s.primaryContainer,
      onPrimaryFixed: s.onPrimaryContainer,
      primaryFixedDim: Color.alphaBlend(
        s.primary.withValues(alpha: 0.3),
        s.primaryContainer,
      ),
      onPrimaryFixedVariant: base.brightness == Brightness.dark
          ? other.primary
          : s.primary,
      secondary: s.secondary,
      onSecondary: s.onSecondary,
      secondaryContainer: s.secondaryContainer,
      onSecondaryContainer: s.onSecondaryContainer,
      onSurfaceVariant: s.onSurfaceVariant,
      surface: t(base.surface),
      surfaceDim: t(base.surfaceDim),
      surfaceContainerLow: t(base.surfaceContainerLow),
      surfaceContainer: t(base.surfaceContainer),
      surfaceContainerHigh: t(base.surfaceContainerHigh),
      surfaceContainerHighest: t(base.surfaceContainerHighest),
    );
  }

  /// Token vai trò + cạnh nút theo chủ đề; classic trả nguyên [base].
  static AppTokens tokens(
    AppThemeVariant variant,
    AppTokens base,
    ColorScheme scheme,
  ) {
    final s = spec(variant, scheme.brightness);
    if (s == null) return base;
    return base.copyWith(
      primaryLip: Color.lerp(scheme.primary, Colors.black, 0.25),
      parent: s.parent,
      parentContainer: s.parentContainer,
      teacher: s.teacher,
      teacherContainer: s.teacherContainer,
    );
  }

  static const _winterLight = SeasonalSpec(
    primary: Color(0xFF2F64A8),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE1ECF9),
    onPrimaryContainer: Color(0xFF0F3466),
    secondary: Color(0xFF4F5BB8),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE8EAFB),
    onSecondaryContainer: Color(0xFF2A3280),
    onSurfaceVariant: Color(0xFF4B5568),
    parent: Color(0xFF276F80),
    parentContainer: Color(0xFFDCF0F4),
    teacher: Color(0xFF4F5BB8),
    teacherContainer: Color(0xFFE8EAFB),
  );

  static const _winterDark = SeasonalSpec(
    primary: Color(0xFFA9CBF2),
    onPrimary: Color(0xFF0A2C55),
    primaryContainer: Color(0xFF1E3A5F),
    onPrimaryContainer: Color(0xFFDCEBFB),
    secondary: Color(0xFFB9C0F5),
    onSecondary: Color(0xFF1A2366),
    secondaryContainer: Color(0xFF2B3270),
    onSecondaryContainer: Color(0xFFE1E4FF),
    parent: Color(0xFF8FD3E0),
    parentContainer: Color(0xFF123A44),
    teacher: Color(0xFFB9C0F5),
    teacherContainer: Color(0xFF2B3270),
  );

  static const _springLight = SeasonalSpec(
    primary: Color(0xFFB23A6E),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFFCE6EF),
    onPrimaryContainer: Color(0xFF6A1640),
    secondary: Color(0xFF2E7D4F),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE1F3E8),
    onSecondaryContainer: Color(0xFF1B5434),
    onSurfaceVariant: Color(0xFF62555C),
    parent: Color(0xFF2E7D4F),
    parentContainer: Color(0xFFE1F3E8),
    teacher: Color(0xFF8A5E0A),
    teacherContainer: Color(0xFFFFF1D6),
  );

  static const _springDark = SeasonalSpec(
    primary: Color(0xFFF2A7C6),
    onPrimary: Color(0xFF5A0F33),
    primaryContainer: Color(0xFF5A2440),
    onPrimaryContainer: Color(0xFFFFE0EC),
    secondary: Color(0xFF8FD3A8),
    onSecondary: Color(0xFF0B3A20),
    secondaryContainer: Color(0xFF1E4A31),
    onSecondaryContainer: Color(0xFFC9F1D6),
    parent: Color(0xFF8FD3A8),
    parentContainer: Color(0xFF1E4A31),
    teacher: Color(0xFFF0C46A),
    teacherContainer: Color(0xFF4A3608),
  );

  static const _summerLight = SeasonalSpec(
    primary: Color(0xFF00796B),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFD9F3EE),
    onPrimaryContainer: Color(0xFF00443B),
    secondary: Color(0xFF0B6FA8),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE0F0FA),
    onSecondaryContainer: Color(0xFF074A72),
    onSurfaceVariant: Color(0xFF45554F),
    parent: Color(0xFF0B6FA8),
    parentContainer: Color(0xFFE0F0FA),
    teacher: Color(0xFFA45716),
    teacherContainer: Color(0xFFFFEBDA),
  );

  static const _summerDark = SeasonalSpec(
    primary: Color(0xFF7FD6C6),
    onPrimary: Color(0xFF003731),
    primaryContainer: Color(0xFF164B44),
    onPrimaryContainer: Color(0xFFCFF5EC),
    secondary: Color(0xFF8CC8EE),
    onSecondary: Color(0xFF06324F),
    secondaryContainer: Color(0xFF163F5C),
    onSecondaryContainer: Color(0xFFD6ECFA),
    parent: Color(0xFF8CC8EE),
    parentContainer: Color(0xFF163F5C),
    teacher: Color(0xFFF5B98A),
    teacherContainer: Color(0xFF4E2A10),
  );

  static const _autumnLight = SeasonalSpec(
    primary: Color(0xFFA6461F),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFFBE7DC),
    onPrimaryContainer: Color(0xFF5C230A),
    secondary: Color(0xFF6E6A1F),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFF1EFD6),
    onSecondaryContainer: Color(0xFF45421A),
    onSurfaceVariant: Color(0xFF5A4E46),
    parent: Color(0xFF6E6A1F),
    parentContainer: Color(0xFFF1EFD6),
    teacher: Color(0xFF7A5A1E),
    teacherContainer: Color(0xFFF6EBD4),
  );

  static const _autumnDark = SeasonalSpec(
    primary: Color(0xFFF0B08C),
    onPrimary: Color(0xFF5A1F05),
    primaryContainer: Color(0xFF5C2A14),
    onPrimaryContainer: Color(0xFFFFDCC8),
    secondary: Color(0xFFD6D08A),
    onSecondary: Color(0xFF2E2C08),
    secondaryContainer: Color(0xFF3E3B16),
    onSecondaryContainer: Color(0xFFEFEAB8),
    parent: Color(0xFFD6D08A),
    parentContainer: Color(0xFF3E3B16),
    teacher: Color(0xFFE9C77B),
    teacherContainer: Color(0xFF45340F),
  );
}
