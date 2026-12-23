import 'package:flutter/material.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/home/widgets/home_schedule_rows.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/widgets.dart';

/// Một mốc của "Hôm nay học N buổi": buổi trong lịch và/hoặc buổi live.
class HomeTimelineSlot {
  const HomeTimelineSlot({
    required this.state,
    this.start,
    this.end,
    this.item,
    this.live,
  });

  final DayTimelineState state;
  final DateTime? start;
  final DateTime? end;

  /// Buổi trong lịch hôm nay; null = buổi live không có trong lịch.
  final ScheduleItemModel? item;

  /// Buổi live đang mở → có nút "Vào lớp".
  final StudentLiveSession? live;
}

/// Gộp lịch hôm nay với buổi live đang diễn ra thành các mốc theo giờ.
/// Buổi lịch có `livestream_id` trùng buổi live thì gộp làm một.
List<HomeTimelineSlot> buildHomeTimelineSlots({
  required List<ScheduleItemModel> items,
  required List<StudentLiveSession> liveSessions,
  required DateTime now,
}) {
  final liveById = {
    for (final s in liveSessions)
      if (!s.isFinished) s.id.toLowerCase(): s,
  };
  final slots = <HomeTimelineSlot>[];
  for (final item in items) {
    final live = liveById.remove(item.livestreamId?.toLowerCase());
    final state = live != null
        ? DayTimelineState.live
        : !item.endTime.isAfter(now)
        ? DayTimelineState.done
        : !item.startTime.isAfter(now)
        ? DayTimelineState.live
        : DayTimelineState.upcoming;
    slots.add(
      HomeTimelineSlot(
        state: state,
        start: item.startTime,
        end: item.endTime,
        item: item,
        live: live,
      ),
    );
  }
  for (final live in liveById.values) {
    slots.add(
      HomeTimelineSlot(
        state: DayTimelineState.live,
        start: live.startedAt ?? live.scheduledAt,
        end: live.scheduledEndAt,
        live: live,
      ),
    );
  }
  slots.sort((a, b) => (a.start ?? now).compareTo(b.start ?? now));
  return slots;
}

/// Dòng thời gian hôm nay ở Home: buổi live là thẻ có "Vào lớp",
/// buổi đã xong mờ đi, buổi sắp tới là dòng gọn.
class HomeTodayTimeline extends StatelessWidget {
  const HomeTodayTimeline({
    super.key,
    required this.slots,
    required this.onItemTap,
    required this.onJoin,
  });

  final List<HomeTimelineSlot> slots;
  final void Function(ScheduleItemModel) onItemTap;
  final void Function(StudentLiveSession) onJoin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DayTimeline(
      entries: [
        for (final slot in slots)
          DayTimelineEntry(
            time: slot.start == null ? '' : homeTime(slot.start!),
            state: slot.state,
            child: _content(l10n, slot),
          ),
      ],
    );
  }

  Widget _content(AppLocalizations l10n, HomeTimelineSlot slot) {
    final item = slot.item;
    final live = slot.live;
    final title = item?.title ?? _liveTitle(l10n, live!);
    final subtitle = item == null ? null : homeScheduleSubtitle(l10n, item);
    final onTap = item == null ? null : () => onItemTap(item);

    if (slot.state == DayTimelineState.live) {
      final end = slot.end;
      return DayTimelineLiveCard(
        status: end == null
            ? l10n.studentLiveNowTitle.toUpperCase()
            : l10n.homeTimelineLiveUntil(homeTime(end)),
        title: title,
        subtitle: subtitle,
        actionLabel: live == null ? null : l10n.homeActionJoin,
        onAction: live == null ? null : () => onJoin(live),
        onTap: onTap ?? (live == null ? null : () => onJoin(live)),
      );
    }
    return DayTimelineRow(
      title: title,
      subtitle: subtitle,
      muted: slot.state == DayTimelineState.done,
      onTap: onTap,
    );
  }

  static String _liveTitle(AppLocalizations l10n, StudentLiveSession s) =>
      s.title.isEmpty ? l10n.studentLiveUntitled : s.title;
}
