import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/l10n/app_localizations.dart';

/// Khối "Buổi tiếp theo" (khối nổi thứ 2 đã chốt): nền primaryContainer.
/// Hôm nay hết buổi → buổi kế tiếp (thứ + ngày).
class HomeNextSession extends StatelessWidget {
  const HomeNextSession({
    super.key,
    required this.item,
    required this.now,
    this.childName,
    this.onTap,
  });

  final ParentScheduleItem item;
  final DateTime now;

  /// "Cả nhà": thêm tên con vào dòng phụ.
  final String? childName;
  final VoidCallback? onTap;

  /// Buổi chưa kết thúc sớm nhất; item demo không có giờ thật coi như hôm nay.
  static ParentScheduleItem? pick(
    List<ParentScheduleItem> items,
    DateTime now,
  ) {
    final open = items
        .where((s) => s.statusAt(now) != ParentSessionStatus.completed)
        .toList();
    if (open.isEmpty) return null;
    final timed = open.where((s) => s.startAt != null).toList()
      ..sort((a, b) => a.startAt!.compareTo(b.startAt!));
    final untimed = open.where((s) => s.startAt == null);
    return untimed.firstOrNull ?? timed.firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final on = cs.onPrimaryContainer;

    final start = item.startAt?.toLocal();
    final isToday =
        start == null ||
        (start.year == now.year &&
            start.month == now.month &&
            start.day == now.day);
    final hm = DateFormat('HH:mm');
    final startText = start == null ? item.startTime : hm.format(start);
    final end =
        item.endAt?.toLocal() ??
        start?.add(Duration(minutes: item.durationMinutes ?? 90));
    final endText = end == null ? item.endTime : hm.format(end);
    final range = endText == null || endText.isEmpty
        ? startText
        : '$startText–$endText';
    final place = placeLabel(l10n, item);

    final dayLabel = isToday
        ? l10n.parentHomeTodayTitle
        : DateFormat('EEEE', locale).format(start);
    final big = isToday ? startText : DateFormat('dd/MM').format(start);
    final sub = [
      if (childName case final name? when name.isNotEmpty) name,
      // Hôm nay: giờ bắt đầu đã ở ô lớn → chỉ hiện phòng, tránh lặp giờ
      ...(isToday ? [place] : [range, place]),
    ].where((s) => s.isNotEmpty).join(' · ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Material(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('home_next_session'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 44),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        dayLabel,
                        style: tt.labelSmall?.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: on.withValues(alpha: 0.8),
                        ),
                      ),
                      Text(
                        big,
                        style: tt.headlineSmall?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: on,
                        ),
                      ),
                      // Hôm nay: giờ kết thúc ngay dưới giờ bắt đầu
                      if (isToday && endText != null && endText.isNotEmpty)
                        Text(
                          '–$endText',
                          style: tt.labelSmall?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: on.withValues(alpha: 0.8),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.parentHomeNextSession.toUpperCase(),
                        style: tt.labelSmall?.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.42,
                          color: on.withValues(alpha: 0.75),
                        ),
                      ),
                      Text(
                        item.subjectName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodyMedium?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: on,
                        ),
                      ),
                      if (sub.isNotEmpty)
                        Text(
                          sub,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall?.copyWith(
                            fontSize: 12,
                            color: on.withValues(alpha: 0.85),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Icons.chevron_right_rounded, size: 20, color: on),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // "Phòng 203" (không lặp chữ khi API đã ghi sẵn), online, tại trung tâm
  static String placeLabel(AppLocalizations l10n, ParentScheduleItem item) {
    final room = item.locationOrLink.trim();
    if (item.startAt == null) return room;
    if (item.mode == ParentScheduleMode.online) {
      return l10n.parentP1ScheduleOnline;
    }
    if (room.isEmpty) return l10n.parentP1ScheduleAtCampus;
    return RegExp(r'^\d').hasMatch(room)
        ? l10n.parentP1TimetableRoom(room)
        : room;
  }
}
