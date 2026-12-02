import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/student_stats_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'academic_level_roadmap.dart';
import 'tone_chip.dart';

/// Thẻ cấp độ gọn cho tab Thành tích: chip cấp, danh hiệu, thanh đoạn 9 cấp,
/// tiến độ lên cấp kế. Số liệu lấy thẳng từ backend (không tự suy XP).
class AchievementLevelCard extends StatelessWidget {
  const AchievementLevelCard({
    super.key,
    required this.stats,
    required this.earnedBadgesCount,
  });

  final StudentStatsModel stats;
  final int earnedBadgesCount;

  static const _segments = 9;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final p = LevelProgressData.fromStats(stats);
    final level = p.currentLevel;
    final done = p.progressPercent >= 100;

    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ToneChip(
                label: l10n.studentAchievementLevelBadge(level),
                tone: AchTone.primary,
              ),
              Text(
                l10n.studentW2LevelRoadmapTitle,
                style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
          AppSpacing.vGap8,
          Text(
            LevelProgressData.resolveAcademicTitle(l10n, level),
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          Text(
            '${LevelProgressData.resolveShortTitle(l10n, level)} · '
            '${l10n.studentAchievementBadgeCount(earnedBadgesCount)}',
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          AppSpacing.vGap12,
          // Thanh đoạn: mỗi đoạn 1 cấp (1..9)
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 1; i <= _segments; i++) ...[
                  if (i > 1) const SizedBox(width: AppSpacing.xs / 2),
                  Expanded(
                    child: Container(
                      height: AppSpacing.sm - 2,
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.borderFull,
                        color: i < level
                            ? cs.primary
                            : i == level
                            ? cs.primary.withValues(alpha: 0.45)
                            : cs.surfaceContainerHighest,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          AppSpacing.vGap4,
          DefaultTextStyle.merge(
            style: tt.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    level > 1
                        ? LevelProgressData.resolveShortTitle(l10n, level - 1)
                        : '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  child: Text(
                    LevelProgressData.resolveShortTitle(l10n, level),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: cs.primary),
                  ),
                ),
                Expanded(
                  child: Text(
                    LevelProgressData.resolveShortTitle(l10n, level + 1),
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.vGap12,
          Row(
            children: [
              Flexible(
                child: Text(
                  l10n.studentAchievementLevelProgressTo(level + 1),
                  style: tt.labelMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppSpacing.hGap8,
              Expanded(
                child: AppProgressBar(
                  value: p.progressRatio,
                  height: 8,
                  color: cs.primary,
                ),
              ),
              AppSpacing.hGap8,
              Text(
                '${p.progressPercent}%',
                style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          AppSpacing.vGap4,
          Text(
            done
                ? l10n.studentAchievementLevelProgressComplete
                : l10n.studentAchievementLevelProgressHint(
                    p.progressPercent,
                    level,
                  ),
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
