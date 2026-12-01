import 'package:flutter/material.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/home/widgets/home_section_skeletons.dart';
import 'package:study/features/parent/presentation/home/widgets/section_error_card.dart';
import 'package:study/features/parent/presentation/widgets/widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Mục "Cần xử lý": phân loại theo 4 mức ưu tiên (Tier 1 -> Tier 4).
/// Hỗ trợ Partial Failure (tự có skeleton và error retry riêng) và Collapse.
/// Khi chọn "Tất cả các con": nhóm theo từng con với ChildGroupSubHeader.
class ActionRequiredSection extends StatefulWidget {
  const ActionRequiredSection({
    super.key,
    required this.alerts,
    required this.childrenNames,
    this.children = const [],
    this.selectedChildId,
    this.status = HomeSectionStatus.success,
    this.errorMessage,
    this.onRetry,
    this.onAlertTap,
  });

  final List<ParentAlertItem> alerts;
  final String childrenNames;
  final List<FamilyScopeChild> children;
  final String? selectedChildId;
  final HomeSectionStatus status;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final ValueChanged<ParentAlertItem>? onAlertTap;

  @override
  State<ActionRequiredSection> createState() => _ActionRequiredSectionState();
}

class _ActionRequiredSectionState extends State<ActionRequiredSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isEmpty = widget.alerts.isEmpty;
    final hasEmergency = widget.alerts.any(
      (a) => a.tier == ParentAlertTier.emergency,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, isEmpty, hasEmergency),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 250),
          crossFadeState: _isExpanded
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: _buildContent(context, cs, isEmpty),
          secondChild: const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, ColorScheme cs, bool isEmpty) {
    final l10n = AppLocalizations.of(context)!;
    if (widget.status == HomeSectionStatus.loading) {
      return const ActionRequiredSkeleton();
    }

    if (widget.status == HomeSectionStatus.failure) {
      return SectionErrorCard(
        message: widget.errorMessage ?? l10n.parentHomeActionLoadFailed,
        onRetry: widget.onRetry ?? () {},
      );
    }

    if (isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          0,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadius.borderLg,
            border: Border.all(color: const Color(0xFFA7F3D0)),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: _EmptyAlertCard(childrenNames: widget.childrenNames),
        ),
      );
    }

    // Đảm bảo sắp xếp đúng 4 Tiers: Tier 1 -> Tier 4
    final sortedAlerts = List<ParentAlertItem>.from(widget.alerts)
      ..sort((a, b) => a.tier.index.compareTo(b.tier.index));

    // Nếu chọn "Tất cả các con" (selectedChildId == null) -> nhóm theo từng con
    if (widget.selectedChildId == null && widget.children.isNotEmpty) {
      final childrenWithAlerts = <Widget>[];
      final renderedAlerts = <ParentAlertItem>{};

      for (final child in widget.children) {
        final childAlerts = sortedAlerts.where((a) {
          if (a.childId != null && a.childId == child.id) return true;
          return a.childName == child.name;
        }).toList();

        if (childAlerts.isNotEmpty) {
          renderedAlerts.addAll(childAlerts);
          childrenWithAlerts.add(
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
                      countLabel: l10n.parentHomeActionChildCount(
                        childAlerts.length,
                      ),
                    ),
                  ),
                  for (final alert in childAlerts)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xs,
                        AppSpacing.lg,
                        0,
                      ),
                      child: _AlertItemCard(
                        alert: alert,
                        onTap: widget.onAlertTap != null
                            ? () => widget.onAlertTap!(alert)
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          );
        }
      }

      final remainingAlerts = sortedAlerts
          .where((a) => !renderedAlerts.contains(a))
          .toList();
      if (remainingAlerts.isNotEmpty) {
        childrenWithAlerts.add(
          Column(
            children: [
              for (final alert in remainingAlerts)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _AlertItemCard(
                    alert: alert,
                    onTap: widget.onAlertTap != null
                        ? () => widget.onAlertTap!(alert)
                        : null,
                  ),
                ),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: childrenWithAlerts,
      );
    }

    return Column(
      children: [
        for (var i = 0; i < sortedAlerts.length; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            child: _AlertItemCard(
              alert: sortedAlerts[i],
              onTap: widget.onAlertTap != null
                  ? () => widget.onAlertTap!(sortedAlerts[i])
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, bool isEmpty, bool hasEmergency) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final dotColor = isEmpty
        ? AchievementColors.green
        : (hasEmergency ? AchievementColors.red : const Color(0xFFD97706));

    final countLabel = isEmpty
        ? l10n.parentHomeActionNoBacklog
        : l10n.parentHomeActionReminderCount(widget.alerts.length);

    final badgeBg = isEmpty
        ? const Color(0xFFECFDF5)
        : (hasEmergency ? const Color(0xFFFEE2E2) : const Color(0xFFFEF3C7));

    final badgeTextColor = isEmpty
        ? const Color(0xFF059669)
        : (hasEmergency ? AchievementColors.red : const Color(0xFFB45309));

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
                  child: Container(
                    width: 8.5,
                    height: 8.5,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              AppSpacing.hGap8,
              Text(
                l10n.parentHomeActionTitle,
                style: tt.labelLarge?.copyWith(
                  color: cs.slate900,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              if (widget.status == HomeSectionStatus.success)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: AppRadius.borderFull,
                    border: isEmpty
                        ? Border.all(color: const Color(0xFFA7F3D0))
                        : null,
                  ),
                  child: Text(
                    countLabel,
                    style: tt.labelMedium?.copyWith(
                      color: badgeTextColor,
                      fontWeight: FontWeight.w700,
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

class _EmptyAlertCard extends StatelessWidget {
  const _EmptyAlertCard({required this.childrenNames});

  final String childrenNames;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: AppRadius.borderMd,
          ),
          child: const Icon(
            Icons.verified_user_outlined,
            color: Color(0xFF10B981),
            size: 22,
          ),
        ),
        AppSpacing.hGap12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.parentHomeActionEmptyTitle,
                style: tt.titleSmall?.copyWith(
                  color: cs.slate900,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.parentHomeActionEmptyBody(childrenNames),
                style: tt.bodySmall?.copyWith(color: cs.slate500),
              ),
            ],
          ),
        ),
        AppSpacing.hGap8,
        Text(
          l10n.parentHomeActionAllStable,
          style: tt.labelSmall?.copyWith(
            color: const Color(0xFF059669),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _AlertItemCard extends StatelessWidget {
  const _AlertItemCard({required this.alert, this.onTap});

  final ParentAlertItem alert;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    // Màu sắc và Icon trực quan theo 4 Tiers
    final (Color accent, Color bg, IconData iconData) = switch (alert.tier) {
      ParentAlertTier.emergency => (
        AchievementColors.red,
        const Color(0xFFFEE2E2),
        alert.type == ParentAlertType.overdue
            ? Icons.assignment_late_outlined
            : Icons.update_rounded,
      ),
      ParentAlertTier.dueToday => (
        const Color(0xFFD97706),
        const Color(0xFFFEF3C7),
        Icons.alarm_rounded,
      ),
      ParentAlertTier.nextEvent => (
        const Color(0xFF2563EB),
        const Color(0xFFEFF6FF),
        Icons.event_note_rounded,
      ),
      ParentAlertTier.generalInfo => (
        const Color(0xFF475569),
        const Color(0xFFF1F5F9),
        Icons.info_outline_rounded,
      ),
    };
    final texts = _alertTexts(AppLocalizations.of(context)!, alert);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.borderLg,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: AppRadius.borderMd,
                  ),
                  child: Icon(iconData, color: accent, size: 22),
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        texts.title,
                        style: tt.titleSmall?.copyWith(
                          color: cs.slate900,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        texts.detail,
                        style: tt.bodySmall?.copyWith(color: cs.slate600),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.schedule_rounded, size: 13, color: accent),
                          AppSpacing.hGap4,
                          Expanded(
                            child: Text(
                              texts.meta,
                              style: tt.labelSmall?.copyWith(color: accent),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppSpacing.hGap8,
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: AppRadius.borderFull,
                      ),
                      child: Text(
                        texts.tag,
                        style: tt.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    AppSpacing.hGap4,
                    Icon(
                      Icons.chevron_right_rounded,
                      color: cs.slate400,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Alert quá hạn / list chưa tải đủ: dựng text theo locale; alert khác giữ text sẵn
({String title, String detail, String meta, String tag}) _alertTexts(
  AppLocalizations l10n,
  ParentAlertItem alert,
) {
  final overdue = alert.overdueNotice;
  if (overdue != null) {
    final childName = alert.childName.isEmpty
        ? l10n.parentChildDefaultName
        : alert.childName;

    return (
      title: '$childName • ${alert.subjectName}',
      detail: l10n.parentAlertOverdueDetail(
        overdue.title ?? l10n.parentAlertHomework,
      ),
      meta: overdue.dueDate.isNotEmpty
          ? l10n.parentAlertDueDate(overdue.dueDate)
          : l10n.parentAlertDuePassed,
      tag: l10n.parentHomeworkFilterOverdue,
    );
  }
  final partial = alert.partialNotice;
  if (partial == null) {
    return (
      title: '${alert.childName} • ${alert.subjectName}',
      detail: alert.detail,
      meta: alert.metaText,
      tag: alert.tagLabel,
    );
  }
  final total = partial.total;
  final scope = total != null && total > partial.loaded
      ? '${partial.loaded}/$total'
      : l10n.parentAlertPartialFirst(partial.loaded);
  return (
    title: '${l10n.parentChildDefaultName} • ${l10n.parentAlertHomework}',
    detail: l10n.parentAlertPartialDetail(scope),
    meta: l10n.parentAlertPartialMeta,
    tag: l10n.parentAlertPartialTag,
  );
}
