import 'package:flutter/material.dart';

import '../../theme/theme.dart';

/// Dải nền đầu màn theo vai trò: màu container + lưới chấm mờ dần.
/// Đặt sau nội dung (Stack) hoặc làm nền cho header.
class RoleHeaderBand extends StatelessWidget {
  const RoleHeaderBand({
    super.key,
    required this.role,
    this.height = 200,
    this.child,
  });

  final AppRole role;
  final double height;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final tone = tokens.roleContainer(role, scheme);
    final dot = tokens.roleColor(role, scheme).withValues(alpha: 0.16);

    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.xl + 4),
        ),
        child: RepaintBoundary(
          child: CustomPaint(
            painter: DotGridPainter(background: tone, dot: dot),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Lưới chấm mờ dần theo đường chéo; vẽ 1 lần, không animate.
class DotGridPainter extends CustomPainter {
  DotGridPainter({required this.background, required this.dot});

  final Color background;
  final Color dot;
  static const double _gap = 14;
  static const double _radius = 1.3;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final paint = Paint();
    final diag = size.width + size.height;
    for (var y = _gap / 2; y < size.height; y += _gap) {
      for (var x = _gap / 2; x < size.width; x += _gap) {
        // Đậm ở góc trên trái, mờ dần về góc dưới phải
        final fade = 1 - ((x + y * 1.6) / (diag * 0.9)).clamp(0.0, 1.0);
        if (fade <= 0.02) continue;
        paint.color = dot.withValues(alpha: dot.a * fade);
        canvas.drawCircle(Offset(x, y), _radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(DotGridPainter old) =>
      old.background != background || old.dot != dot;
}
