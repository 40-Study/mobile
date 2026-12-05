import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show immutable;

/// Loại phần tử Excalidraw mobile vẽ được; loại khác bị bỏ qua khi parse.
enum WhiteboardElementType {
  freedraw,
  line,
  arrow,
  rectangle,
  ellipse,
  diamond,
  text,
  image,
}

/// Một phần tử Excalidraw đã parse, toạ độ theo scene gốc.
@immutable
class WhiteboardElement {
  const WhiteboardElement({
    required this.id,
    required this.type,
    this.x = 0,
    this.y = 0,
    this.width = 0,
    this.height = 0,
    this.angle = 0,
    this.strokeColor = const Color(0xff1e1e1e),
    this.backgroundColor,
    this.strokeWidth = 2,
    this.opacity = 1,
    this.points = const [],
    this.text = '',
    this.fontSize = 20,
    this.textAlign = TextAlign.left,
    this.startArrowhead = false,
    this.endArrowhead = true,
    this.version = 0,
    this.isDeleted = false,
    this.fileId,
    this.imageScaleX = 1,
    this.imageScaleY = 1,
  });

  final String id;
  final WhiteboardElementType type;
  final double x;
  final double y;
  final double width;
  final double height;

  /// Radian, xoay quanh tâm phần tử (theo Excalidraw)
  final double angle;
  final Color strokeColor;

  /// null = trong suốt
  final Color? backgroundColor;
  final double strokeWidth;

  /// 0..1
  final double opacity;

  /// Toạ độ tương đối so với (x, y) — freedraw/line/arrow
  final List<Offset> points;
  final String text;
  final double fontSize;
  final TextAlign textAlign;
  final bool startArrowhead;
  final bool endArrowhead;
  final int version;
  final bool isDeleted;
  final String? fileId;
  final double imageScaleX;
  final double imageScaleY;

  /// Khung bao theo scene (bỏ qua góc xoay, đủ cho fit màn hình)
  Rect get bounds {
    if (points.isNotEmpty) {
      var minX = points.first.dx, maxX = minX;
      var minY = points.first.dy, maxY = minY;
      for (final p in points) {
        minX = math.min(minX, p.dx);
        maxX = math.max(maxX, p.dx);
        minY = math.min(minY, p.dy);
        maxY = math.max(maxY, p.dy);
      }
      return Rect.fromLTRB(x + minX, y + minY, x + maxX, y + maxY);
    }
    return Rect.fromLTWH(x, y, width, height);
  }
}

/// Parse JSON Excalidraw an toàn: thiếu field dùng mặc định, loại lạ bỏ qua.
abstract final class WhiteboardParser {
  static const _types = {
    'freedraw': WhiteboardElementType.freedraw,
    'line': WhiteboardElementType.line,
    'arrow': WhiteboardElementType.arrow,
    'rectangle': WhiteboardElementType.rectangle,
    'ellipse': WhiteboardElementType.ellipse,
    'diamond': WhiteboardElementType.diamond,
    'text': WhiteboardElementType.text,
    'image': WhiteboardElementType.image,
  };

  /// Chỉ giữ phần tử hợp lệ; [raw] không phải list → rỗng.
  static List<WhiteboardElement> parseElements(Object? raw) {
    if (raw is! List) return const [];
    final out = <WhiteboardElement>[];
    for (final item in raw) {
      final element = parseElement(item);
      if (element != null) out.add(element);
    }
    return out;
  }

  /// null khi không phải map, thiếu id hoặc loại chưa hỗ trợ.
  static WhiteboardElement? parseElement(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final type = _types[raw['type']];
    if (id is! String || id.isEmpty || type == null) return null;
    final fileId = raw['fileId'];
    if (type == WhiteboardElementType.image &&
        (fileId is! String ||
            fileId.isEmpty ||
            (_num(raw['width']) ?? 0) <= 0 ||
            (_num(raw['height']) ?? 0) <= 0)) {
      return null;
    }
    final imageScale = raw['scale'];
    final points = _points(raw['points']);
    // Phần tử dạng nét cần ít nhất 2 điểm mới vẽ được
    final needsPoints =
        type == WhiteboardElementType.freedraw ||
        type == WhiteboardElementType.line ||
        type == WhiteboardElementType.arrow;
    if (needsPoints && points.length < 2) return null;
    final text = raw['text'];
    if (type == WhiteboardElementType.text &&
        (text is! String || text.isEmpty)) {
      return null;
    }
    final opacity = _num(raw['opacity']);
    return WhiteboardElement(
      id: id,
      type: type,
      x: _num(raw['x']) ?? 0,
      y: _num(raw['y']) ?? 0,
      width: _num(raw['width']) ?? 0,
      height: _num(raw['height']) ?? 0,
      angle: _num(raw['angle']) ?? 0,
      strokeColor: parseColor(raw['strokeColor']) ?? const Color(0xff1e1e1e),
      backgroundColor: parseColor(raw['backgroundColor']),
      strokeWidth: (_num(raw['strokeWidth']) ?? 2).clamp(0.5, 40).toDouble(),
      opacity: opacity == null ? 1 : (opacity / 100).clamp(0, 1).toDouble(),
      points: points,
      text: text is String ? text : '',
      fontSize: (_num(raw['fontSize']) ?? 20).clamp(4, 400).toDouble(),
      textAlign: switch (raw['textAlign']) {
        'center' => TextAlign.center,
        'right' => TextAlign.right,
        _ => TextAlign.left,
      },
      // Excalidraw: thiếu key → mặc định; null → không có đầu mũi tên
      startArrowhead: raw['startArrowhead'] is String,
      endArrowhead: raw.containsKey('endArrowhead')
          ? raw['endArrowhead'] is String
          : true,
      version: _num(raw['version'])?.toInt() ?? 0,
      isDeleted: raw['isDeleted'] == true,
      fileId: fileId is String ? fileId : null,
      imageScaleX:
          imageScale is List && imageScale.isNotEmpty && imageScale[0] == -1
          ? -1
          : 1,
      imageScaleY:
          imageScale is List && imageScale.length > 1 && imageScale[1] == -1
          ? -1
          : 1,
    );
  }

  /// `#rgb`, `#rrggbb`, `#rrggbbaa`; `transparent`/sai format → null.
  static Color? parseColor(Object? raw) {
    if (raw is! String) return null;
    var hex = raw.trim();
    if (!hex.startsWith('#')) return null;
    hex = hex.substring(1);
    if (hex.length == 3) {
      hex = hex.split('').map((c) => '$c$c').join();
    }
    if (hex.length == 6) hex = '${hex}ff';
    if (hex.length != 8) return null;
    final value = int.tryParse(hex, radix: 16);
    if (value == null) return null;
    // RRGGBBAA → AARRGGBB
    return Color(((value & 0xff) << 24) | (value >> 8));
  }

  static List<Offset> _points(Object? raw) {
    if (raw is! List) return const [];
    final out = <Offset>[];
    for (final p in raw) {
      if (p is List && p.length >= 2) {
        final dx = _num(p[0]);
        final dy = _num(p[1]);
        if (dx != null && dy != null) out.add(Offset(dx, dy));
      }
    }
    return out;
  }

  static double? _num(Object? value) {
    if (value is! num) return null;
    final d = value.toDouble();
    return d.isFinite ? d : null;
  }
}
