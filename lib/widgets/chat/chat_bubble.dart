import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/app_radius.dart';
import 'package:study/widgets/cached_avatar.dart';
import 'package:study/widgets/chat/chat_attachments.dart';

/// Trạng thái gửi hiển thị dưới bong bóng.
enum ChatBubbleStatus { sent, sending, failed }

/// Reaction đã gộp để hiển thị.
class ChatReactionChip {
  const ChatReactionChip({
    required this.emoji,
    required this.count,
    this.mine = false,
  });

  final String emoji;
  final int count;
  final bool mine;
}

/// Bong bóng tin nhắn dùng chung (tin nhắn 1-1, nhóm, chat live).
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.text,
    required this.isMine,
    this.senderName,
    this.avatarUrl,
    this.showSender = false,
    this.time,
    this.status = ChatBubbleStatus.sent,
    this.edited = false,
    this.pinned = false,
    this.reactions = const [],
    this.quote,
    this.onLongPress,
    this.onRetry,
    this.onReactionTap,
    this.attachments = const [],
    this.onAttachmentTap,
    this.openingAttachmentId,
    this.failedText,
    this.onImageError,
  });

  final String text;
  final bool isMine;
  final String? senderName;
  final String? avatarUrl;

  /// Đầu chuỗi tin của người khác → hiện tên + avatar.
  final bool showSender;
  final DateTime? time;
  final ChatBubbleStatus status;
  final bool edited;
  final bool pinned;
  final List<ChatReactionChip> reactions;

  /// Nội dung tin được trả lời (nếu có).
  final String? quote;
  final VoidCallback? onLongPress;

  /// Chạm tin lỗi để gửi lại.
  final VoidCallback? onRetry;
  final ValueChanged<String>? onReactionTap;

  /// Ảnh/tệp đính kèm; [text] rỗng thì chỉ hiện tệp.
  final List<ChatAttachmentView> attachments;
  final ValueChanged<String>? onAttachmentTap;
  final String? openingAttachmentId;

  /// Thay câu "chạm để gửi lại" khi lỗi không gửi lại được.
  final String? failedText;
  final ValueChanged<String>? onImageError;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final failed = status == ChatBubbleStatus.failed;
    final bg = isMine ? cs.primary : cs.surfaceContainerHighest;
    final fg = isMine ? cs.onPrimary : cs.onSurface;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.75;
    const radius = Radius.circular(AppRadius.lg);
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: failed ? cs.errorContainer : bg,
        borderRadius: BorderRadius.only(
          topLeft: radius,
          topRight: radius,
          bottomLeft: isMine ? radius : const Radius.circular(AppRadius.xs),
          bottomRight: isMine ? const Radius.circular(AppRadius.xs) : radius,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (quote != null)
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.only(left: 8),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: fg.withValues(alpha: 0.5), width: 2),
                ),
              ),
              child: Text(
                quote!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tt.bodySmall?.copyWith(color: fg.withValues(alpha: 0.8)),
              ),
            ),
          if (attachments.isNotEmpty)
            ChatBubbleAttachments(
              attachments: attachments,
              foreground: failed ? cs.onErrorContainer : fg,
              onTap: onAttachmentTap,
              openingId: openingAttachmentId,
              onImageError: onImageError,
            ),
          if (text.isNotEmpty || attachments.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: attachments.isEmpty ? 0 : 4),
              child: Text(
                text,
                style: tt.bodyMedium?.copyWith(
                  color: failed ? cs.onErrorContainer : fg,
                ),
              ),
            ),
        ],
      ),
    );
    final meta = <String>[
      if (time != null) DateFormat.Hm().format(time!.toLocal()),
      if (edited) l10n.studentMsgEdited,
      if (status == ChatBubbleStatus.sending) l10n.studentMsgSending,
    ].join(' · ');
    final column = Column(
      crossAxisAlignment: isMine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showSender && !isMine && (senderName ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 2),
            child: Text(
              senderName!,
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (pinned && isMine) _PinMark(color: cs.primary),
            Flexible(
              child: GestureDetector(
                onLongPress: onLongPress,
                onTap: failed ? onRetry : null,
                child: bubble,
              ),
            ),
            if (pinned && !isMine) _PinMark(color: cs.primary),
          ],
        ),
        if (reactions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final r in reactions)
                  _ReactionPill(reaction: r, onTap: onReactionTap),
              ],
            ),
          ),
        if (failed)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              failedText ?? l10n.studentMsgSendFailed,
              style: tt.labelSmall?.copyWith(color: cs.error),
            ),
          )
        else if (meta.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2, left: 4, right: 4),
            child: Text(
              meta,
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
      ],
    );
    return Padding(
      padding: EdgeInsets.only(top: showSender ? 8 : 2, bottom: 2),
      child: Row(
        mainAxisAlignment: isMine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMine)
            SizedBox(
              width: 36,
              child: showSender
                  ? Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: CachedAvatar(
                        url: avatarUrl,
                        name: senderName,
                        radius: 14,
                      ),
                    )
                  : null,
            ),
          Flexible(child: column),
        ],
      ),
    );
  }
}

class _PinMark extends StatelessWidget {
  const _PinMark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Icon(
      Icons.push_pin,
      size: 14,
      color: color,
      semanticLabel: AppLocalizations.of(context)!.studentMsgPinned,
    ),
  );
}

class _ReactionPill extends StatelessWidget {
  const _ReactionPill({required this.reaction, this.onTap});

  final ChatReactionChip reaction;
  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: reaction.mine ? cs.primaryContainer : cs.surfaceContainerHigh,
      shape: StadiumBorder(
        side: BorderSide(color: reaction.mine ? cs.primary : cs.outlineVariant),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap == null ? null : () => onTap!(reaction.emoji),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32, minWidth: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              '${reaction.emoji} ${reaction.count}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ),
      ),
    );
  }
}
