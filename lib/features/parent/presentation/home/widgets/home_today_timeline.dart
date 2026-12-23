import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/home/widgets/home_next_session.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/widgets.dart';

/// Khối "Hôm nay các con học n buổi": dòng thời gian các buổi trong ngày.
///
/// Buổi đang học → thẻ viền màu nhấn có tên con; đã xong → chữ mờ;
/// sắp tới → tên con + môn + chuyên đề · nơi học.
class HomeTodayTimeline extends StatelessWidget {
  const HomeTodayTimeline({
    super.key,
    required this.sessions,
    required this.now,
    required this.accent,
    required this.childNameOf,
    this.onOpen,
    this.onViewSchedule,
  });

  /// Buổi hôm nay, đã sắp theo giờ (xem [today]).
  final List<ParentScheduleItem> sessions;
  final DateTime now;
  final Color accent;

  /// Tên con của buổi; null/rỗng → không ghi tên.
  final String? Function(ParentScheduleItem item) childNameOf;
  final ValueChanged<ParentScheduleItem>? onOpen;
  final VoidCallback? onViewSchedule;

  /// Buổi thuộc hôm nay (item demo không có giờ thật coi như hôm nay),
  /// sắp theo giờ bắt đầu.
  static List<ParentScheduleItem> today(
    List<ParentScheduleItem> items,
    DateTime now,
  ) {
    bool isToday(ParentScheduleItem s) {
      final start = s.startAt?.toLocal();
      return start == null ||
          (start.year == now.year &&
              start.month == now.month &&
              start.day == now.day);
    }

    final list = items.where(isToday).toList();
    final indexed = list.indexed.toList()
      ..sort((a, b) {
        final byTime = _startText(a.$2).compareTo(_startText(b.$2));
        return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
      });
    return [for (final (_, s) in indexed) s];
  }

  static final _hm = DateFormat('HH:mm');

  static String _startText(ParentScheduleItem s) {
    final start = s.startAt?.toLocal();
    return start == null ? s.startTime : _hm.format(start);
  }

  static String _endText(ParentScheduleItem s) {
    final start = s.startAt?.toLocal();
    final end =
        s.endAt?.toLocal() ??
        start?.add(Duration(minutes: s.durationMinutes ?? 90));
    return end == null ? (s.endTime ?? '') : _hm.format(end);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      key: const Key('home_today_timeline'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ParentSectionHeader(
          l10n.parentHomeChildrenStudyToday(sessions.length),
          actionLabel: l10n.parentHomeViewSchedule,
          onAction: onViewSchedule,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            kParentSectionHPadding,
            AppSpacing.xs,
            kParentSectionHPadding,
            0,
          ),
          child: DayTimeline(
            accent: accent,
            entries: [for (final s in sessions) _entry(context, l10n, s)],
          ),
        ),
      ],
    );
  }

  DayTimelineEntry _entry(
    BuildContext context,
    AppLocalizations l10n,
    ParentScheduleItem s,
  ) {
    final name = childNameOf(s)?.trim();
    final hasName = name != null && name.isNotEmpty;
    final topic = s.lessonTopic?.trim();
    final subtitle = [
      if (topic != null && topic.isNotEmpty) topic,
      HomeNextSession.placeLabel(l10n, s),
    ].where((t) => t.isNotEmpty).join(' · ');
    final onTap = onOpen == null ? null : () => onOpen!(s);
    final state = switch (s.statusAt(now)) {
      ParentSessionStatus.inProgress => DayTimelineState.live,
      ParentSessionStatus.completed ||
      ParentSessionStatus.cancelled => DayTimelineState.done,
      ParentSessionStatus.upcoming ||
      ParentSessionStatus.rescheduled => DayTimelineState.upcoming,
    };
    final end = _endText(s);
    final key = Key('home_timeline_${s.id ?? s.startTime}');
    final child = switch (state) {
      DayTimelineState.live => DayTimelineLiveCard(
        key: key,
        status: hasName
            ? l10n.homeChildLiveUntil(name.toUpperCase(), end)
            : l10n.homeTimelineLiveUntil(end),
        title: s.subjectName,
        subtitle: subtitle.isEmpty ? null : subtitle,
        accent: accent,
        onTap: onTap,
      ),
      DayTimelineState.done => DayTimelineRow(
        key: key,
        overline: hasName ? name.toUpperCase() : null,
        title: s.subjectName,
        muted: true,
        onTap: onTap,
      ),
      DayTimelineState.upcoming => DayTimelineRow(
        key: key,
        overline: hasName ? name.toUpperCase() : null,
        title: s.subjectName,
        subtitle: subtitle.isEmpty ? null : subtitle,
        onTap: onTap,
      ),
    };
    return DayTimelineEntry(time: _startText(s), state: state, child: child);
  }
}
