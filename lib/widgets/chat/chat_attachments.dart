import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/app_radius.dart';

/// Tệp đính kèm hiển thị trong bong bóng chat.
class ChatAttachmentView {
  const ChatAttachmentView({
    required this.id,
    required this.name,
    this.sizeBytes,
    this.isImage = false,
    this.imageUrl,
  });

  final String id;
  final String name;
  final int? sizeBytes;
  final bool isImage;

  /// Link ảnh (đã lọc https); null → hiện ô giữ chỗ.
  final Uri? imageUrl;
}

/// Tệp chờ gửi ở ô nhập.
class ChatComposerAttachment {
  const ChatComposerAttachment({
    required this.id,
    required this.name,
    this.sizeBytes,
    this.isImage = false,
    this.uploading = false,
  });

  final String id;
  final String name;
  final int? sizeBytes;
  final bool isImage;
  final bool uploading;
}

/// Dung lượng dạng `512 B`, `1.2 KB`, `3.4 MB`.
String formatChatFileSize(int? bytes) {
  if (bytes == null || bytes < 0) return '';
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(1)} MB';
}

/// Ảnh + tệp trong bong bóng; chạm để xem/mở.
class ChatBubbleAttachments extends StatelessWidget {
  const ChatBubbleAttachments({
    super.key,
    required this.attachments,
    required this.foreground,
    this.onTap,
    this.openingId,
    this.onImageError,
  });

  final List<ChatAttachmentView> attachments;

  /// Màu chữ của bong bóng (tương phản với nền).
  final Color foreground;
  final ValueChanged<String>? onTap;

  /// Tệp đang mở → hiện vòng tải thay icon.
  final String? openingId;

  /// Ảnh tải lỗi (thường do link hết hạn) → nơi dùng lấy link mới.
  final ValueChanged<String>? onImageError;

  @override
  Widget build(BuildContext context) {
    final images = attachments.where((a) => a.isImage).toList();
    final files = attachments.where((a) => !a.isImage).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (images.isNotEmpty)
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final a in images)
                _ImageThumb(
                  attachment: a,
                  single: images.length == 1,
                  onTap: onTap == null ? null : () => onTap!(a.id),
                  onError: onImageError == null
                      ? null
                      : () => onImageError!(a.id),
                ),
            ],
          ),
        for (final a in files)
          _FileTile(
            attachment: a,
            foreground: foreground,
            opening: openingId == a.id,
            onTap: onTap == null ? null : () => onTap!(a.id),
          ),
      ],
    );
  }
}

class _ImageThumb extends StatelessWidget {
  const _ImageThumb({
    required this.attachment,
    required this.single,
    this.onTap,
    this.onError,
  });

  final ChatAttachmentView attachment;
  final bool single;
  final VoidCallback? onTap;
  final VoidCallback? onError;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final side = single ? 200.0 : 96.0;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final url = attachment.imageUrl;
    Widget placeholder(IconData icon) => ColoredBox(
      color: cs.surfaceContainerHigh,
      child: Center(child: Icon(icon, color: cs.onSurfaceVariant)),
    );
    return Semantics(
      button: onTap != null,
      label: attachment.name,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderMd,
        child: ClipRRect(
          borderRadius: AppRadius.borderMd,
          child: SizedBox(
            width: side,
            height: side,
            child: url == null
                ? placeholder(Icons.image_outlined)
                : Image.network(
                    url.toString(),
                    fit: BoxFit.cover,
                    cacheWidth: (side * dpr).round(),
                    excludeFromSemantics: true,
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                        ? child
                        : placeholder(Icons.image_outlined),
                    // Link hết hạn/lỗi mạng → báo lấy link mới (sau frame)
                    errorBuilder: (_, _, _) {
                      final notify = onError;
                      if (notify != null) {
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => notify(),
                        );
                      }
                      return placeholder(Icons.broken_image_outlined);
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({
    required this.attachment,
    required this.foreground,
    required this.opening,
    this.onTap,
  });

  final ChatAttachmentView attachment;
  final Color foreground;
  final bool opening;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final size = formatChatFileSize(attachment.sizeBytes);
    return InkWell(
      onTap: opening ? null : onTap,
      borderRadius: AppRadius.borderMd,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 24,
                child: opening
                    ? Padding(
                        padding: const EdgeInsets.all(3),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: foreground,
                        ),
                      )
                    : Icon(Icons.insert_drive_file_outlined, color: foreground),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      attachment.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodyMedium?.copyWith(
                        color: foreground,
                        decoration: TextDecoration.underline,
                        decorationColor: foreground,
                      ),
                    ),
                    if (size.isNotEmpty)
                      Text(
                        size,
                        style: tt.labelSmall?.copyWith(
                          color: foreground.withValues(alpha: 0.8),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dải tệp chờ gửi phía trên ô nhập (cuộn ngang), có nút bỏ từng tệp.
class ChatPendingAttachments extends StatelessWidget {
  const ChatPendingAttachments({
    super.key,
    required this.attachments,
    this.onRemove,
  });

  final List<ChatComposerAttachment> attachments;
  final ValueChanged<String>? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(bottom: 6),
        itemCount: attachments.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final a = attachments[i];
          final subtitle = a.uploading
              ? l10n.studentMsgAttachUploading
              : formatChatFileSize(a.sizeBytes);
          return Container(
            key: Key('pending-attachment-${a.id}'),
            constraints: const BoxConstraints(maxWidth: 200),
            padding: const EdgeInsets.only(left: 10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: AppRadius.borderMd,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 20,
                  child: a.uploading
                      ? const Padding(
                          padding: EdgeInsets.all(2),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          a.isImage
                              ? Icons.image_outlined
                              : Icons.insert_drive_file_outlined,
                          size: 20,
                          color: cs.onSurfaceVariant,
                        ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.labelMedium,
                      ),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          maxLines: 1,
                          style: tt.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.studentMsgAttachRemove(a.name),
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: onRemove == null ? null : () => onRemove!(a.id),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Xem ảnh toàn màn hình (phóng to được).
class ChatImageViewerPage extends StatelessWidget {
  const ChatImageViewerPage({super.key, required this.url, this.title});

  final Uri url;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: title == null
            ? null
            : Text(title!, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: InteractiveViewer(
        maxScale: 5,
        child: Center(
          child: Image.network(
            url.toString(),
            semanticLabel: title,
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : const CircularProgressIndicator(strokeWidth: 2),
            errorBuilder: (_, _, _) => Icon(
              Icons.broken_image_outlined,
              size: 48,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
