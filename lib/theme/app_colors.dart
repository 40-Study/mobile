import 'package:flutter/material.dart';

/// Màu trung tính và tiện ích nền, suy ra từ [ColorScheme] hiện tại.
///
/// Không còn hằng số màu: dải `slate*` bám theo surface/onSurface của theme,
/// nên tự đổi theo sáng/tối và chủ đề mùa.
extension TogetherColorsX on ColorScheme {
  // Dải xám trung tính: 50 nhạt nhất → 900 đậm nhất (ở light)
  Color _towardText(double t) => Color.lerp(onSurfaceVariant, onSurface, t)!;

  /// Nền rất nhạt (nhóm, ô trích dẫn).
  Color get slate50 => surfaceContainerLow;

  /// Nền nhạt (chip, track).
  Color get slate100 => surfaceContainer;

  /// Viền phụ.
  Color get slate200 => outline;

  /// Viền đậm / vạch chia rõ.
  Color get slate300 => Color.lerp(outline, onSurfaceVariant, 0.25)!;

  /// Icon disabled, placeholder.
  Color get slate400 => Color.lerp(onSurfaceVariant, surface, 0.35)!;

  /// Chữ phụ, caption. Đậm hơn onSurfaceVariant chút để đạt AA cả trên
  /// nền canvas (surfaceCanvas).
  Color get slate500 => _towardText(0.12);

  /// Chữ phụ trợ.
  Color get slate600 => _towardText(0.35);

  /// Chữ cấp 2, icon phụ.
  Color get slate700 => _towardText(0.6);

  /// Tiêu đề vừa, icon chính.
  Color get slate800 => _towardText(0.8);

  /// Chữ chính.
  Color get slate900 => onSurface;

  Color get textSecondary => onSurface.withValues(alpha: 0.7);
  Color get textTertiary => onSurface.withValues(alpha: 0.5);

  /// Bóng thẻ nhẹ, màu theo [shadow] của theme.
  List<BoxShadow> get shadowCard => [
    BoxShadow(
      color: shadow.withValues(alpha: 0.08),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  /// Nền canvas chuẩn 3-layer surface
  /// (hòa trộn nhẹ primary với surfaceContainer)
  Color get surfaceCanvas => brightness == Brightness.light
      ? Color.alphaBlend(primary.withValues(alpha: 0.045), surfaceContainer)
      : Color.alphaBlend(primary.withValues(alpha: 0.065), surfaceContainer);
}

/// Tiện ích hỗ trợ lấy nhanh màu nền Canvas 3-layer surface cho màn hình
extension BuildContextSurfaceX on BuildContext {
  Color get surfaceBg => Theme.of(this).colorScheme.surfaceCanvas;
}
