import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:study/widgets/whiteboard/whiteboard_canvas.dart';
import 'package:study/widgets/whiteboard/whiteboard_element.dart';

/// Bảng trắng chỉ xem: fit nội dung vào khung lần đầu (hoặc khi bấm nút fit),
/// phóng to/kéo bằng [InteractiveViewer]. Nền trắng vì màu Excalidraw lưu
/// theo theme sáng.
class WhiteboardView extends StatefulWidget {
  const WhiteboardView({
    super.key,
    required this.elements,
    this.files = const {},
    this.padding = 24,
    this.background = Colors.white,
    this.fitTooltip,
  });

  final List<WhiteboardElement> elements;
  final Map<String, Object?> files;
  final double padding;
  final Color background;

  /// Có giá trị → hiện nút "vừa khung"
  final String? fitTooltip;

  /// Khung bao các phần tử còn hiển thị; rỗng → null.
  static Rect? sceneBounds(List<WhiteboardElement> elements) {
    Rect? bounds;
    for (final e in elements) {
      if (e.isDeleted) continue;
      final b = e.bounds;
      bounds = bounds == null ? b : bounds.expandToInclude(b);
    }
    return bounds;
  }

  @override
  State<WhiteboardView> createState() => _WhiteboardViewState();
}

class _WhiteboardViewState extends State<WhiteboardView> {
  final _transform = TransformationController();

  // Khung fit cố định tới khi người dùng bấm fit → nét mới không làm nhảy view
  Rect? _fit;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _refit() {
    setState(() => _fit = WhiteboardView.sceneBounds(widget.elements));
    _transform.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    _fit ??= WhiteboardView.sceneBounds(widget.elements);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final bounds = (_fit ?? const Rect.fromLTWH(0, 0, 1, 1)).inflate(
          widget.padding,
        );
        // Fit nội dung, không phóng quá 2 lần cho bảng ít nét
        final scale = math.min(
          2.0,
          math.min(
            width / math.max(1, bounds.width),
            height / math.max(1, bounds.height),
          ),
        );
        // Căn giữa khung fit
        final origin =
            bounds.topLeft -
            Offset(
              (width / scale - bounds.width) / 2,
              (height / scale - bounds.height) / 2,
            );
        return Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: widget.background,
                child: InteractiveViewer(
                  transformationController: _transform,
                  minScale: 0.5,
                  maxScale: 8,
                  boundaryMargin: const EdgeInsets.all(double.infinity),
                  child: SizedBox(
                    width: width,
                    height: height,
                    // Tách layer: kéo/phóng không vẽ lại cả cây
                    child: RepaintBoundary(
                      child: WhiteboardCanvas(
                        elements: widget.elements,
                        files: widget.files,
                        scale: scale,
                        origin: origin,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.fitTooltip != null)
              Positioned(
                right: 8,
                bottom: 8,
                child: IconButton.filledTonal(
                  tooltip: widget.fitTooltip,
                  onPressed: _refit,
                  icon: const Icon(Icons.fit_screen),
                ),
              ),
          ],
        );
      },
    );
  }
}
