import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/theme.dart';

enum AnswerTileState { idle, selected, correct, wrong }

/// Ô đáp án có độ dày: chọn thì đổi màu, đúng thì nảy, sai thì lắc.
class AnswerTile extends StatefulWidget {
  const AnswerTile({
    super.key,
    required this.badge,
    required this.child,
    this.state = AnswerTileState.idle,
    this.onTap,
  });

  /// Chữ cái A/B/C/D hoặc số thứ tự.
  final String badge;
  final Widget child;
  final AnswerTileState state;
  final VoidCallback? onTap;

  @override
  State<AnswerTile> createState() => _AnswerTileState();
}

class _AnswerTileState extends State<AnswerTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fx = AnimationController(
    vsync: this,
    duration: AppMotion.medium,
  );

  @override
  void didUpdateWidget(AnswerTile old) {
    super.didUpdateWidget(old);
    final changed = old.state != widget.state;
    if (changed && !AppMotion.reduced(context)) {
      if (widget.state == AnswerTileState.correct ||
          widget.state == AnswerTileState.wrong ||
          widget.state == AnswerTileState.selected) {
        _fx.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;

    final (
      Color border,
      Color fill,
      Color ink,
      Color badgeFill,
    ) = switch (widget.state) {
      AnswerTileState.idle => (
        scheme.outline,
        scheme.surfaceContainerLowest,
        scheme.onSurface,
        Colors.transparent,
      ),
      AnswerTileState.selected => (
        scheme.primary,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        scheme.primary,
      ),
      AnswerTileState.correct => (
        tokens.success,
        tokens.successContainer,
        tokens.onSuccessContainer,
        tokens.success,
      ),
      AnswerTileState.wrong => (
        scheme.error,
        scheme.errorContainer,
        scheme.onErrorContainer,
        scheme.error,
      ),
    };
    final badgeInk = widget.state == AnswerTileState.idle
        ? scheme.onSurfaceVariant
        : widget.state == AnswerTileState.correct
        ? tokens.onSuccess
        : widget.state == AnswerTileState.wrong
        ? scheme.onError
        : scheme.onPrimary;

    final tile = AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.fast),
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: border, width: 2),
        boxShadow: [BoxShadow(color: border, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.fast),
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeFill,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: border, width: 2),
            ),
            child: Text(
              widget.badge,
              style: text.labelLarge?.copyWith(color: badgeInk),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: DefaultTextStyle.merge(
              style: text.bodyLarge?.copyWith(
                color: ink,
                fontWeight: FontWeight.w600,
              ),
              child: widget.child,
            ),
          ),
          if (widget.state == AnswerTileState.correct)
            Icon(Icons.check_circle_rounded, color: tokens.success),
          if (widget.state == AnswerTileState.wrong)
            Icon(Icons.cancel_rounded, color: scheme.error),
        ],
      ),
    );

    return Semantics(
      selected: widget.state != AnswerTileState.idle,
      button: widget.onTap != null,
      child: AnimatedBuilder(
        animation: _fx,
        builder: (context, child) {
          final t = _fx.value;
          if (widget.state == AnswerTileState.wrong) {
            // Lắc ngang tắt dần
            final dx = math.sin(t * math.pi * 6) * 6 * (1 - t);
            return Transform.translate(offset: Offset(dx, 0), child: child);
          }
          // Nảy nhẹ khi chọn hoặc đúng
          final scale = 1 + math.sin(t * math.pi) * 0.03;
          return Transform.scale(scale: scale, child: child);
        },
        child: Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: widget.onTap == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      widget.onTap!();
                    },
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: tile,
            ),
          ),
        ),
      ),
    );
  }
}
