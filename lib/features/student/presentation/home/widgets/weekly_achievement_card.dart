import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/student_stats_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class WeeklyAchievementCard extends StatelessWidget {
  const WeeklyAchievementCard({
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
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    // level_progress là % trong cấp (backend); không bịa mẫu số XP.
    final xpProgress = stats.levelProgressRatio;
    final dayLabels = [
      l10n.studentAchievementWeekdayMon,
      l10n.studentAchievementWeekdayTue,
      l10n.studentAchievementWeekdayWed,
      l10n.studentAchievementWeekdayThu,
      l10n.studentAchievementWeekdayFri,
      l10n.studentAchievementWeekdaySat,
      l10n.studentAchievementWeekdaySun,
    ];
    final activeDays = stats.streakDays.clamp(0, 7);

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.6),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: context.tokens.streakContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.local_fire_department_rounded,
                        color: context.learningPalette.streakAccent,
                        size: 24,
                      ),
                    ),
                    AppSpacing.hGap12,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.studentAchievementStreakTitle(
                              stats.streakDays,
                            ),
                            style: tt.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.slate900,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            l10n.studentAchievementBadgesUnlocked(
                              earnedBadgeCount,
                            ),
                            style: tt.bodySmall?.copyWith(color: cs.slate500),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: cs.slate400),
                  ],
                ),
                AppSpacing.vGap16,
                Row(
                  children: List.generate(7, (index) {
                    final isActive = index < activeDays;
                    final isLatest = activeDays > 0 && index == activeDays - 1;

                    return Expanded(
                      child: Column(
                        children: [
                          Text(
                            dayLabels[index],
                            style: tt.labelSmall?.copyWith(color: cs.slate500),
                          ),
                          AppSpacing.vGap8,
                          Container(
                            width: isLatest ? 12 : 8,
                            height: isLatest ? 12 : 8,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? context.learningPalette.streakAccent
                                  : cs.slate200,
                              shape: BoxShape.circle,
                              border: isLatest
                                  ? Border.all(
                                      color: context.tokens.streakContainer,
                                      width: 2.5,
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                AppSpacing.vGap16,
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        l10n.studentAchievementLevelLabel(stats.displayLevel),
                        style: tt.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.slate900,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        '${l10n.studentAchievementXpValue('${stats.currentXp}')}'
                        ' • ${stats.levelProgressClamped}%',
                        style: tt.labelSmall?.copyWith(
                          color: cs.slate500,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                AppSpacing.vGap8,
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: xpProgress,
                    minHeight: 6,
                    backgroundColor: cs.primaryContainer,
                    valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
