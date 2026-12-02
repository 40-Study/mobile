import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'illustration_motion.dart';

/// Trang 3: sơ đồ kết nối, đường nối vẽ dần, chấm chạy qua lại giữa các node.
class CommunityIllustration extends StatefulWidget {
  const CommunityIllustration({super.key, required this.isActive});

  final bool isActive;

  @override
  State<CommunityIllustration> createState() => _CommunityIllustrationState();
}

class _NodeSpec {
  const _NodeSpec(this.offset, this.icon, this.role, {this.inbound = false});

  /// Vị trí tâm node so với tâm khung.
  final Offset offset;
  final IconData icon;
  final AppRole role;

  /// Chấm chạy từ node vào tâm thay vì ngược lại.
  final bool inbound;
}

class _CommunityIllustrationState extends State<CommunityIllustration>
    with TickerProviderStateMixin, IllustrationMotion {
  @override
  Duration get introDuration => const Duration(milliseconds: 1200);

  @override
  bool get isActive => widget.isActive;

  static const _size = Size(280, 260);
  static const _nodes = [
    _NodeSpec(Offset(-76, -36), Icons.school_rounded, AppRole.parent),
    _NodeSpec(
      Offset(74, -42),
      Icons.workspace_premium_rounded,
      AppRole.student,
      inbound: true,
    ),
    _NodeSpec(Offset(88, 36), Icons.verified_user_rounded, AppRole.student),
    _NodeSpec(
      Offset(-66, 50),
      Icons.person_rounded,
      AppRole.teacher,
      inbound: true,
    ),
  ];

  @override
  void didUpdateWidget(CommunityIllustration old) {
    super.didUpdateWidget(old);
    syncActive(old.isActive);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final center = _size.center(Offset.zero);

    return SizedBox.fromSize(
      size: _size,
      child: AnimatedBuilder(
        animation: Listenable.merge([intro, loop]),
        builder: (context, _) {
          final lines = phase(0.15, 0.6);
          final travel = intro.value >= 1 ? 1.0 : 0.0;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: RadialDotsBackdrop(size: _size.width)),
              Positioned.fill(
                child: CustomPaint(
                  painter: _LinksPainter(
                    center: center,
                    targets: [for (final n in _nodes) center + n.offset],
                    inbound: [for (final n in _nodes) n.inbound],
                    draw: lines,
                    travel: travel,
                    loop: loop.value,
                    line: cs.outline,
                    dot: cs.primary,
                  ),
                ),
              ),
              for (var i = 0; i < _nodes.length; i++)
                _place(
                  center + _nodes[i].offset,
                  42,
                  phase(0.3 + i * 0.1, 0.55 + i * 0.1, Curves.easeOutBack),
                  _Node(
                    size: 42,
                    icon: _nodes[i].icon,
                    color: tokens.roleColor(_nodes[i].role, cs),
                    background: tokens.roleContainer(_nodes[i].role, cs),
                  ),
                ),
              _place(
                center,
                64,
                phase(0, 0.35, Curves.easeOutBack),
                _Node(
                  size: 64,
                  icon: Icons.groups_rounded,
                  color: cs.primary,
                  background: cs.surfaceContainerLowest,
                  halo: cs.primary.withValues(alpha: 0.12),
                ),
              ),
              Positioned(
                top: 4,
                left: 0,
                right: 0,
                child: Center(
                  child: riseIn(
                    phase(0.7, 0.95),
                    IllustrationPill(child: Text(l10n.onboardingMentorsLabel)),
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                left: 12,
                child: riseIn(
                  phase(0.78, 1),
                  IllustrationPill(child: Text(l10n.onboardingLearnersLabel)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _place(Offset c, double size, double t, Widget child) {
    return Positioned(
      left: c.dx - size / 2,
      top: c.dy - size / 2,
      child: Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: t, child: child),
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({
    required this.size,
    required this.icon,
    required this.color,
    required this.background,
    this.halo,
  });

  final double size;
  final IconData icon;
  final Color color;
  final Color background;
  final Color? halo;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        boxShadow: [
          if (halo != null) BoxShadow(color: halo!, spreadRadius: 8),
          BoxShadow(
            color: halo == null
                ? color.withValues(alpha: 0.3)
                : cs.outlineVariant,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: size * 0.46),
    );
  }
}

class _LinksPainter extends CustomPainter {
  _LinksPainter({
    required this.center,
    required this.targets,
    required this.inbound,
    required this.draw,
    required this.travel,
    required this.loop,
    required this.line,
    required this.dot,
  });

  final Offset center;
  final List<Offset> targets;
  final List<bool> inbound;

  /// 0..1 độ dài đường đã vẽ.
  final double draw;

  /// 1 khi đã xong intro, bật chấm chạy.
  final double travel;
  final double loop;
  final Color line;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    if (draw <= 0) return;
    final stroke = Paint()
      ..color = line
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = dot;
    for (var i = 0; i < targets.length; i++) {
      final end = Offset.lerp(center, targets[i], draw)!;
      _dashed(canvas, center, end, stroke);
      if (travel > 0) {
        // Mỗi đường lệch pha để chấm không chạy đồng loạt
        final t = (loop + i * 0.27) % 1;
        final p = inbound[i] ? 1 - t : t;
        final pos = Offset(
          lerpDouble(center.dx, targets[i].dx, p)!,
          lerpDouble(center.dy, targets[i].dy, p)!,
        );
        canvas.drawCircle(pos, 3.5, fill);
      }
    }
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    final total = (b - a).distance;
    if (total == 0) return;
    final dir = (b - a) / total;
    const dash = 4.0;
    const gap = 5.0;
    for (var d = 0.0; d < total; d += dash + gap) {
      final e = (d + dash).clamp(0.0, total);
      canvas.drawLine(a + dir * d, a + dir * e, paint);
    }
  }

  @override
  bool shouldRepaint(_LinksPainter old) =>
      old.draw != draw ||
      old.loop != loop ||
      old.travel != travel ||
      old.line != line ||
      old.dot != dot;
}
