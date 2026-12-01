import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/l10n/app_localizations.dart';

/// Phần tử list chat sau khi chèn mốc ngày.
sealed class ChatListEntry<T> {
  const ChatListEntry();
}

final class ChatDayEntry<T> extends ChatListEntry<T> {
  const ChatDayEntry(this.day);

  /// Ngày (00:00 local).
  final DateTime day;
}

final class ChatItemEntry<T> extends ChatListEntry<T> {
  const ChatItemEntry(this.item, {required this.firstOfGroup});

  final T item;

  /// Tin đầu của chuỗi liên tiếp cùng người gửi → hiện tên/avatar.
  final bool firstOfGroup;
}

DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

/// Chèn mốc ngày vào list tin (cũ → mới); [timeOf] null → theo ngày trước đó.
List<ChatListEntry<T>> groupChatByDay<T>(
  List<T> items, {
  required DateTime? Function(T) timeOf,
  required String? Function(T) senderOf,
}) {
  final out = <ChatListEntry<T>>[];
  DateTime? currentDay;
  String? lastSender;
  for (final item in items) {
    final at = timeOf(item);
    final day = at == null ? currentDay : _dayOf(at.toLocal());
    var newDay = false;
    if (day != null && day != currentDay) {
      out.add(ChatDayEntry(day));
      currentDay = day;
      newDay = true;
    }
    final sender = senderOf(item);
    out.add(ChatItemEntry(item, firstOfGroup: newDay || sender != lastSender));
    lastSender = sender;
  }
  return out;
}

/// Nhãn ngày: Hôm nay / Hôm qua / dd/MM/yyyy.
String chatDayLabel(AppLocalizations l10n, DateTime day, {DateTime? now}) {
  final today = _dayOf(now ?? DateTime.now());
  final d = _dayOf(day);
  if (d == today) return l10n.studentMsgToday;
  if (d == today.subtract(const Duration(days: 1))) {
    return l10n.studentMsgYesterday;
  }
  return DateFormat('dd/MM/yyyy').format(d);
}

/// Mốc ngày giữa list chat.
class ChatDaySeparator extends StatelessWidget {
  const ChatDaySeparator({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: cs.outlineVariant)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              chatDayLabel(l10n, day),
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          Expanded(child: Divider(color: cs.outlineVariant)),
        ],
      ),
    );
  }
}
