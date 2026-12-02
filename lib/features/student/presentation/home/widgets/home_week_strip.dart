import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/student_stats_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// "Tuần này" gọn 1 dải: chuỗi ngày · cấp · XP · huy hiệu.
class HomeWeekStrip extends StatelessWidget {
  const HomeWeekStrip({
    super.key,
    required this.stats,
    required this.earnedBadgeCount,
    this.onTap,
  });

  final StudentStatsModel stats;
  final int earnedBadgeCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final items = [
      (
        Icons.local_fire_department_rounded,
        tokens.streak,
        l10n.studentAchievementStreakTitle(stats.streakDays),
      ),
      (
        Icons.military_tech_rounded,
        cs.primary,
        l10n.studentAchievementLevelLabel(stats.displayLevel),
      ),
      (
        Icons.bolt_rounded,
        cs.tertiary,
        l10n.studentAchievementXpValue('${stats.currentXp}'),
      ),
      (
        Icons.workspace_premium_rounded,
        tokens.medalGoldDeep,
        l10n.studentAchievementBadgeCount(earnedBadgeCount),
      ),
    ];

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderMd,
      child: Padding(
        padding: AppSpacing.paddingVerticalMd,
        child: Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final (icon, color, label) in items)
                    _StatItem(icon: icon, color: color, label: label),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppIconSize.sm, color: color),
        AppSpacing.hGap4,
        Flexible(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
