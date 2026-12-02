import 'package:flutter/material.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/home/widgets/home_section.dart';
import 'package:study/features/parent/presentation/schedule/parent_session_detail_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Khối "Hôm nay": buổi học trong ngày, chạm mở chi tiết buổi.
class HomeTodaySection extends StatelessWidget {
  const HomeTodaySection({
    super.key,
    required this.schedules,
    required this.children,
    required this.status,
    required this.showChildName,
    required this.onRetry,
    this.errorMessage,
    this.onViewSchedule,
    this.now,
  });

  final List<ParentScheduleItem> schedules;
  final List<FamilyScopeChild> children;
  final HomeSectionStatus status;
  final bool showChildName;
  final VoidCallback onRetry;
  final String? errorMessage;
  final VoidCallback? onViewSchedule;

  /// Inject cho test; mặc định giờ hiện tại.
  final DateTime? now;

  // Chỉ giữ buổi trong ngày (hoặc đang diễn ra); item demo không có giờ thật
  static List<ParentScheduleItem> todayOf(
    List<ParentScheduleItem> items,
    DateTime now,
  ) {
    return items.where((s) {
      final start = s.startAt?.toLocal();
      if (start == null) return true;
      if (s.statusAt(now) == ParentSessionStatus.inProgress) return true;
      return start.year == now.year &&
          start.month == now.month &&
          start.day == now.day;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = now ?? DateTime.now();
    final List<Widget> rows;
    switch (status) {
      case HomeSectionStatus.initial:
      case HomeSectionStatus.loading:
        rows = const [HomeSkeletonRow()];
      case HomeSectionStatus.failure:
        rows = [
          HomeInlineError(
            message: errorMessage ?? l10n.parentP1UpcomingLoadFailed,
            onRetry: onRetry,
          ),
        ];
      case HomeSectionStatus.success:
        final today = todayOf(schedules, current);
        rows = today.isEmpty
            ? [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Text(
                    l10n.parentHomeTodayEmpty,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ]
            : [for (final item in today) _row(context, item, current)];
    }
    return HomeSection(
      title: l10n.parentHomeTodayTitle,
      actionLabel: l10n.parentHomeViewSchedule,
      onAction: onViewSchedule,
      children: rows,
    );
  }

  Widget _row(BuildContext context, ParentScheduleItem item, DateTime now) {
    final l10n = AppLocalizations.of(context)!;
    final child = children.where((c) => c.id == item.childId).firstOrNull;
    final childName = item.childName.isNotEmpty
        ? item.childName
        : (child?.name ?? '');
    final room = item.locationOrLink.trim();
    // Item API giữ raw phòng → dựng nhãn theo locale
    final location = item.startAt == null
        ? room
        : room.isNotEmpty
        ? l10n.parentP1ScheduleRoom(room)
        : item.mode == ParentScheduleMode.online
        ? l10n.parentP1ScheduleOnline
        : l10n.parentP1ScheduleAtCampus;
    final session = item.toSession(
      fallbackChildName: child?.name,
      fallbackBadgeColor: child?.badgeColor,
      locationLabel: item.startAt == null ? null : location,
      lessonTopicFallback: l10n.parentScheduleTopicFallback(item.subjectName),
    );
    final ongoing = item.statusAt(now) == ParentSessionStatus.inProgress;
    return AppListRow(
      leading: AppTimeLeading(item.startTime),
      title: showChildName && childName.isNotEmpty
          ? '$childName · ${item.subjectName}'
          : item.subjectName,
      subtitle: location,
      trailing: ongoing
          ? HomeStatusLabel(
              label: l10n.parentP1ScheduleOngoing,
              color: context.tokens.success,
            )
          : null,
      showChevron: false,
      onTap: () => ParentSessionDetailScreen.open(
        context,
        session: session,
        child: child,
      ),
    );
  }
}
