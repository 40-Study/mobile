import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:study/widgets/whiteboard/whiteboard_element.dart';

/// Vẽ phần tử Excalidraw lên canvas: scene → màn hình qua [scale] + [origin].
/// Dùng chung cho học sinh (chỉ xem) và giáo viên (vẽ tự do).
class WhiteboardPainter extends CustomPainter {
  WhiteboardPainter({
    required this.elements,
    this.scale = 1,
    this.images = const {},
    this.origin = Offset.zero,
    this.pendingStroke,
    this.pendingColor = const Color(0xff202124),
    this.pendingWidth = 2,
  }) : _length = elements.length;

  final List<WhiteboardElement> elements;
  final double scale;
  final Map<String, ui.Image> images;

  /// Điểm scene nằm ở góc trên trái canvas
  final Offset origin;

  /// Nét đang vẽ (toạ độ scene), chưa thành phần tử
  final List<Offset>? pendingStroke;
  final Color pendingColor;
  final double pendingWidth;

  // List có thể bị add tại chỗ (teacher) → so length để biết cần vẽ lại
  final int _length;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(scale);
    canvas.translate(-origin.dx, -origin.dy);
    for (final element in elements) {
      if (element.isDeleted) continue;
      _paintElement(canvas, element);
    }
    final stroke = pendingStroke;
    if (stroke != null && stroke.length > 1) {
      canvas.drawPath(_polyline(stroke), _stroke(pendingColor, pendingWidth));
    }
    canvas.restore();
  }

  void _paintElement(Canvas canvas, WhiteboardElement e) {
    // Excalidraw xoay mọi phần tử (cả nét/đường) quanh tâm khung bao
    final center = e.points.isEmpty
        ? Offset(e.x + e.width / 2, e.y + e.height / 2)
        : e.bounds.center;
    final rotated = e.angle != 0;
    if (rotated) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(e.angle);
      canvas.translate(-center.dx, -center.dy);
    }
    final stroke = _stroke(e.strokeColor, e.strokeWidth, opacity: e.opacity);
    final fill = e.backgroundColor == null
        ? null
        : (Paint()
            ..style = PaintingStyle.fill
            ..color = _withOpacity(e.backgroundColor!, e.opacity));
    final rect = Rect.fromLTWH(e.x, e.y, e.width, e.height);
    switch (e.type) {
      case WhiteboardElementType.freedraw:
      case WhiteboardElementType.line:
        final path = _cachedPath(e);
        if (fill != null && e.type == WhiteboardElementType.line) {
          canvas.drawPath(path, fill);
        }
        canvas.drawPath(path, stroke);
      case WhiteboardElementType.arrow:
        final points = _absolute(e);
        canvas.drawPath(_cachedPath(e), stroke);
        if (e.endArrowhead) {
          _arrowhead(canvas, points[points.length - 2], points.last, e, stroke);
        }
        if (e.startArrowhead) {
          _arrowhead(canvas, points[1], points.first, e, stroke);
        }
      case WhiteboardElementType.rectangle:
        if (fill != null) canvas.drawRect(rect, fill);
        canvas.drawRect(rect, stroke);
      case WhiteboardElementType.ellipse:
        if (fill != null) canvas.drawOval(rect, fill);
        canvas.drawOval(rect, stroke);
      case WhiteboardElementType.diamond:
        final path = Path()
          ..moveTo(rect.center.dx, rect.top)
          ..lineTo(rect.right, rect.center.dy)
          ..lineTo(rect.center.dx, rect.bottom)
          ..lineTo(rect.left, rect.center.dy)
          ..close();
        if (fill != null) canvas.drawPath(path, fill);
        canvas.drawPath(path, stroke);
      case WhiteboardElementType.image:
        final image = images[e.fileId];
        if (image != null && e.width > 0 && e.height > 0) {
          canvas.save();
          canvas.translate(rect.center.dx, rect.center.dy);
          canvas.scale(e.imageScaleX, e.imageScaleY);
          canvas.drawImageRect(
            image,
            Rect.fromLTWH(
              0,
              0,
              image.width.toDouble(),
              image.height.toDouble(),
            ),
            Rect.fromCenter(
              center: Offset.zero,
              width: e.width,
              height: e.height,
            ),
            Paint()..color = Colors.white.withValues(alpha: e.opacity),
          );
          canvas.restore();
        }
      case WhiteboardElementType.text:
        final painter = TextPainter(
          text: TextSpan(
            text: e.text,
            style: TextStyle(
              color: _withOpacity(e.strokeColor, e.opacity),
              fontSize: e.fontSize,
              height: 1.25,
            ),
          ),
          textAlign: e.textAlign,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: _textWidth(e));
        painter.paint(canvas, Offset(e.x, e.y));
        painter.dispose();
    }
    if (rotated) canvas.restore();
  }

  static double _textWidth(WhiteboardElement e) =>
      e.width > 0 ? e.width + 1 : double.infinity;

  void _arrowhead(
    Canvas canvas,
    Offset from,
    Offset tip,
    WhiteboardElement e,
    Paint paint,
  ) {
    final direction = tip - from;
    if (direction.distance == 0) return;
    final angle = math.atan2(direction.dy, direction.dx);
    final length = math.max(10, e.strokeWidth * 5).toDouble();
    const spread = math.pi / 7;
    final path = Path()
      ..moveTo(
        tip.dx - length * math.cos(angle - spread),
        tip.dy - length * math.sin(angle - spread),
      )
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(
        tip.dx - length * math.cos(angle + spread),
        tip.dy - length * math.sin(angle + spread),
      );
    canvas.drawPath(path, paint);
  }

  // Cache Path theo id+version: phần tử không đổi thì không dựng lại mỗi frame
  static final _pathCache = <String, Path>{};
  static const _maxCachedPaths = 4000;

  static Path _cachedPath(WhiteboardElement e) {
    final key =
        '${e.id}#${e.version}#${e.x},${e.y}#${e.points.length}#${e.points.last}';
    final hit = _pathCache[key];
    if (hit != null) return hit;
    if (_pathCache.length >= _maxCachedPaths) _pathCache.clear();
    return _pathCache[key] = _polyline(_absolute(e));
  }

  static List<Offset> _absolute(WhiteboardElement e) =>
      e.points.map((p) => Offset(p.dx + e.x, p.dy + e.y)).toList();

  static Path _polyline(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    return path;
  }

  static Paint _stroke(Color color, double width, {double opacity = 1}) =>
      Paint()
        ..color = _withOpacity(color, opacity)
        ..strokeWidth = width
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;

  static Color _withOpacity(Color color, double opacity) =>
      opacity >= 1 ? color : color.withValues(alpha: color.a * opacity);

  @override
  bool shouldRepaint(covariant WhiteboardPainter old) =>
      !identical(old.elements, elements) ||
      !identical(old.images, images) ||
      old._length != elements.length ||
      old.scale != scale ||
      old.origin != origin ||
      pendingStroke != null ||
      old.pendingStroke != null;
}
