import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/theme.dart';

enum AppButtonVariant { primary, success, danger, secondary, text }

/// Nút có độ dày (lip) kiểu pressable: lún xuống khi bấm, rung nhẹ.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  /// Icon sau chữ, ví dụ mũi tên Tiếp tục.
  final IconData? trailingIcon;

  /// Hiện spinner và chặn bấm khi đang gửi.
  final bool loading;

  /// Chiếm hết chiều ngang cha.
  final bool expand;
  final String? semanticLabel;

  static const double lip = 4;
  static const double height = 52;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _down = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  void _setDown(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  void _handleTap() {
    if (!_enabled) return;
    if (widget.variant != AppButtonVariant.text) {
      HapticFeedback.lightImpact();
    }
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;

    final (
      Color bg,
      Color fg,
      Color lipColor,
      BorderSide? side,
    ) = switch (widget.variant) {
      AppButtonVariant.primary => (
        scheme.primary,
        scheme.onPrimary,
        tokens.primaryLip,
        null,
      ),
      AppButtonVariant.success => (
        tokens.success,
        tokens.onSuccess,
        tokens.successLip,
        null,
      ),
      AppButtonVariant.danger => (
        scheme.error,
        scheme.onError,
        tokens.errorLip,
        null,
      ),
      AppButtonVariant.secondary => (
        scheme.surfaceContainerLowest,
        scheme.primary,
        scheme.outline,
        BorderSide(color: scheme.outline, width: 2),
      ),
      AppButtonVariant.text => (
        Colors.transparent,
        scheme.primary,
        Colors.transparent,
        null,
      ),
    };

    final disabled = !_enabled && !widget.loading;
    final fill = disabled && widget.variant != AppButtonVariant.text
        ? scheme.surfaceContainerHighest
        : bg;
    final ink = disabled ? scheme.onSurfaceVariant : fg;
    final hasLip =
        widget.variant != AppButtonVariant.text && !disabled && !widget.loading;
    final pressed = _down && hasLip;
    final duration = AppMotion.of(context, AppMotion.fast);
    final radius = BorderRadius.circular(AppRadius.button);

    final label = widget.loading
        ? SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: ink),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 20, color: ink),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  // Chữ lớn: xuống 2 dòng, nút cao theo nội dung
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: text.titleMedium?.copyWith(color: ink),
                ),
              ),
              if (widget.trailingIcon != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(widget.trailingIcon, size: 20, color: ink),
              ],
            ],
          );

    final face = AnimatedContainer(
      duration: duration,
      curve: AppMotion.standard,
      constraints: const BoxConstraints(minHeight: AppButton.height),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg + 4,
        vertical: AppSpacing.xs,
      ),
      transform: Matrix4.translationValues(0, pressed ? AppButton.lip : 0, 0),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: side == null ? null : Border.fromBorderSide(side),
        boxShadow: hasLip && !pressed
            ? [
                BoxShadow(
                  color: lipColor,
                  offset: const Offset(0, AppButton.lip),
                ),
              ]
            : null,
      ),
      // heightFactor 1: cao theo nội dung (≥ minHeight), không giãn hết cha
      child: Align(heightFactor: 1, child: label),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: Padding(
        // Chừa chỗ cho lip để layout không nhảy khi lún
        padding: EdgeInsets.only(bottom: hasLip ? AppButton.lip : 0),
        child: SizedBox(
          width: widget.expand ? double.infinity : null,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: _enabled ? _handleTap : null,
              onTapDown: (_) => _setDown(true),
              onTapUp: (_) => _setDown(false),
              onTapCancel: () => _setDown(false),
              borderRadius: radius,
              splashFactory: NoSplash.splashFactory,
              highlightColor: Colors.transparent,
              child: face,
            ),
          ),
        ),
      ),
    );
  }
}
