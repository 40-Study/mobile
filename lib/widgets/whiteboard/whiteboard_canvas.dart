import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:study/core/utils/server_file_url.dart';
import 'package:study/widgets/whiteboard/whiteboard_element.dart';
import 'package:study/widgets/whiteboard/whiteboard_painter.dart';

/// Canvas dùng chung; ảnh giữ đúng thứ tự, góc xoay và opacity của scene.
class WhiteboardCanvas extends StatefulWidget {
  const WhiteboardCanvas({
    super.key,
    required this.elements,
    this.files = const {},
    this.scale = 1,
    this.origin = Offset.zero,
    this.pendingStroke,
  });

  final List<WhiteboardElement> elements;
  final Map<String, Object?> files;
  final double scale;
  final Offset origin;
  final List<Offset>? pendingStroke;

  /// File từ snapshot/event là input ngoài: chỉ nhận URL server an toàn.
  static Uri? fileUri(Object? file) => file is Map && file['dataURL'] is String
      ? safeServerFileUri(file['dataURL'] as String)
      : null;

  @override
  State<WhiteboardCanvas> createState() => _WhiteboardCanvasState();
}

class _WhiteboardCanvasState extends State<WhiteboardCanvas> {
  final _loads = <String, _ImageLoad>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncImages();
  }

  @override
  void didUpdateWidget(covariant WhiteboardCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncImages();
  }

  void _syncImages() {
    final wanted = <String, String>{};
    for (final element in widget.elements) {
      final id = element.fileId;
      if (element.isDeleted || id == null) continue;
      final uri = WhiteboardCanvas.fileUri(widget.files[id]);
      if (uri != null && wanted.length < 200) wanted[id] = uri.toString();
    }
    // Tối đa khoảng 64 MiB pixel cho scene nhiều ảnh, ngoài cache của Flutter.
    final maxDimension = math.min(
      2048,
      math.sqrt(16 * 1024 * 1024 / math.max(1, wanted.length)).floor(),
    );
    for (final id in _loads.keys.toList()) {
      if (wanted[id] != _loads[id]!.url ||
          _loads[id]!.maxDimension != maxDimension) {
        _loads.remove(id)!.dispose();
      }
    }
    for (final entry in wanted.entries) {
      if (_loads.containsKey(entry.key)) continue;
      // Không gửi token/headers; giới hạn decode để ảnh lớn không tràn RAM.
      final stream = ResizeImage(
        NetworkImage(entry.value),
        width: maxDimension,
        height: maxDimension,
        policy: ResizeImagePolicy.fit,
      ).resolve(createLocalImageConfiguration(context));
      final load = _ImageLoad(entry.value, stream, maxDimension);
      _loads[entry.key] = load;
      load.listener = ImageStreamListener(
        (info, synchronousCall) {
          if (!mounted || _loads[entry.key] != load) {
            info.dispose();
            return;
          }
          load.info?.dispose();
          load.info = info;
          if (!synchronousCall) setState(() {});
        },
        onError: (Object error, StackTrace? stackTrace) {
          // URL hết hạn/ảnh lỗi không được làm hỏng các nét còn lại.
        },
      );
      stream.addListener(load.listener);
    }
  }

  @override
  void dispose() {
    for (final load in _loads.values) {
      load.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: WhiteboardPainter(
      elements: widget.elements,
      images: <String, ui.Image>{
        for (final entry in _loads.entries)
          if (entry.value.info != null) entry.key: entry.value.info!.image,
      },
      scale: widget.scale,
      origin: widget.origin,
      pendingStroke: widget.pendingStroke,
    ),
    size: Size.infinite,
  );
}

class _ImageLoad {
  _ImageLoad(this.url, this.stream, this.maxDimension);
  final String url;
  final ImageStream stream;
  final int maxDimension;
  late final ImageStreamListener listener;
  ImageInfo? info;

  void dispose() {
    stream.removeListener(listener);
    info?.dispose();
  }
}
