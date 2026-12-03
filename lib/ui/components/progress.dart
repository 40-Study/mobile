import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/theme.dart';

/// Thanh tiến độ bo tròn, chạy từ 0 tới [value] khi hiện lần đầu.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.color,
    this.trackColor,
    this.height = 10,
    this.semanticLabel,
  });

  /// 0..1
  final double value;
  final Color? color;
  final Color? trackColor;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: '${(v * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: v),
        duration: AppMotion.of(context, AppMotion.slow),
        curve: AppMotion.standard,
        builder: (context, t, _) => ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: trackColor ?? scheme.surfaceContainerHighest),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: t,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: color ?? context.tokens.success,
                      borderRadius: BorderRadius.circular(height),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Vòng điểm: chạy từ 0 tới [value], số ở giữa đếm theo.
class ScoreRing extends StatelessWidget {
  const ScoreRing({
    super.key,
    required this.value,
    this.size = 160,
    this.stroke = 14,
    this.color,
    this.label,
  });

  /// 0..1
  final double value;
  final double size;
  final double stroke;
  final Color? color;

  /// Text giữa vòng; mặc định là phần trăm.
  final String Function(double t)? label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ringColor = color ?? context.tokens.success;
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      value: '${(v * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: v),
        duration: AppMotion.of(context, AppMotion.emphasis),
        curve: AppMotion.standard,
        builder: (context, t, _) => SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _RingPainter(
              t: t,
              color: ringColor,
              track: scheme.surfaceContainerHighest,
              stroke: stroke,
            ),
            child: Center(
              child: ExcludeSemantics(
                child: Text(
                  label?.call(t) ?? '${(t * 100).round()}%',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.t,
    required this.color,
    required this.track,
    required this.stroke,
  });

  final double t;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, base..color = track);
    if (t > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * t,
        false,
        base..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.t != t || old.color != color || old.track != track;
}
