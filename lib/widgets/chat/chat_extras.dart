import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';

/// Emoji nhanh cho reaction (backend nhận chuỗi tối đa 20 ký tự).
const chatQuickReactions = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

/// Dòng "X đang nhập…"; rỗng → không chiếm chỗ.
class ChatTypingIndicator extends StatelessWidget {
  const ChatTypingIndicator({super.key, required this.names});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    if (names.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final named = names.where((n) => n.trim().isNotEmpty).toList();
    final text = names.length > 1
        ? l10n.studentMsgTypingMany
        : named.isEmpty
        ? l10n.studentMsgTypingSomeone
        : l10n.studentMsgTypingOne(named.first);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ),
    );
  }
}

/// Thanh tin ghim trên đầu khung chat.
class ChatPinnedBanner extends StatelessWidget {
  const ChatPinnedBanner({super.key, required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Material(
      color: cs.secondaryContainer,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.push_pin, size: 16, color: cs.onSecondaryContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.studentMsgPinned,
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodySmall?.copyWith(
                        color: cs.onSecondaryContainer,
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

/// Hàng emoji nhanh trong bottom sheet hành động tin nhắn.
class ChatReactionPickerRow extends StatelessWidget {
  const ChatReactionPickerRow({
    super.key,
    required this.onPicked,
    this.selected = const {},
  });

  final ValueChanged<String> onPicked;
  final Set<String> selected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      children: [
        for (final e in chatQuickReactions)
          InkResponse(
            key: Key('chat-reaction-$e'),
            onTap: () => onPicked(e),
            radius: 24,
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected.contains(e) ? cs.primaryContainer : null,
              ),
              child: Text(e, style: const TextStyle(fontSize: 24)),
            ),
          ),
      ],
    );
  }
}
