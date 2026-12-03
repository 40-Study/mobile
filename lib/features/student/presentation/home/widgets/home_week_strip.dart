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
    this.onStreakTap,
  });

  final StudentStatsModel stats;
  final int earnedBadgeCount;
  final VoidCallback? onTap;

  /// Bấm riêng số chuỗi để mở sheet streak.
  final VoidCallback? onStreakTap;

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
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final (i, (icon, color, label)) in items.indexed)
                    if (i == 0 && onStreakTap != null)
                      Semantics(
                        button: true,
                        label: l10n.studentStreakOpen,
                        child: InkWell(
                          onTap: onStreakTap,
                          borderRadius: AppRadius.borderMd,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: AppSpacing.xxxl,
                            ),
                            child: _StatItem(
                              icon: icon,
                              color: color,
                              label: label,
                            ),
                          ),
                        ),
                      )
                    else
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
