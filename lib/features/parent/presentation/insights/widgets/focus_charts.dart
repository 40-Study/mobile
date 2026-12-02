import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Màu series theo theme: một series/biểu đồ nên không cần legend.
Color studyMinutesColor(ColorScheme cs) => cs.primary;

Color focusScoreColor(ColorScheme cs) => cs.tertiary;

/// Cột phút học theo mốc; chạm cột để xem giá trị.
class StudyMinutesBarChart extends StatefulWidget {
  const StudyMinutesBarChart({
    super.key,
    required this.values,
    required this.labels,
  });

  final List<int> values;
  final List<String> labels;

  @override
  State<StudyMinutesBarChart> createState() => _StudyMinutesBarChartState();
}

class _StudyMinutesBarChartState extends State<StudyMinutesBarChart> {
  int? _selected;

  @override
  void didUpdateWidget(covariant StudyMinutesBarChart old) {
    super.didUpdateWidget(old);
    if (old.values.length != widget.values.length) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final maxRaw = widget.values.fold<int>(0, math.max);
    final painter = _BarPainter(
      values: widget.values,
      labels: widget.labels,
      maxValue: _niceMax(maxRaw.toDouble()),
      selected: _selected,
      style: _ChartStyle.of(context, studyMinutesColor(cs)),
    );
    return _ChartFrame(
      painter: painter,
      onSelect: (i) => setState(() => _selected = i),
    );
  }
}

/// Đường điểm tập trung 0–100; mốc null để trống (không nối qua).
class FocusScoreLineChart extends StatefulWidget {
  const FocusScoreLineChart({
    super.key,
    required this.values,
    required this.labels,
  });

  final List<double?> values;
  final List<String> labels;

  @override
  State<FocusScoreLineChart> createState() => _FocusScoreLineChartState();
}

class _FocusScoreLineChartState extends State<FocusScoreLineChart> {
  int? _selected;

  @override
  void didUpdateWidget(covariant FocusScoreLineChart old) {
    super.didUpdateWidget(old);
    if (old.values.length != widget.values.length) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final painter = _LinePainter(
      values: widget.values,
      labels: widget.labels,
      selected: _selected,
      style: _ChartStyle.of(context, focusScoreColor(cs)),
    );
    return _ChartFrame(
      painter: painter,
      onSelect: (i) => setState(() => _selected = i),
    );
  }
}

/// Làm tròn trục lên mốc đẹp (10, 20, 50, 100…).
double _niceMax(double v) {
  if (v <= 10) return 10;
  final mag = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
  for (final m in const [1.0, 2.0, 2.5, 5.0, 10.0]) {
    if (v <= m * mag) return m * mag;
  }
  return 10 * mag;
}

String _fmtNum(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

class _ChartStyle {
  const _ChartStyle({
    required this.series,
    required this.grid,
    required this.axisText,
    required this.valueText,
    required this.surface,
    required this.textScaler,
  });

  factory _ChartStyle.of(BuildContext context, Color series) {
    final cs = Theme.of(context).colorScheme;
    return _ChartStyle(
      series: series,
      grid: cs.slate200,
      axisText: TextStyle(
        color: cs.slate500,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
      valueText: TextStyle(
        color: cs.slate900,
        fontSize: 12,
        fontWeight: FontWeight.w800,
      ),
      surface: cs.surfaceContainerLowest,
      textScaler: MediaQuery.textScalerOf(context),
    );
  }

  final Color series;
  final Color grid;
  final TextStyle axisText;
  final TextStyle valueText;
  final Color surface;
  final TextScaler textScaler;

  TextPainter text(String s, TextStyle style) => TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  )..layout();

  @override
  bool operator ==(Object other) =>
      other is _ChartStyle &&
      other.series == series &&
      other.grid == grid &&
      other.axisText == axisText &&
      other.valueText == valueText &&
      other.surface == surface &&
      other.textScaler == textScaler;

  @override
  int get hashCode =>
      Object.hash(series, grid, axisText, valueText, surface, textScaler);
}

/// Khung chung: chiều cao theo text scale + tap chọn mốc.
class _ChartFrame extends StatelessWidget {
  const _ChartFrame({required this.painter, required this.onSelect});

  final _BaseChartPainter painter;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, c) {
        final size = Size(c.maxWidth, 140 + 36 * scale);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => onSelect(painter.hitIndex(d.localPosition, size)),
          child: CustomPaint(size: size, painter: painter),
        );
      },
    );
  }
}

abstract class _BaseChartPainter extends CustomPainter {
  _BaseChartPainter({
    required this.labels,
    required this.style,
    required this.selected,
    required this.maxValue,
  });

  final List<String> labels;
  final _ChartStyle style;
  final int? selected;
  final double maxValue;

  int get count => labels.length;

  // Layout text 1 lần/painter, dùng lại cho paint + hitIndex
  late final List<TextPainter> _xLabels = [
    for (final l in labels) style.text(l, style.axisText),
  ];
  late final List<TextPainter> _yTicks = [
    for (final f in const [0.0, 0.5, 1.0])
      style.text(_fmtNum(maxValue * f), style.axisText),
  ];
  late final double _valueHeight = style.text('0', style.valueText).height;
  late final double _xLabelHeight = style.text('00/00', style.axisText).height;

  /// Vùng vẽ data sau khi trừ trục trái, nhãn giá trị trên, nhãn X dưới.
  Rect plotRect(Size size) => Rect.fromLTRB(
    _yTicks.last.width + 8,
    _valueHeight + 6,
    size.width - 4,
    size.height - _xLabelHeight - 8,
  );

  double slotCenter(Rect plot, int i) =>
      plot.left + plot.width / count * (i + 0.5);

  double yFor(Rect plot, double v) =>
      plot.bottom - (v / maxValue).clamp(0.0, 1.0) * plot.height;

  int? hitIndex(Offset p, Size size) {
    if (count == 0) return null;
    final plot = plotRect(size);
    if (p.dx < plot.left) return null;
    return ((p.dx - plot.left) / (plot.width / count)).floor().clamp(
      0,
      count - 1,
    );
  }

  /// Lưới ngang mờ + nhãn trục Y (0, giữa, max) + nhãn X (bỏ bớt khi chật).
  void paintAxes(Canvas canvas, Size size, Rect plot) {
    final gridPaint = Paint()
      ..color = style.grid
      ..strokeWidth = 1;
    for (var t = 0; t < 3; t++) {
      final y = yFor(plot, maxValue * t / 2);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      final tp = _yTicks[t];
      tp.paint(canvas, Offset(plot.left - tp.width - 6, y - tp.height / 2));
    }
    if (count == 0) return;
    final slot = plot.width / count;
    final widest = _xLabels.map((tp) => tp.width).fold<double>(0, math.max);
    final step = math.max(1, (widest / (slot - 4)).ceil());
    final lastStepped = (count - 1) ~/ step * step;
    for (var i = 0; i < count; i++) {
      // Hiện mốc theo step; thêm mốc cuối nếu không đè nhãn trước
      final isLast = i == count - 1 && i - lastStepped >= step;
      if (i % step != 0 && !isLast) continue;
      final tp = _xLabels[i];
      final x = (slotCenter(plot, i) - tp.width / 2).clamp(
        0.0,
        size.width - tp.width,
      );
      tp.paint(canvas, Offset(x, plot.bottom + 6));
    }
  }

  void paintValueLabel(Canvas canvas, Size size, Offset anchor, String text) {
    final tp = style.text(text, style.valueText);
    final x = (anchor.dx - tp.width / 2).clamp(0.0, size.width - tp.width);
    final y = math.max(0.0, anchor.dy - tp.height - 4);
    tp.paint(canvas, Offset(x, y));
  }
}

class _BarPainter extends _BaseChartPainter {
  _BarPainter({
    required this.values,
    required super.labels,
    required super.maxValue,
    required super.selected,
    required super.style,
  });

  final List<int> values;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = plotRect(size);
    paintAxes(canvas, size, plot);
    if (count == 0) return;
    final slot = plot.width / count;
    final barW = math.min(28.0, math.max(2.0, slot - 8));
    final active = selected ?? _maxIndex();
    for (var i = 0; i < count; i++) {
      final v = values[i];
      if (v <= 0) continue;
      final cx = slotCenter(plot, i);
      final top = math.min(yFor(plot, v.toDouble()), plot.bottom - 2);
      final rect = Rect.fromLTRB(
        cx - barW / 2,
        top,
        cx + barW / 2,
        plot.bottom,
      );
      final isDim = selected != null && selected != i;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        Paint()
          ..color = isDim ? style.series.withValues(alpha: 0.45) : style.series,
      );
    }
    if (active != null && values[active] > 0) {
      paintValueLabel(
        canvas,
        size,
        Offset(slotCenter(plot, active), yFor(plot, values[active].toDouble())),
        '${values[active]}',
      );
    }
  }

  int? _maxIndex() {
    var best = -1;
    for (var i = 0; i < values.length; i++) {
      if (values[i] > 0 && (best < 0 || values[i] > values[best])) best = i;
    }
    return best < 0 ? null : best;
  }

  @override
  bool shouldRepaint(covariant _BarPainter old) =>
      !listEquals(old.values, values) ||
      !listEquals(old.labels, labels) ||
      old.selected != selected ||
      old.maxValue != maxValue ||
      old.style != style;
}

class _LinePainter extends _BaseChartPainter {
  _LinePainter({
    required this.values,
    required super.labels,
    required super.selected,
    required super.style,
  }) : super(maxValue: 100);

  final List<double?> values;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = plotRect(size);
    paintAxes(canvas, size, plot);
    if (count == 0) return;
    final pts = <int, Offset>{
      for (var i = 0; i < count; i++)
        if (values[i] != null)
          i: Offset(slotCenter(plot, i), yFor(plot, values[i]!)),
    };
    final line = Paint()
      ..color = style.series
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Chỉ nối 2 mốc liền nhau đều có điểm
    for (var i = 0; i < count - 1; i++) {
      final a = pts[i], b = pts[i + 1];
      if (a != null && b != null) canvas.drawLine(a, b, line);
    }
    final ring = Paint()..color = style.surface;
    final dot = Paint()..color = style.series;
    pts.forEach((i, p) {
      final r = selected == i ? 6.0 : 4.0;
      canvas
        ..drawCircle(p, r + 2, ring)
        ..drawCircle(p, r, dot);
    });
    final active = selected != null && pts.containsKey(selected)
        ? selected
        : (pts.isEmpty ? null : pts.keys.last);
    if (active != null) {
      paintValueLabel(
        canvas,
        size,
        pts[active]!.translate(0, -6),
        _fmtNum(values[active]!),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) =>
      !listEquals(old.values, values) ||
      !listEquals(old.labels, labels) ||
      old.selected != selected ||
      old.style != style;
}
