import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class StatsHeroCard extends StatelessWidget {
  const StatsHeroCard({super.key, required this.stats});

  final StudentStatsModel stats;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    // level_progress là % trong cấp (backend), không có XP mốc cấp kế.
    final xpProgress = stats.levelProgressRatio;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: cs.outline),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Center(
                  child: Text(
                    '${stats.level}',
                    style: tt.titleLarge?.copyWith(
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.studentAchievementLevelLabel(stats.displayLevel),
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppSpacing.vGap4,
                    Text(
                      stats.levelProgressClamped >= 100
                          ? l10n.studentAchievementLevelProgressComplete
                          : l10n.studentAchievementLevelProgressHint(
                              stats.levelProgressClamped,
                              stats.displayLevel,
                            ),
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Text(
                l10n.studentAchievementXpValue('${stats.currentXp}'),
                style: tt.labelMedium?.copyWith(color: cs.primary),
              ),
            ],
          ),
          AppSpacing.vGap12,
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(value: xpProgress, minHeight: 6),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  icon: Icons.local_fire_department_outlined,
                  value: '${stats.streakDays}',
                  label: l10n.studentAchievementHeroStreakLabel,
                  color: cs.tertiary,
                ),
              ),
              _Divider(color: cs.outlineVariant),
              Expanded(
                child: _StatItem(
                  icon: Icons.task_alt_outlined,
                  value: '${stats.completedCourses}',
                  label: l10n.studentAchievementHeroCoursesLabel,
                  color: cs.secondary,
                ),
              ),
              _Divider(color: cs.outlineVariant),
              Expanded(
                child: _StatItem(
                  icon: Icons.schedule_outlined,
                  value: '${stats.totalStudyHours.toStringAsFixed(0)}h',
                  label: l10n.studentAchievementHeroStudiedLabel,
                  color: cs.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 44, color: color);
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Column(
      children: [
        Icon(icon, color: color, size: 21),
        AppSpacing.vGap4,
        Text(
          value,
          style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(
          label,
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
