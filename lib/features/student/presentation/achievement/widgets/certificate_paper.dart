import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Giấy chứng nhận khổ A4 ngang (1.414), luôn sáng ở cả 2 theme.
/// Mọi kích thước tính theo % bề rộng nên dùng được cả bản thu nhỏ lẫn
/// toàn màn; chữ không theo TextScaler vì là "ảnh" giấy (có Semantics riêng).
class CertificatePaper extends StatelessWidget {
  const CertificatePaper({
    super.key,
    required this.brand,
    required this.subtitle,
    required this.preamble,
    required this.recipient,
    required this.statement,
    required this.title,
    this.ribbon,
    this.leftValue,
    this.leftLabel,
    this.rightValue,
    this.rightLabel,
    this.serial,
  });

  /// Tên app trên đầu giấy.
  final String brand;

  /// Dòng vàng dưới "CERTIFICATE" (OF COMPLETION / OF ACHIEVEMENT).
  final String subtitle;
  final String preamble;
  final String recipient;
  final String statement;

  /// Khoá học / cuộc thi.
  final String title;

  /// Dải hạng (chứng nhận cuộc thi).
  final String? ribbon;
  final String? leftValue;
  final String? leftLabel;
  final String? rightValue;
  final String? rightLabel;

  /// Số chứng chỉ ở đáy giấy.
  final String? serial;

  static const ratio = 1.414;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final display = tt.titleLarge?.fontFamily ?? AppFonts.display;
    final body = tt.bodyMedium?.fontFamily ?? AppFonts.body;

    return Semantics(
      container: true,
      label: [
        'CERTIFICATE $subtitle',
        preamble,
        recipient,
        statement,
        title,
        ?ribbon,
        if (leftValue != null) '${leftLabel ?? ''} $leftValue',
        if (rightValue != null) '${rightLabel ?? ''} $rightValue',
        ?serial,
      ].join(', '),
      excludeSemantics: true,
      child: MediaQuery.withNoTextScaling(
        child: AspectRatio(
          aspectRatio: ratio,
          child: LayoutBuilder(
            builder: (context, c) {
              final u = c.maxWidth / 100;
              TextStyle serif({
                required double size,
                FontWeight weight = FontWeight.w700,
                bool italic = false,
                Color? color,
                double spacing = 0,
              }) =>
                  AppFonts.serifStyle(weight: weight, italic: italic).copyWith(
                    fontSize: size * u,
                    color: color ?? t.certInk,
                    letterSpacing: spacing * size * u,
                    height: 1.1,
                  );
              TextStyle sans(
                String family,
                double size, {
                FontWeight weight = FontWeight.w600,
                Color? color,
                double spacing = 0,
                FontStyle? style,
              }) => TextStyle(
                fontFamily: family,
                fontSize: size * u,
                fontWeight: weight,
                fontStyle: style,
                color: color ?? t.certInk,
                letterSpacing: spacing * size * u,
                height: 1.2,
              );

              Widget signature(
                String? value,
                String? label, {
                bool date = false,
              }) {
                if (value == null && label == null) return const SizedBox();
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      value ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: date
                          ? sans(body, 2.6, weight: FontWeight.w700)
                          : serif(size: 3, italic: true),
                    ),
                    SizedBox(height: 0.6 * u),
                    Container(height: 0.2 * u, color: t.certInk),
                    SizedBox(height: 0.8 * u),
                    Text(
                      label ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: sans(body, 1.9, color: t.certMuted),
                    ),
                  ],
                );
              }

              final goldRule = Container(
                width: 8 * u,
                height: 0.25 * u,
                color: t.certGold,
              );

              return DecoratedBox(
                decoration: BoxDecoration(
                  color: t.certPaper,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  boxShadow: AppShadows.md,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _PaperPainter(
                            ink: t.certInk,
                            gold: t.certGold,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 9 * u,
                        right: 9 * u,
                        top: 7 * u,
                        bottom: 6 * u,
                        child: Column(
                          children: [
                            // Phần trên co lại nếu chữ dài, không tràn khung
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.topCenter,
                                child: SizedBox(
                                  width: 82 * u,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 4.4 * u,
                                            height: 4.4 * u,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: t.certInk,
                                              borderRadius:
                                                  BorderRadius.circular(u),
                                            ),
                                            child: Text(
                                              brand.isEmpty
                                                  ? ''
                                                  : brand.characters.first
                                                        .toUpperCase(),
                                              style: sans(
                                                display,
                                                2.8,
                                                weight: FontWeight.w900,
                                                color: t.certPaper,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 1.4 * u),
                                          Text(
                                            brand.toUpperCase(),
                                            style: sans(
                                              display,
                                              2.6,
                                              weight: FontWeight.w900,
                                              spacing: 0.32,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 2.6 * u),
                                      Text(
                                        'CERTIFICATE',
                                        maxLines: 1,
                                        style: serif(size: 7.4, spacing: 0.16),
                                      ),
                                      SizedBox(height: 1.4 * u),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          goldRule,
                                          SizedBox(width: 2 * u),
                                          Text(
                                            subtitle,
                                            style: sans(
                                              body,
                                              2.1,
                                              weight: FontWeight.w700,
                                              color: t.certGold,
                                              spacing: 0.42,
                                            ),
                                          ),
                                          SizedBox(width: 1.2 * u),
                                          goldRule,
                                        ],
                                      ),
                                      SizedBox(height: 3.4 * u),
                                      Text(
                                        preamble,
                                        style: serif(
                                          size: 2.5,
                                          weight: FontWeight.w400,
                                          italic: true,
                                          color: t.certMuted,
                                        ),
                                      ),
                                      SizedBox(height: u),
                                      ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minWidth: 47 * u,
                                        ),
                                        child: Container(
                                          padding: EdgeInsets.fromLTRB(
                                            4 * u,
                                            0,
                                            4 * u,
                                            0.8 * u,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border(
                                              bottom: BorderSide(
                                                color: t.certGoldLight,
                                                width: 0.25 * u,
                                              ),
                                            ),
                                          ),
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              recipient,
                                              maxLines: 1,
                                              textAlign: TextAlign.center,
                                              style: serif(
                                                size: 7.6,
                                                italic: true,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 1.8 * u),
                                      Text(
                                        statement,
                                        textAlign: TextAlign.center,
                                        style: sans(
                                          body,
                                          2.3,
                                          color: t.certMuted,
                                        ),
                                      ),
                                      SizedBox(height: 0.6 * u),
                                      Text(
                                        title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: sans(
                                          display,
                                          3.6,
                                          weight: FontWeight.w800,
                                        ),
                                      ),
                                      if (ribbon != null) ...[
                                        SizedBox(height: 1.2 * u),
                                        ClipPath(
                                          clipper: _RibbonClipper(),
                                          child: Container(
                                            color: t.certInk,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 3 * u,
                                              vertical: 0.8 * u,
                                            ),
                                            child: Text(
                                              ribbon!,
                                              style: sans(
                                                display,
                                                2.3,
                                                weight: FontWeight.w800,
                                                color: t.certPaper,
                                                spacing: 0.12,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: u),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: signature(
                                    leftValue,
                                    leftLabel,
                                    date: true,
                                  ),
                                ),
                                SizedBox(width: 3 * u),
                                SizedBox.square(
                                  dimension: 13 * u,
                                  child: CustomPaint(
                                    painter: _SealPainter(
                                      gold: t.certGold,
                                      paper: t.certPaper,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 3 * u),
                                Expanded(
                                  child: signature(rightValue, rightLabel),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (serial != null)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 3.4 * u,
                          child: Text(
                            'No. $serial',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 1.6 * u,
                              color: t.certMuted,
                              letterSpacing: 0.08 * 1.6 * u,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Hoa văn mờ + khung đôi + 4 góc trang trí.
class _PaperPainter extends CustomPainter {
  _PaperPainter({required this.ink, required this.gold});

  final Color ink;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 100;
    // Vân tròn đồng tâm mờ dần ra ngoài (guilloche)
    final center = Offset(size.width / 2, size.height * 0.46);
    final maxR = size.width * 0.42;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.4, 0.12 * u);
    for (var r = 1.2 * u; r < maxR; r += 1.25 * u) {
      final fade = 1 - (r / maxR);
      ring.color = gold.withValues(alpha: 0.16 * fade * fade);
      canvas.drawCircle(center, r, ring);
    }

    final outer = Rect.fromLTWH(
      2.6 * u,
      2.6 * u,
      size.width - 5.2 * u,
      size.height - 5.2 * u,
    );
    canvas
      ..drawRect(
        outer,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5 * u
          ..color = ink,
      )
      ..drawRect(
        outer.deflate(1.15 * u),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.25 * u
          ..color = gold,
      );

    // Góc chữ L vàng
    final corner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7 * u
      ..strokeCap = StrokeCap.square
      ..color = gold;
    final inset = 4.6 * u + 0.35 * u;
    final len = 6 * u;
    for (final (x, y, dx, dy) in [
      (inset, inset, 1.0, 1.0),
      (size.width - inset, inset, -1.0, 1.0),
      (inset, size.height - inset, 1.0, -1.0),
      (size.width - inset, size.height - inset, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(x + dx * len, y)
          ..lineTo(x, y)
          ..lineTo(x, y + dy * len),
        corner,
      );
    }
  }

  @override
  bool shouldRepaint(_PaperPainter old) => old.ink != ink || old.gold != gold;
}

/// Con dấu vàng răng cưa 24 cánh + ngôi sao.
class _SealPainter extends CustomPainter {
  _SealPainter({required this.gold, required this.paper});

  final Color gold;
  final Color paper;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final c = Offset(size.width / 2, size.height / 2);
    final teeth = Path();
    for (var k = 0; k < 48; k++) {
      final a = k * math.pi / 24;
      final r = (k.isOdd ? 44 : 49) * s;
      final p = Offset(c.dx + r * math.sin(a), c.dy - r * math.cos(a));
      k == 0 ? teeth.moveTo(p.dx, p.dy) : teeth.lineTo(p.dx, p.dy);
    }
    teeth.close();
    canvas
      ..drawPath(teeth, Paint()..color = gold)
      ..drawCircle(
        c,
        38 * s,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6 * s
          ..color = paper,
      )
      ..drawCircle(c, 33 * s, Paint()..color = paper.withValues(alpha: 0.16));

    final star = Path();
    for (var k = 0; k < 10; k++) {
      final a = k * math.pi / 5;
      final r = (k.isEven ? 20 : 8.6) * s;
      final p = Offset(c.dx + r * math.sin(a), c.dy - r * math.cos(a) + s);
      k == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(star..close(), Paint()..color = paper);
  }

  @override
  bool shouldRepaint(_SealPainter old) =>
      old.gold != gold || old.paper != paper;
}

/// Dải băng hai đầu khía chữ V.
class _RibbonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final notch = size.width * 0.04;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - notch, size.height / 2)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(notch, size.height / 2)
      ..close();
  }

  @override
  bool shouldReclip(_RibbonClipper oldClipper) => false;
}
