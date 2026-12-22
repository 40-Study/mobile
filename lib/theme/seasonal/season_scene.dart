// Dữ liệu path SVG chép từ mockup nên giữ nguyên một dòng; các lệnh vẽ
// nhiều dòng xen save/restore không gom cascade được hết.
// ignore_for_file: cascade_invocations, lines_longer_than_80_chars

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'season_decor.dart';
import 'theme_variant.dart';

/// Cảnh header theo chủ đề mùa: trời, lớp xa/giữa/gần, hạt rơi 3 lớp và Owly.
///
/// Vẽ theo khung thiết kế 390x256 (mockup), neo đáy và co giãn theo chiều
/// rộng. Thứ tự lớp: cảnh sau, Owly, hạt/cành tiền cảnh (nhòe), rồi [child]
/// (chữ, nút) trên cùng. Giảm chuyển động thì đứng yên ở một khung hình.
class SeasonScene extends StatefulWidget {
  const SeasonScene({
    super.key,
    required this.decor,
    required this.child,
    this.showOwl = true,
  });

  final SeasonDecor decor;
  final Widget child;
  final bool showOwl;

  @override
  State<SeasonScene> createState() => _SeasonSceneState();
}

class _SeasonSceneState extends State<SeasonScene>
    with SingleTickerProviderStateMixin {
  // Mọi chu kỳ chia hết 60s nên vòng lặp nối liền, không giật
  static const _cycle = Duration(seconds: 60);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _cycle,
    // Khung tĩnh khi giảm chuyển động: giữa chu kỳ, hạt đã rải đều
    value: 0.37,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduced) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _ScenePainter(
                  decor: widget.decor,
                  time: _controller,
                  front: false,
                ),
              ),
            ),
          ),
        ),
        if (widget.showOwl)
          Positioned.fill(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _OwlPainter(
                    decor: widget.decor,
                    time: _controller,
                    accent: primary,
                  ),
                ),
              ),
            ),
          ),
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _ScenePainter(
                    decor: widget.decor,
                    time: _controller,
                    front: true,
                  ),
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

// ─── Khung toạ độ mockup ────────────────────────────────────────────────────

const double _designW = 390;
const double _designH = 256;

/// Đổi toạ độ mockup (390x256, neo đáy) sang canvas thật.
class _Frame {
  _Frame(this.size) : k = size.width / _designW;

  final Size size;
  final double k;

  double x(double v) => v * k;
  double y(double v) => size.height - (_designH - v) * k;
  Offset at(double px, double py) => Offset(x(px), y(py));
}

/// Parser path SVG tối giản (M L H V C Q T Z, toạ độ tuyệt đối).
Path _svg(String d, Offset Function(double x, double y) map) {
  final tokens = RegExp(
    r'[MLHVCQTZ]|-?\d*\.?\d+',
  ).allMatches(d).map((m) => m.group(0)!).toList();
  final path = Path();
  var i = 0;
  var cmd = 'M';
  var cx = 0.0, cy = 0.0, sx = 0.0, sy = 0.0;
  double? qx, qy;
  double n() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (RegExp(r'[A-Z]').hasMatch(tokens[i])) cmd = tokens[i++];
    switch (cmd) {
      case 'M':
        cx = n();
        cy = n();
        sx = cx;
        sy = cy;
        final p = map(cx, cy);
        path.moveTo(p.dx, p.dy);
        cmd = 'L';
        qx = null;
      case 'L':
        cx = n();
        cy = n();
        final p = map(cx, cy);
        path.lineTo(p.dx, p.dy);
        qx = null;
      case 'H':
        cx = n();
        final p = map(cx, cy);
        path.lineTo(p.dx, p.dy);
        qx = null;
      case 'V':
        cy = n();
        final p = map(cx, cy);
        path.lineTo(p.dx, p.dy);
        qx = null;
      case 'C':
        final a = map(n(), n());
        final b = map(n(), n());
        cx = n();
        cy = n();
        final p = map(cx, cy);
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, p.dx, p.dy);
        qx = null;
      case 'Q':
        qx = n();
        qy = n();
        cx = n();
        cy = n();
        final c = map(qx, qy);
        final p = map(cx, cy);
        path.quadraticBezierTo(c.dx, c.dy, p.dx, p.dy);
      case 'T':
        // Điểm điều khiển phản chiếu từ đoạn Q/T trước
        final rx = qx == null ? cx : 2 * cx - qx;
        final ry = qy == null || qx == null ? cy : 2 * cy - qy;
        qx = rx;
        qy = ry;
        cx = n();
        cy = n();
        final c = map(rx, ry);
        final p = map(cx, cy);
        path.quadraticBezierTo(c.dx, c.dy, p.dx, p.dy);
      case 'Z':
        path.close();
        cx = sx;
        cy = sy;
        qx = null;
      default:
        i++;
    }
  }
  return path;
}

double _wave(double t, double period, [double phase = 0]) =>
    0.5 - 0.5 * math.cos(2 * math.pi * (t / period + phase));

double _frac(double v) => v - v.floorToDouble();

/// Hiện dần đầu chu kỳ, mờ dần cuối chu kỳ.
double _fade(double p, {double inEnd = 0.1, double outStart = 0.85}) {
  if (p < inEnd) return p / inEnd;
  if (p > outStart) return (1 - p) / (1 - outStart);
  return 1;
}

const _leaf = 'M0 -9 C6 -4 6 4 0 9 C-6 4 -6 -4 0 -9 Z';

// ─── Cảnh ──────────────────────────────────────────────────────────────────

class _ScenePainter extends CustomPainter {
  _ScenePainter({required this.decor, required this.time, required this.front})
    : super(repaint: time);

  final SeasonDecor decor;
  final Animation<double> time;
  final bool front;

  @override
  void paint(Canvas canvas, Size size) {
    final f = _Frame(size);
    final t = time.value * 60;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    if (front) {
      switch (decor.variant) {
        case AppThemeVariant.winter:
          _winterFront(canvas, f, t);
        case AppThemeVariant.spring:
          _springFront(canvas, f, t);
        case AppThemeVariant.summer:
          _summerFront(canvas, f, t);
        case AppThemeVariant.autumn:
          _autumnFront(canvas, f, t);
        case AppThemeVariant.classic:
          break;
      }
    } else {
      _sky(canvas, f);
      switch (decor.variant) {
        case AppThemeVariant.winter:
          _winter(canvas, f, t);
        case AppThemeVariant.spring:
          _spring(canvas, f, t);
        case AppThemeVariant.summer:
          _summer(canvas, f, t);
        case AppThemeVariant.autumn:
          _autumn(canvas, f, t);
        case AppThemeVariant.classic:
          break;
      }
    }
    canvas.restore();
  }

  // Lớp xa trôi 5px, lớp giữa 11px cùng nhịp: tạo cảm giác parallax
  double _farDx(double t) => -5 * _wave(t, 20);
  double _midDx(double t) => -11 * _wave(t, 20);

  Path _p(_Frame f, String d, {double dx = 0, double dy = 0}) =>
      _svg(d, (x, y) => f.at(x + dx, y + dy));

  Paint _fill(Color c, {double opacity = 1, double blur = 0}) {
    final paint = Paint()
      ..isAntiAlias = true
      ..color = c.withValues(alpha: c.a * opacity);
    if (blur > 0) paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    return paint;
  }

  Paint _stroke(Color c, double width, _Frame f, {double opacity = 1}) =>
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * f.k
        ..strokeCap = StrokeCap.round
        ..color = c.withValues(alpha: c.a * opacity);

  void _sky(Canvas canvas, _Frame f) {
    final rect = Offset.zero & f.size;
    canvas.drawRect(
      rect,
      Paint()..shader = decor.skyGradient.createShader(rect),
    );
    final center = f.at(decor.glowAt.dx, decor.glowAt.dy);
    final radius = 120 * f.k;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [decor.glow, decor.glow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _haze(Canvas canvas, _Frame f) => canvas.drawRect(
    Rect.fromLTRB(0, f.y(150), f.size.width, f.size.height),
    _fill(decor.skyBottom, opacity: 0.35),
  );

  void _shadow(Canvas canvas, _Frame f, double t) {
    final up = _wave(t, 3);
    final c = f.at(316, 217);
    canvas.drawOval(
      Rect.fromCenter(
        center: c,
        width: 60 * f.k * (1 - 0.14 * up),
        height: 9 * f.k,
      ),
      _fill(Colors.black, opacity: decor.shadowOpacity * (1 - 0.25 * up)),
    );
  }

  /// Hạt rơi thẳng (tuyết) từ trên xuống hết chiều cao header.
  void _fall(
    Canvas canvas,
    _Frame f,
    double t,
    List<double> xs,
    double r,
    List<double> durs,
    Color color, {
    double opacity = 1,
    double blur = 0,
  }) {
    for (var i = 0; i < xs.length; i++) {
      final dur = durs[i % durs.length];
      final p = _frac(t / dur + i * 0.37);
      final y = -10 + p * (f.size.height + 20);
      canvas.drawCircle(
        Offset(f.x(xs[i]), y),
        r * f.k,
        _fill(color, opacity: opacity * _fade(p), blur: blur),
      );
    }
  }

  /// Cánh hoa trôi chéo và xoay.
  void _drift(
    Canvas canvas,
    _Frame f,
    double t,
    List<Offset> starts,
    Size petal,
    List<double> durs,
    Offset travel,
    double turns, {
    double blur = 0,
  }) {
    for (var i = 0; i < starts.length; i++) {
      final dur = durs[i % durs.length];
      final p = _frac(t / dur + i * 0.29);
      final s = f.at(starts[i].dx, starts[i].dy);
      canvas
        ..save()
        ..translate(s.dx + travel.dx * p * f.k, s.dy + travel.dy * p * f.k)
        ..rotate(turns * 2 * math.pi * p);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: petal.width * 2 * f.k,
          height: petal.height * 2 * f.k,
        ),
        _fill(decor.particle, opacity: _fade(p, outStart: 0.8), blur: blur),
      );
      canvas.restore();
    }
  }

  /// Lá rơi lắc lư (zigzag) và xoay.
  void _leaves(
    Canvas canvas,
    _Frame f,
    double t,
    List<double> xs,
    double scale,
    List<double> durs, {
    bool near = false,
    double blur = 0,
  }) {
    final fall = f.size.height / f.k + 20;
    for (var i = 0; i < xs.length; i++) {
      final dur = durs[i % durs.length];
      final p = _frac(t / dur + i * 0.41);
      final double ox;
      final double oy;
      final double rot;
      if (near) {
        ox = p < 0.5 ? -26 * (p / 0.5) : -26 + 36 * ((p - 0.5) / 0.5);
        oy = -20 + (fall + 20) * p;
        rot = 320 * p;
      } else {
        ox = p < 0.35
            ? 14 * (p / 0.35)
            : p < 0.65
            ? 14 - 24 * ((p - 0.35) / 0.3)
            : -10 + 18 * ((p - 0.65) / 0.35);
        oy = -12 + (fall + 12) * p;
        rot = 270 * p;
      }
      canvas
        ..save()
        ..translate(f.x(xs[i] + ox), oy * f.k)
        ..rotate(rot * math.pi / 180)
        ..scale(scale);
      canvas.drawPath(
        _svg(_leaf, (x, y) => Offset(x * f.k, y * f.k)),
        _fill(
          i.isEven ? decor.particle : decor.particleAlt,
          opacity: _fade(p, outStart: 0.9),
          blur: blur,
        ),
      );
      canvas.restore();
    }
  }

  void _pine(
    Canvas canvas,
    _Frame f,
    double x,
    double base,
    double h,
    double dx,
  ) {
    final pts = <Offset>[
      Offset(x, base - h),
      Offset(x + h * .34, base - h * .42),
      Offset(x + h * .2, base - h * .42),
      Offset(x + h * .42, base - h * .02),
      Offset(x + h * .06, base - h * .02),
      Offset(x + h * .06, base + 2),
      Offset(x - h * .06, base + 2),
      Offset(x - h * .06, base - h * .02),
      Offset(x - h * .42, base - h * .02),
      Offset(x - h * .2, base - h * .42),
      Offset(x - h * .34, base - h * .42),
    ];
    final path = Path()
      ..addPolygon([for (final p in pts) f.at(p.dx + dx, p.dy)], true);
    canvas.drawPath(path, _fill(decor.mid));
  }

  // ── Đông ──
  void _winter(Canvas canvas, _Frame f, double t) {
    _fall(
      canvas,
      f,
      t,
      const [30, 72, 118, 160, 196, 228, 262, 300, 338, 372],
      1.3,
      const [15, 20, 30],
      decor.particle,
      opacity: .75,
      blur: .4,
    );
    final far = _farDx(t);
    canvas.drawPath(
      _p(
        f,
        'M-20 256 L-20 184 L40 174 L92 180 L150 168 L200 176 L236 150 L270 120 L298 140 L336 100 L370 128 L410 112 L410 256 Z',
        dx: far,
      ),
      _fill(decor.far),
    );
    canvas.drawPath(
      _p(
        f,
        'M260 129 L270 120 L281 131 L275 128 L270 134 L265 129 Z M325 111 L336 100 L349 114 L342 111 L336 118 L330 112 Z',
        dx: far,
      ),
      _fill(decor.farAccent),
    );
    _haze(canvas, f);
    final mid = _midDx(t);
    for (final (x, base, h) in const [
      (206.0, 206.0, 30.0),
      (232.0, 208.0, 44.0),
      (256.0, 206.0, 24.0),
      (380.0, 206.0, 50.0),
      (404.0, 208.0, 34.0),
      (30.0, 210.0, 22.0),
    ]) {
      _pine(canvas, f, x, base, h, mid);
    }
    _fall(
      canvas,
      f,
      t,
      const [180, 214, 246, 280, 320, 352, 384, 120, 60],
      2.6,
      const [10, 12, 15],
      decor.particle,
      opacity: .95,
    );
    canvas.drawPath(
      _p(
        f,
        'M-20 256 L-20 214 C80 208 190 212 250 206 C300 202 360 200 410 204 L410 256 Z',
      ),
      _fill(decor.near),
    );
    canvas.drawPath(
      _p(f, 'M-20 256 L-20 222 C100 216 230 222 410 214 L410 256 Z'),
      _fill(decor.nearShade, opacity: .55),
    );
    _shadow(canvas, f, t);
  }

  void _winterFront(Canvas canvas, _Frame f, double t) => _fall(
    canvas,
    f,
    t,
    const [226, 296, 364],
    5,
    const [5, 6, 6],
    decor.particle,
    opacity: .9,
    blur: 1.6,
  );

  // ── Xuân ──
  void _spring(Canvas canvas, _Frame f, double t) {
    _drift(
      canvas,
      f,
      t,
      const [
        Offset(220, 20),
        Offset(260, 40),
        Offset(300, 10),
        Offset(350, 30),
        Offset(380, 60),
        Offset(180, 50),
      ],
      const Size(2.2, 1.4),
      const [15, 20, 30],
      const Offset(-70, 150),
      .66,
      blur: .4,
    );
    final far = _farDx(t);
    canvas.drawPath(
      _p(
        f,
        'M-20 256 L-20 192 C60 180 120 190 180 184 C240 176 300 152 360 158 C390 162 400 160 410 158 L410 256 Z',
        dx: far,
      ),
      _fill(decor.far),
    );
    for (final (x, y, r) in const [
      (300.0, 150.0, 11.0),
      (312.0, 146.0, 9.0),
      (352.0, 152.0, 8.0),
      (220.0, 176.0, 7.0),
    ]) {
      canvas.drawCircle(
        f.at(x + far, y),
        r * f.k,
        _fill(decor.farAccent, opacity: .45),
      );
    }
    _haze(canvas, f);
    final mid = _midDx(t);
    canvas.drawPath(
      _p(
        f,
        'M-20 256 L-20 206 C80 198 180 206 260 198 C320 192 370 188 410 192 L410 256 Z',
        dx: mid,
      ),
      _fill(decor.mid),
    );
    canvas.drawRect(
      Rect.fromLTWH(f.x(383 + mid), f.y(168), 4 * f.k, 26 * f.k),
      _fill(decor.wood),
    );
    for (final (x, y, r) in const [
      (385.0, 162.0, 16.0),
      (370.0, 172.0, 11.0),
      (398.0, 174.0, 11.0),
    ]) {
      canvas.drawCircle(f.at(x + mid, y), r * f.k, _fill(decor.midAccent));
    }
    canvas.drawPath(
      _p(f, 'M-20 256 L-20 218 C100 212 220 216 410 210 L410 256 Z'),
      _fill(decor.near),
    );
    canvas.drawPath(
      _p(
        f,
        'M60 216 L57 209 M64 216 L65 208 M68 216 L72 210 M200 214 L197 208 M204 214 L206 207 M372 211 L369 204 M376 211 L378 203',
      ),
      _stroke(decor.nearShade, 1.6, f),
    );
    _shadow(canvas, f, t);
    _drift(
      canvas,
      f,
      t,
      const [
        Offset(300, 86),
        Offset(250, 94),
        Offset(352, 76),
        Offset(326, 80),
      ],
      const Size(3.8, 2.4),
      const [10, 12, 10],
      const Offset(-70, 150),
      .66,
    );
  }

  void _springFront(Canvas canvas, _Frame f, double t) {
    final pivot = f.at(390, 64);
    canvas
      ..save()
      ..translate(pivot.dx, pivot.dy)
      ..rotate(2 * math.pi / 180 * math.sin(2 * math.pi * t / 6))
      ..translate(-pivot.dx, -pivot.dy);
    canvas.drawPath(
      _p(f, 'M394 62 C340 66 300 74 262 84 M300 80 C290 68 284 64 276 62'),
      _stroke(decor.wood, 3.5, f),
    );
    for (final (x, y, s) in const [
      (354.0, 68.0, .9),
      (300.0, 80.0, 1.0),
      (270.0, 82.0, .75),
    ]) {
      for (final (px, py) in const [
        (0.0, -7.0),
        (7.0, -2.0),
        (4.0, 6.0),
        (-4.0, 6.0),
        (-7.0, -2.0),
      ]) {
        canvas.drawCircle(
          f.at(x + px * s, y + py * s),
          6 * s * f.k,
          _fill(decor.particle),
        );
      }
    }
    for (final (x, y, r) in const [
      (354.0, 68.0, 2.3),
      (300.0, 80.0, 2.6),
      (270.0, 82.0, 2.0),
      (276.0, 62.0, 4.0),
      (326.0, 74.0, 3.0),
    ]) {
      canvas.drawCircle(f.at(x, y), r * f.k, _fill(decor.particleAlt));
    }
    canvas.restore();
    _drift(
      canvas,
      f,
      t,
      const [Offset(330, 70), Offset(270, 84), Offset(380, 50)],
      const Size(7, 4.5),
      const [6, 7.5, 6],
      const Offset(-110, 220),
      .83,
      blur: 1.6,
    );
  }

  // ── Hè ──
  void _summer(Canvas canvas, _Frame f, double t) {
    // Mây trôi chậm, hai đám lệch nhịp
    _cloud(canvas, f, 150 + 14 * math.sin(2 * math.pi * t / 30), 74, 1, .9);
    _cloud(
      canvas,
      f,
      300 + 14 * math.sin(2 * math.pi * t / 20 + 1),
      112,
      .7,
      .7,
    );
    final sun = f.at(232, 50);
    canvas
      ..drawCircle(sun, 14 * f.k, _fill(decor.particle))
      ..save()
      ..translate(sun.dx, sun.dy)
      ..rotate(2 * math.pi * t / 30);
    final ray = _stroke(decor.particle, 3, f);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        Offset(math.cos(a), math.sin(a)) * 19 * f.k,
        Offset(math.cos(a), math.sin(a)) * 25 * f.k,
        ray,
      );
    }
    canvas.restore();
    final far = _farDx(t);
    canvas.drawRect(
      Rect.fromLTRB(0, f.y(170), f.size.width, f.size.height),
      _fill(decor.far),
    );
    canvas.drawPath(
      _p(f, 'M330 171 C340 160 360 158 372 171 Z', dx: far),
      _fill(decor.mid, opacity: .7),
    );
    // Thuyền buồm bập bềnh trên biển xa
    final bob = _wave(t, 5);
    canvas.save();
    final boat = f.at(155 + far, 170);
    canvas
      ..translate(boat.dx, boat.dy - 1.5 * f.k * bob)
      ..rotate(-2 * math.pi / 180 * bob)
      ..translate(-boat.dx, -boat.dy);
    canvas.drawPath(
      _p(f, 'M146 170 H164 L161 174 H149 Z', dx: far),
      _fill(decor.mid),
    );
    canvas.drawPath(
      _p(f, 'M155 169 V154 L164 168 Z', dx: far),
      _fill(decor.particleAlt),
    );
    canvas.restore();
    canvas.drawRect(
      Rect.fromLTRB(0, f.y(168), f.size.width, f.y(173)),
      _fill(decor.skyBottom, opacity: .6),
    );
    final mid = _midDx(t);
    canvas.drawRect(
      Rect.fromLTRB(0, f.y(186), f.size.width, f.size.height),
      _fill(decor.mid),
    );
    final w1 = -50 * _frac(t / 6);
    canvas.drawPath(
      _p(
        f,
        'M-50 180 Q-37.5 176 -25 180 ${List.generate(19, (i) => 'T${i * 25} 180').join(' ')}',
        dx: w1 + mid,
      ),
      _stroke(decor.midAccent, 1.2, f, opacity: .55),
    );
    final w2 = -50 * (1 - _frac(t / 4));
    canvas.drawPath(
      _p(
        f,
        'M-50 194 Q-25 186 0 194 ${List.generate(10, (i) => 'T${50 + i * 50} 194').join(' ')}',
        dx: w2 + mid,
      ),
      _stroke(decor.midAccent, 2.4, f, opacity: .8),
    );
    // Nắng lấp lánh trên mặt nước
    for (final (i, (x, y)) in const [
      (60.0, 178.0),
      (128.0, 184.0),
      (204.0, 176.0),
      (276.0, 190.0),
      (356.0, 180.0),
    ].indexed) {
      final s = _wave(t, 3, i * 0.3);
      canvas.save();
      final c = f.at(x, y);
      canvas
        ..translate(c.dx, c.dy)
        ..scale(.2 + .8 * s);
      canvas.drawPath(
        _svg(
          'M0 -3 L.8 -.8 L3 0 L.8 .8 L0 3 L-.8 .8 L-3 0 L-.8 -.8 Z',
          (px, py) => Offset(px * f.k, py * f.k),
        ),
        _fill(Colors.white, opacity: s),
      );
      canvas.restore();
    }
    canvas.drawPath(
      _p(
        f,
        'M-20 256 L-20 216 C80 206 180 212 250 206 C310 202 360 200 410 204 L410 256 Z',
      ),
      _fill(decor.near),
    );
    canvas.drawPath(
      _p(
        f,
        'M40 222 Q60 218 80 222 M150 218 Q170 214 190 218 M260 214 Q276 211 292 214',
      ),
      _stroke(decor.nearShade, 2, f),
    );
    _shadow(canvas, f, t);
  }

  void _cloud(
    Canvas canvas,
    _Frame f,
    double x,
    double y,
    double s,
    double opacity,
  ) {
    final paint = _fill(decor.particleAlt, opacity: opacity);
    for (final (dx, dy, r) in const [
      (8.0, -4.0, 9.0),
      (22.0, -10.0, 13.0),
      (36.0, -4.0, 9.0),
      (22.0, 0.0, 10.0),
    ]) {
      canvas.drawCircle(f.at(x + dx * s, y + dy * s), r * s * f.k, paint);
    }
  }

  void _summerFront(Canvas canvas, _Frame f, double t) {
    final pivot = f.at(410, 42);
    canvas
      ..save()
      ..translate(pivot.dx, pivot.dy)
      ..rotate(2 * math.pi / 180 * math.sin(2 * math.pi * t / 6))
      ..translate(-pivot.dx, -pivot.dy);
    canvas.drawPath(
      _p(f, 'M414 46 C390 62 370 78 346 104'),
      _stroke(decor.wood, 3, f),
    );
    final leaf = _fill(decor.foliage, blur: 1.4);
    for (final (x, y, r) in const [
      (396.0, 52.0, 60.0),
      (388.0, 72.0, -20.0),
      (376.0, 62.0, 70.0),
      (368.0, 84.0, -10.0),
      (360.0, 76.0, 80.0),
      (350.0, 98.0, 10.0),
      (346.0, 92.0, 95.0),
    ]) {
      final c = f.at(x, y);
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(r * math.pi / 180);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 26 * f.k, height: 8 * f.k),
        leaf,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  // ── Thu ──
  void _autumn(Canvas canvas, _Frame f, double t) {
    _leaves(
      canvas,
      f,
      t,
      const [180, 214, 250, 286, 318, 350, 382, 130],
      .5,
      const [15, 20, 30],
      blur: .4,
    );
    final far = _farDx(t);
    canvas.drawPath(
      _p(
        f,
        'M-20 256 L-20 188 C60 178 140 186 200 180 C260 172 320 160 410 166 L410 256 Z',
        dx: far,
      ),
      _fill(decor.far),
    );
    for (final (x, y, r) in const [
      (280.0, 164.0, 9.0),
      (296.0, 160.0, 11.0),
      (322.0, 162.0, 8.0),
      (220.0, 176.0, 7.0),
    ]) {
      canvas.drawCircle(f.at(x + far, y), r * f.k, _fill(decor.farAccent));
    }
    _haze(canvas, f);
    final mid = _midDx(t);
    canvas.drawPath(
      _p(
        f,
        'M-20 256 L-20 208 C80 200 180 206 260 200 C320 196 370 192 410 196 L410 256 Z',
        dx: mid,
      ),
      _fill(decor.midAccent),
    );
    canvas.drawRect(
      Rect.fromLTWH(f.x(212 + mid), f.y(184), 4 * f.k, 18 * f.k),
      _fill(decor.wood),
    );
    canvas.drawRect(
      Rect.fromLTWH(f.x(384 + mid), f.y(168), 5 * f.k, 30 * f.k),
      _fill(decor.wood),
    );
    for (final (x, y, r) in const [
      (214.0, 178.0, 12.0),
      (386.0, 158.0, 20.0),
      (368.0, 170.0, 12.0),
    ]) {
      canvas.drawCircle(f.at(x + mid, y), r * f.k, _fill(decor.mid));
    }
    for (final (x, y, r) in const [(222.0, 172.0, 7.0), (400.0, 166.0, 13.0)]) {
      canvas.drawCircle(f.at(x + mid, y), r * f.k, _fill(decor.particleAlt));
    }
    _leaves(
      canvas,
      f,
      t,
      const [196, 238, 288, 334, 374],
      1,
      const [10, 12, 10, 12],
    );
    canvas.drawPath(
      _p(f, 'M-20 256 L-20 218 C100 212 220 216 410 210 L410 256 Z'),
      _fill(decor.near),
    );
    canvas.drawPath(
      _p(
        f,
        'M262 222 C272 206 296 204 306 214 C318 202 348 202 368 214 C378 210 390 212 392 218 L392 226 L262 226 Z',
      ),
      _fill(decor.particle, opacity: .7),
    );
    for (final (x, y, r, alt) in const [
      (270.0, 216.0, 70.0, true),
      (378.0, 214.0, -50.0, false),
      (120.0, 220.0, 20.0, true),
    ]) {
      final c = f.at(x, y);
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(r * math.pi / 180);
      canvas.drawPath(
        _svg(_leaf, (px, py) => Offset(px * f.k, py * f.k)),
        _fill(alt ? decor.particleAlt : decor.particle),
      );
      canvas.restore();
    }
    _shadow(canvas, f, t);
  }

  void _autumnFront(Canvas canvas, _Frame f, double t) => _leaves(
    canvas,
    f,
    t,
    const [250, 330, 372],
    1.9,
    const [6, 7.5, 6],
    near: true,
    blur: 1.6,
  );

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.decor != decor || old.front != front || old.time != time;
}

// ─── Owly ──────────────────────────────────────────────────────────────────

/// Owly vẽ tay theo mockup (khung 120x130), phụ kiện theo mùa.
///
/// Bản tạm cho nhánh thử nghiệm; bản chính nên thêm phụ kiện vào
/// `assets/rive/owly.riv` (tác giả charmotion, CC BY 4.0).
class _OwlPainter extends CustomPainter {
  _OwlPainter({required this.decor, required this.time, required this.accent})
    : super(repaint: time);

  final SeasonDecor decor;
  final Animation<double> time;
  final Color accent;

  static const _body = Color(0xFF8B6A55);
  static const _wing = Color(0xFF6E5242);
  static const _belly = Color(0xFFF3E3D3);
  static const _bellyLine = Color(0xFFD9C3AE);
  static const _eyeRing = Color(0xFFE2D2C2);
  static const _pupil = Color(0xFF2B2420);
  static const _beak = Color(0xFFF2A23A);

  @override
  void paint(Canvas canvas, Size size) {
    final f = _Frame(size);
    final t = time.value * 60;
    // Khung Owly: right 18, top 102, 112x122 trong mockup 390x256
    final box = Rect.fromLTWH(f.x(260), f.y(102), 112 * f.k, 122 * f.k);
    final s = box.width / 120;
    final bob = -4 * f.k * _wave(t, 3);

    canvas
      ..save()
      ..translate(box.left, box.top + bob)
      ..scale(s);
    Path p(String d) => _svg(d, Offset.new);
    Paint fill(Color c, [double o = 1]) => Paint()
      ..isAntiAlias = true
      ..color = c.withValues(alpha: c.a * o);
    Paint line(Color c, double w, [double o = 1]) => Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..color = c.withValues(alpha: c.a * o);

    canvas.drawPath(
      p('M28 48 L30 22 L46 38 Z M92 48 L90 22 L74 38 Z'),
      fill(_body),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(60, 78), width: 76, height: 88),
      fill(_body),
    );
    canvas.drawPath(
      p('M60 34 C104 40 106 112 60 122 C90 108 92 52 60 34 Z'),
      fill(Colors.black, .14),
    );
    canvas.drawPath(
      p('M38 46 C27 62 25 86 32 104'),
      line(Colors.white, 4, .16),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(60, 94), width: 48, height: 52),
      fill(_belly),
    );
    canvas.drawPath(
      p('M60 68 C78 72 86 96 76 116 C82 96 76 80 60 68 Z'),
      fill(Colors.black, .06),
    );
    canvas.drawPath(
      p('M50 90 Q54 94 58 90 M62 90 Q66 94 70 90 M56 102 Q60 106 64 102'),
      line(_bellyLine, 2),
    );
    canvas.drawPath(
      p('M23 76 C14 94 20 112 36 118 C32 102 30 88 23 76 Z'),
      fill(_wing),
    );

    // Cánh phải vẫy nhẹ mỗi 6s
    final w = _frac(t / 6);
    final wingDeg = w < .7
        ? 0.0
        : w < .8
        ? -18 * (w - .7) / .1
        : w < .9
        ? -18 + 22 * (w - .8) / .1
        : 4 - 4 * (w - .9) / .1;
    canvas
      ..save()
      ..translate(95, 76)
      ..rotate(wingDeg * math.pi / 180)
      ..translate(-95, -76);
    canvas.drawPath(
      p('M97 76 C106 94 100 112 84 118 C88 102 90 88 97 76 Z'),
      fill(_wing),
    );
    canvas.restore();

    for (final x in const [46.0, 74.0]) {
      canvas
        ..drawCircle(Offset(x, 56), 13, fill(Colors.white))
        ..drawCircle(Offset(x, 56), 13, line(_eyeRing, 2));
    }
    // Chớp mắt mỗi 5s
    final b = _frac(t / 5);
    final blink = b < .9
        ? 1.0
        : b < .94
        ? 1 - .9 * (b - .9) / .04
        : .1 + .9 * (b - .94) / .06;
    canvas
      ..save()
      ..translate(60, 57)
      ..scale(1, blink)
      ..translate(-60, -57);
    for (final x in const [47.0, 73.0]) {
      canvas
        ..drawCircle(Offset(x, 57), 6.5, fill(_pupil))
        ..drawCircle(Offset(x + 2, 55), 2, fill(Colors.white));
    }
    canvas
      ..restore()
      ..drawPath(p('M55 66 L65 66 L60 75 Z'), fill(_beak))
      ..drawPath(p('M48 122 H56 M64 122 H72'), line(_beak, 4));

    switch (decor.variant) {
      case AppThemeVariant.winter:
        const red = Color(0xFFC8443C);
        const wool = Color(0xFFF4EDE6);
        canvas.drawPath(p('M30 42 C32 12 88 12 90 42 Z'), fill(red));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(27, 36, 66, 11),
            const Radius.circular(5.5),
          ),
          fill(wool),
        );
        canvas.drawCircle(const Offset(60, 12), 7, fill(wool));
        canvas.drawPath(
          p('M30 74 C45 84 75 84 90 74 L90 84 C75 94 45 94 30 84 Z'),
          fill(red),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(70, 82, 12, 28),
            const Radius.circular(4),
          ),
          fill(red),
        );
        canvas.drawPath(p('M70 96 H82 M70 102 H82'), line(wool, 2));
      case AppThemeVariant.spring:
        canvas
          ..save()
          ..translate(86, 28)
          ..rotate(2 * math.pi / 180 * math.sin(2 * math.pi * t / 4));
        for (final (x, y) in const [
          (0.0, -6.0),
          (6.0, -2.0),
          (4.0, 5.0),
          (-4.0, 5.0),
          (-6.0, -2.0),
        ]) {
          canvas.drawCircle(Offset(x, y), 5, fill(const Color(0xFFEE8AB1)));
        }
        canvas
          ..drawCircle(Offset.zero, 2.5, fill(const Color(0xFFE3AA22)))
          ..restore();
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(66, 92, 22, 28),
            const Radius.circular(3),
          ),
          fill(const Color(0xFFD63B3B)),
        );
        canvas.drawCircle(
          const Offset(77, 104),
          4.5,
          fill(const Color(0xFFE9B53B)),
        );
      case AppThemeVariant.summer:
        const straw = Color(0xFFE9C77B);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(60, 36), width: 92, height: 16),
          fill(straw),
        );
        canvas
          ..drawPath(p('M38 36 C38 14 82 14 82 36 Z'), fill(straw))
          ..drawRect(const Rect.fromLTWH(38, 28, 44, 6), fill(accent));
      case AppThemeVariant.autumn:
        canvas.drawPath(
          p('M30 74 C45 84 75 84 90 74 L90 84 C75 94 45 94 30 84 Z'),
          fill(const Color(0xFFD9772E)),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(40, 98, 40, 22),
            const Radius.circular(3),
          ),
          fill(accent),
        );
        canvas.drawLine(
          const Offset(60, 98),
          const Offset(60, 120),
          line(Colors.white, 2),
        );
        canvas
          ..save()
          ..translate(90, 22)
          ..rotate(30 * math.pi / 180)
          ..drawPath(p(_leaf), fill(const Color(0xFFB8892A)))
          ..restore();
      case AppThemeVariant.classic:
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OwlPainter old) =>
      old.decor != decor || old.accent != accent || old.time != time;
}
