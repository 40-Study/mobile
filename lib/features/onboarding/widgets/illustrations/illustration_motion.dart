import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// State dùng chung cho illustration: chạy [intro] mỗi lần trang active,
/// [loop] lặp nhẹ khi đang active. Giảm chuyển động thì đứng ở trạng thái cuối.
mixin IllustrationMotion<T extends StatefulWidget>
    on State<T>, TickerProviderStateMixin<T> {
  late final AnimationController intro = AnimationController(
    vsync: this,
    duration: introDuration,
  );
  late final AnimationController loop = AnimationController(
    vsync: this,
    duration: loopDuration,
  );

  Duration get introDuration;
  Duration get loopDuration => const Duration(milliseconds: 2400);
  bool get isActive;

  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.reduced(context);
    if (_reduced) {
      intro.value = 1;
      loop.stop();
    } else if (isActive && !intro.isAnimating && intro.value == 0) {
      _play();
    }
  }

  void syncActive(bool wasActive) {
    if (_reduced) return;
    if (isActive && !wasActive) {
      _play();
    } else if (!isActive && wasActive) {
      // Reset để lần quay lại trang chạy lại từ đầu
      intro.value = 0;
      loop.stop();
    }
  }

  void _play() {
    intro.forward(from: 0);
    loop.repeat();
  }

  @override
  void dispose() {
    intro.dispose();
    loop.dispose();
    super.dispose();
  }

  /// Tiến độ 0..1 của intro trong khoảng [begin, end], có curve.
  double phase(double begin, double end, [Curve curve = Curves.easeOutCubic]) {
    final t = ((intro.value - begin) / (end - begin)).clamp(0.0, 1.0);
    return curve.transform(t);
  }
}

/// Lưới chấm mờ dần từ tâm, nền cho illustration (không bong bóng).
class RadialDotsBackdrop extends StatelessWidget {
  const RadialDotsBackdrop({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: _RadialDotsPainter(color.withValues(alpha: 0.26)),
      ),
    );
  }
}

class _RadialDotsPainter extends CustomPainter {
  _RadialDotsPainter(this.color);

  final Color color;
  static const double _gap = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxR = size.shortestSide / 2;
    final paint = Paint();
    for (var y = _gap / 2; y < size.height; y += _gap) {
      for (var x = _gap / 2; x < size.width; x += _gap) {
        final d = (Offset(x, y) - c).distance / maxR;
        if (d >= 1) continue;
        // Đậm ở giữa, mờ dần ra mép
        final fade = (1 - d) * (1 - d);
        paint.color = color.withValues(alpha: color.a * fade);
        canvas.drawCircle(Offset(x, y), 1.3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_RadialDotsPainter old) => old.color != color;
}

/// Pill nhãn nhỏ nổi trên illustration.
class IllustrationPill extends StatelessWidget {
  const IllustrationPill({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: cs.outlineVariant, width: 1.5),
        boxShadow: [
          BoxShadow(color: cs.outlineVariant, offset: const Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs + 2,
        ),
        child: DefaultTextStyle.merge(
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: cs.onSurface),
          child: child,
        ),
      ),
    );
  }
}

/// Fade + trượt lên theo tiến độ [t].
Widget riseIn(double t, Widget child, {double dy = 12}) => Opacity(
  opacity: t,
  child: Transform.translate(offset: Offset(0, dy * (1 - t)), child: child),
);
