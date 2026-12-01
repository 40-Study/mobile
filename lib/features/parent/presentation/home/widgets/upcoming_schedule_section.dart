import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/home/widgets/home_section_skeletons.dart';
import 'package:study/features/parent/presentation/home/widgets/section_error_card.dart';
import 'package:study/features/parent/presentation/schedule/parent_session_detail_screen.dart';
import 'package:study/features/parent/presentation/widgets/widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Mục "Hôm nay / Tiếp theo": lịch học sắp tới.
/// Khi rỗng hiển thị Empty State "Hôm nay không có ca học nào".
/// Tiêu đề nằm ngoài card, mỗi ca học là một thẻ card độc lập, hỗ trợ thu gọn/mở rộng.
/// Hỗ trợ Partial Failure và Skeleton loading riêng biệt.
/// Khi chọn "Tất cả các con": nhóm theo từng con với ChildGroupSubHeader.
class UpcomingScheduleSection extends StatefulWidget {
  const UpcomingScheduleSection({
    super.key,
    required this.schedules,
    this.children = const [],
    this.selectedChildId,
    this.status = HomeSectionStatus.success,
    this.errorMessage,
    this.onRetry,
    this.onViewFullSchedule,
    this.onScheduleTap,
  });

  final List<ParentScheduleItem> schedules;
  final List<FamilyScopeChild> children;
  final String? selectedChildId;
  final HomeSectionStatus status;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onViewFullSchedule;
  final ValueChanged<ParentScheduleItem>? onScheduleTap;

  @override
  State<UpcomingScheduleSection> createState() =>
      _UpcomingScheduleSectionState();
}

class _UpcomingScheduleSectionState extends State<UpcomingScheduleSection> {
  bool _isExpanded = true;

  String _formattedDate(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text = DateFormat.MMMEd(locale).format(DateTime.now());
    return text[0].toUpperCase() + text.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 250),
          crossFadeState: _isExpanded
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: _buildContent(context, cs),
          secondChild: const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, ColorScheme cs) {
    if (widget.status == HomeSectionStatus.loading) {
      return const UpcomingScheduleSkeleton();
    }

    if (widget.status == HomeSectionStatus.failure) {
      return SectionErrorCard(
        message:
            widget.errorMessage ??
            AppLocalizations.of(context)!.parentP1UpcomingLoadFailed,
        onRetry: widget.onRetry ?? () {},
      );
    }

    if (widget.schedules.isEmpty) {
      return Container(
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          0,
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: AppRadius.borderLg,
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
              color: cs.shadow.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: _EmptyScheduleCard(
          onViewFullSchedule: widget.onViewFullSchedule,
        ),
      );
    }

    // Nếu chọn "Tất cả các con" (selectedChildId == null)
    // -> nhóm ca học theo từng con
    if (widget.selectedChildId == null && widget.children.isNotEmpty) {
      final childrenWithSchedules = <Widget>[];
      final renderedSchedules = <ParentScheduleItem>{};

      for (final child in widget.children) {
        final childSchedules = widget.schedules.where((s) {
          if (s.childId != null && s.childId == child.id) return true;
          return s.childName == child.name;
        }).toList();

        if (childSchedules.isNotEmpty) {
          renderedSchedules.addAll(childSchedules);
          childrenWithSchedules.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: ChildGroupSubHeader(
                      child: child,
                      countLabel: AppLocalizations.of(
                        context,
                      )!.parentP1UpcomingSessionCount(childSchedules.length),
                    ),
                  ),
                  for (final item in childSchedules)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xs,
                        AppSpacing.lg,
                        0,
                      ),
                      child: _buildCard(context, item),
                    ),
                ],
              ),
            ),
          );
        }
      }

      final remainingSchedules = widget.schedules
          .where((s) => !renderedSchedules.contains(s))
          .toList();
      if (remainingSchedules.isNotEmpty) {
        childrenWithSchedules.add(
          Column(
            children: [
              for (final item in remainingSchedules)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _buildCard(context, item),
                ),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: childrenWithSchedules,
      );
    }

    return Column(
      children: [
        for (var i = 0; i < widget.schedules.length; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            child: _buildCard(context, widget.schedules[i]),
          ),
      ],
    );
  }

  // Card + nhãn thời gian thật (đang diễn ra / bắt đầu sau X / ngày giờ)
  Widget _buildCard(BuildContext context, ParentScheduleItem item) {
    final child = widget.children
        .where((c) => c.id == item.childId)
        .firstOrNull;
    final l10n = AppLocalizations.of(context)!;
    final room = item.locationOrLink.trim();
    // Item API (có startAt) giữ raw phòng => dựng nhãn theo locale
    final locationLabel = item.startAt == null
        ? null
        : room.isNotEmpty
        ? l10n.parentP1ScheduleRoom(room)
        : item.mode == ParentScheduleMode.online
        ? l10n.parentP1ScheduleOnline
        : l10n.parentP1ScheduleAtCampus;
    final session = item.toSession(
      fallbackChildName: child?.name,
      fallbackBadgeColor: child?.badgeColor,
      locationLabel: locationLabel,
      lessonTopicFallback: l10n.parentScheduleTopicFallback(item.subjectName),
    );
    final card = ParentScheduleCard(
      session: session,
      onTap: widget.onScheduleTap != null
          ? () => widget.onScheduleTap!(item)
          : () => ParentSessionDetailScreen.open(
              context,
              session: session,
              child: child,
            ),
    );
    final when = _whenLabel(context, item, DateTime.now());
    if (when == null) return card;
    final cs = Theme.of(context).colorScheme;
    final ongoing =
        item.statusAt(DateTime.now()) == ParentSessionStatus.inProgress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Text(
            when,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: ongoing ? TogetherSemanticColors.success : cs.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        card,
      ],
    );
  }

  /// null khi item không có thời điểm thật (dữ liệu demo).
  static String? _whenLabel(
    BuildContext context,
    ParentScheduleItem item,
    DateTime now,
  ) {
    final start = item.startAt;
    if (start == null) return null;
    final l10n = AppLocalizations.of(context)!;
    if (item.statusAt(now) == ParentSessionStatus.inProgress) {
      return l10n.parentP1ScheduleOngoing;
    }
    final diff = start.difference(now);
    if (diff.inMinutes < 60) {
      return l10n.parentP1ScheduleStartsInMinutes(
        diff.inMinutes < 1 ? 1 : diff.inMinutes,
      );
    }
    if (diff.inHours < 12) {
      return l10n.parentP1ScheduleStartsInHours(diff.inHours);
    }
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat('EEEE, dd/MM · HH:mm', locale).format(start);
    return date[0].toUpperCase() + date.substring(1);
  }

  Widget _buildHeader(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: InkWell(
        onTap: () => setState(() => _isExpanded = !_isExpanded),
        borderRadius: AppRadius.borderMd,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: Center(
                  child: Icon(
                    Icons.calendar_today_rounded,
                    color: cs.blue600,
                    size: 19,
                  ),
                ),
              ),
              AppSpacing.hGap8,
              // Expanded/Flexible để header không tràn khi chữ to
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.parentP1UpcomingTitle,
                  style: tt.labelLarge?.copyWith(
                    color: cs.slate900,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  _formattedDate(context),
                  textAlign: TextAlign.end,
                  style: tt.bodySmall?.copyWith(
                    color: cs.slate500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              AppSpacing.hGap8,
              AnimatedRotation(
                turns: _isExpanded ? 0 : 0.5,
                duration: const Duration(milliseconds: 250),
                child: Icon(
                  Icons.keyboard_arrow_up_rounded,
                  color: cs.slate500,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyScheduleCard extends StatelessWidget {
  const _EmptyScheduleCard({this.onViewFullSchedule});

  final VoidCallback? onViewFullSchedule;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.event_available_outlined,
              color: cs.blue600,
              size: 24,
            ),
          ),
          AppSpacing.vGap12,
          Text(
            AppLocalizations.of(context)!.parentP1UpcomingEmptyTitle,
            style: tt.titleSmall?.copyWith(
              color: cs.slate900,
              fontWeight: FontWeight.w700,
            ),
          ),
          AppSpacing.vGap4,
          Text(
            AppLocalizations.of(context)!.parentP1UpcomingEmptyMessage,
            style: tt.bodySmall?.copyWith(color: cs.slate500, height: 1.5),
            textAlign: TextAlign.center,
          ),
          AppSpacing.vGap8,
          InkWell(
            onTap: onViewFullSchedule,
            borderRadius: AppRadius.borderSm,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context)!.parentP1UpcomingViewFull,
                    style: tt.labelMedium?.copyWith(
                      color: cs.blue600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: cs.blue600,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
