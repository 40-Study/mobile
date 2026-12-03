import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Dải màu đầu bảng xếp hạng: chuyển sắc vai trò + tia sáng xoay chậm.
/// Cạnh dưới có "nắp" bo tròn màu nền để danh sách như đè lên dải.
class LeaderboardBand extends StatefulWidget {
  const LeaderboardBand({super.key, required this.child});

  final Widget child;

  /// Phần nắp bo tròn ở đáy dải.
  static const capHeight = AppSpacing.lg + 2;

  @override
  State<LeaderboardBand> createState() => _LeaderboardBandState();
}

class _LeaderboardBandState extends State<LeaderboardBand>
    with SingleTickerProviderStateMixin {
  // Xoay hữu hạn (không repeat) để không chặn pumpAndSettle/không tốn pin
  late final AnimationController _rays = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _rays.stop();
    } else if (!_rays.isAnimating && _rays.value == 0) {
      _rays.forward();
    }
  }

  @override
  void dispose() {
    _rays.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = context.tokens;
    final base = t.roleBandGradient(AppRole.student, cs);
    final onBand = t.onRoleBand(AppRole.student, cs);
    final band = t.roleBand(AppRole.student, cs);
    return DecoratedBox(
      decoration: BoxDecoration(
        // Trên cùng trùng màu AppBar, đậm dần xuống dưới
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [band, base.colors.last],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _RaysPainter(
                    turn: _rays,
                    color: onBand.withValues(alpha: 0.1),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: LeaderboardBand.capHeight),
            child: IconTheme.merge(
              data: IconThemeData(color: onBand),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: onBand),
                child: widget.child,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: -1,
            height: LeaderboardBand.capHeight + 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RaysPainter extends CustomPainter {
  _RaysPainter({required this.turn, required this.color})
    : super(repaint: turn);

  final Animation<double> turn;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.62);
    final radius = math.max(size.width, size.height) * 0.75;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0)],
        stops: const [0.1, 0.6],
      ).createShader(rect);
    const step = math.pi / 9; // 20°
    const wedge = math.pi * 8 / 180; // 8°
    final start = turn.value * math.pi / 6;
    for (var a = 0.0; a < math.pi * 2; a += step) {
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..arcTo(rect, start + a, wedge, false)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.color != color;
}

/// 1 vị trí trên bục: hạng, chữ trong avatar, phần chú thích (tên + điểm).
class PodiumSlot {
  const PodiumSlot({
    required this.rank,
    required this.initials,
    required this.caption,
  });

  final int rank;
  final String initials;
  final Widget caption;
}

/// Bục top 3 vàng/bạc/đồng; hạng 1 ở giữa có vương miện, bục mọc lên khi mở.
class LeaderboardPodium extends StatefulWidget {
  const LeaderboardPodium({super.key, required this.slots});

  /// Theo thứ tự hạng: [0] = nhất, [1] = nhì, [2] = ba (có thể thiếu).
  final List<PodiumSlot> slots;

  @override
  State<LeaderboardPodium> createState() => _LeaderboardPodiumState();
}

class _LeaderboardPodiumState extends State<LeaderboardPodium>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rise = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _rise.value = 1;
    } else if (_rise.value == 0 && !_rise.isAnimating) {
      _rise.forward();
    }
  }

  @override
  void dispose() {
    _rise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    PodiumSlot? at(int i) => i < widget.slots.length ? widget.slots[i] : null;
    // Thứ tự hiển thị: nhì · nhất · ba
    final order = [(at(1), 1, 0.15), (at(0), 0, 0.0), (at(2), 2, 0.3)];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.md,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (slot, pos, delay) in order)
            Expanded(
              flex: pos == 0 ? 115 : 100,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: slot == null
                    ? const SizedBox.shrink()
                    : _PodiumColumn(
                        slot: slot,
                        first: pos == 0,
                        blockHeight: switch (pos) {
                          0 => 92.0,
                          1 => 66.0,
                          _ => 50.0,
                        },
                        progress: CurvedAnimation(
                          parent: _rise,
                          curve: Interval(
                            delay,
                            math.min(1, delay + 0.7),
                            curve: AppMotion.standard,
                          ),
                        ),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.slot,
    required this.first,
    required this.blockHeight,
    required this.progress,
  });

  final PodiumSlot slot;
  final bool first;
  final double blockHeight;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    final onBand = t.onRoleBand(AppRole.student, cs);
    final medal =
        t.medalFor(slot.rank) ?? (fill: cs.outline, deep: cs.outlineVariant);
    final size = first ? 68.0 : 54.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeTransition(
          opacity: progress,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.surfaceContainerLowest,
                  border: Border.all(color: medal.fill, width: 3),
                  boxShadow: AppShadows.md,
                ),
                child: Padding(
                  padding: AppSpacing.paddingXs,
                  child: FittedBox(
                    child: Text(
                      slot.initials,
                      style: tt.titleLarge?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
              if (first)
                Positioned(
                  top: -24,
                  child: SizedBox(
                    width: 28,
                    height: 22,
                    child: CustomPaint(painter: _CrownPainter(t.medalGold)),
                  ),
                ),
              Positioned(
                bottom: -9,
                child: Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: medal.fill,
                    border: Border(
                      bottom: BorderSide(color: medal.deep, width: 2),
                    ),
                  ),
                  child: Text(
                    '${slot.rank}',
                    textScaler: TextScaler.noScaling,
                    style: tt.labelMedium?.copyWith(
                      color: t.onMedal,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        AppSpacing.vGap12,
        slot.caption,
        AppSpacing.vGap8,
        AnimatedBuilder(
          animation: progress,
          builder: (context, _) => Container(
            width: double.infinity,
            height: blockHeight * progress.value,
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.md + 2),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  onBand.withValues(alpha: 0.26),
                  onBand.withValues(alpha: 0.08),
                ],
              ),
            ),
            child: progress.value < 0.6
                ? null
                : Text(
                    '${slot.rank}',
                    textScaler: TextScaler.noScaling,
                    style: tt.headlineSmall?.copyWith(
                      color: onBand.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _CrownPainter extends CustomPainter {
  _CrownPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 28;
    final sy = size.height / 22;
    final path = Path()
      ..moveTo(2 * sx, 6 * sy)
      ..lineTo(8 * sx, 11 * sy)
      ..lineTo(14 * sx, 2 * sy)
      ..lineTo(20 * sx, 11 * sy)
      ..lineTo(26 * sx, 6 * sy)
      ..lineTo(24 * sx, 20 * sy)
      ..lineTo(4 * sx, 20 * sy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CrownPainter old) => old.color != color;
}

/// Chữ viết tắt cho avatar: 2 chữ đầu các từ; ẩn danh → "?".
String leaderboardInitials(String name, {bool anonymous = false}) {
  if (anonymous) return '?';
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '?';
  final list = words.toList();
  final chars = list.length == 1
      ? list.first.characters.take(2).toString()
      : '${list.first.characters.first}${list.last.characters.first}';
  return chars.toUpperCase();
}
