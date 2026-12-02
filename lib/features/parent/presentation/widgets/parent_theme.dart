import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Theme teal cho cả vùng phụ huynh ([MaterialTheme.parentTheme]).
///
/// Đã bọc sẵn ở `ParentShell` và `parentScopedRoute`; màn phụ huynh push
/// bằng route khác thì bọc `ParentTheme(child: ...)`.
class ParentTheme extends StatelessWidget {
  const ParentTheme({super.key, required this.child});

  final Widget child;

  // Cache theo ThemeData gốc, tránh dựng lại mỗi build
  static final _cache = Expando<ThemeData>();

  static ThemeData of(ThemeData base) =>
      _cache[base] ??= MaterialTheme.parentTheme(base);

  @override
  Widget build(BuildContext context) =>
      Theme(data: of(Theme.of(context)), child: child);
}

/// Màu vùng đầu teal của tab chính (v7 phong cách B).
///
/// Sáng: nền primary #0F7A6E, chữ trắng. Tối: nền primaryContainer #164B44,
/// chữ #CFF5EC. Số cảnh báo: đỏ nhạt [danger], cam nhạt [warning].
@immutable
class ParentHeroColors {
  const ParentHeroColors({
    required this.background,
    required this.foreground,
    required this.eyebrow,
    required this.label,
    required this.danger,
    required this.warning,
    required this.buttonFill,
    required this.chipFill,
  });

  factory ParentHeroColors.of(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = cs.brightness == Brightness.dark;
    final fg = dark ? cs.onPrimaryContainer : cs.onPrimary;
    return ParentHeroColors(
      background: dark ? cs.primaryContainer : cs.primary,
      foreground: fg,
      eyebrow: dark ? fg.withValues(alpha: 0.8) : _eyebrowLight,
      label: dark ? fg.withValues(alpha: 0.82) : _labelLight,
      danger: _danger,
      warning: _warning,
      buttonFill: fg.withValues(alpha: 0.14),
      chipFill: fg.withValues(alpha: 0.18),
    );
  }

  // Bảng màu mẫu v7 (.B .hero): chữ phụ trên teal + số cảnh báo
  static const _eyebrowLight = Color(0xFFCFEEE8);
  static const _labelLight = Color(0xFFD4EFE9);
  static const _danger = Color(0xFFFFD0CB);
  static const _warning = Color(0xFFFFE1BD);

  final Color background;
  final Color foreground;

  /// Dòng nhỏ trên tiêu đề (eyebrow).
  final Color eyebrow;

  /// Nhãn dưới số.
  final Color label;

  /// Số mức đỏ (quá hạn/lỗi).
  final Color danger;

  /// Số mức cam (vắng/chờ).
  final Color warning;

  /// Nền nút ☰/tìm/chuông (14%).
  final Color buttonFill;

  /// Nền chip con (18%).
  final Color chipFill;

  /// Màu số theo [tone]: danger/warning có màu riêng, còn lại [foreground].
  Color valueColor(ParentTone tone) => switch (tone) {
    ParentTone.danger => danger,
    ParentTone.warning => warning,
    _ => foreground,
  };
}

/// Mức trạng thái dùng chung cho dòng, số hero và khối tóm tắt.
///
/// danger = quá hạn/lỗi (error) · warning = vắng/chờ/sắp hạn (cam) ·
/// info = thông tin/sắp tới (teal) · success = xong/có mặt (xanh) ·
/// neutral = trung tính.
enum ParentTone { danger, warning, info, success, neutral }

/// Màu vạch/chấm và chữ theo [ParentTone] trên nền surface.
extension ParentToneColors on ParentTone {
  /// Vạch trái 4dp / chấm.
  Color barColor(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return switch (this) {
      ParentTone.danger => cs.error,
      ParentTone.warning => context.tokens.warning,
      ParentTone.info => cs.primary,
      ParentTone.success => context.tokens.success,
      ParentTone.neutral => cs.outlineVariant,
    };
  }

  /// Chữ (nhãn đuôi, số) trên nền surface.
  Color textColor(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return switch (this) {
      ParentTone.danger => cs.error,
      ParentTone.warning => context.tokens.warningText,
      ParentTone.info => cs.primary,
      ParentTone.success => context.tokens.success,
      ParentTone.neutral => cs.onSurfaceVariant,
    };
  }
}
