import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'tone_chip.dart';

/// Hero Banner cho màn hình Tất cả Huy hiệu (AllAchievementsScreen)
/// Thiết kế phẳng, mang phong cách công nghệ học thuật tinh tế, hiện đại,
/// hỗ trợ toàn diện cả Light Mode và Dark Mode.
class AchievementsHeroBanner extends StatelessWidget {
  const AchievementsHeroBanner({
    super.key,
    required this.earnedCount,
    required this.totalBadges,
    this.learningCount,
    this.habitCount,
    this.achievementCount,
  });

  final int earnedCount;
  final int totalBadges;
  final int? learningCount;
  final int? habitCount;
  final int? achievementCount;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final progressVal = totalBadges > 0
        ? (earnedCount / totalBadges).clamp(0.0, 1.0)
        : 0.0;
    final (tierLabel, tierTone) = _resolveTier(l10n, earnedCount);

    // Đầu màn gọn: tiêu đề + hạng + tiến độ mở khoá + dải số theo danh mục
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.studentW2HallOfFameLabel,
            style: tt.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          AppSpacing.vGap4,
          Text(
            l10n.studentW2HallOfFameTitle,
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          AppSpacing.vGap8,
          ToneChip(label: tierLabel, tone: tierTone),
          AppSpacing.vGap16,
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.sm,
            children: [
              Text(
                l10n.studentW2BadgesUnlocked(earnedCount, totalBadges),
                style: tt.labelMedium,
              ),
              Text(
                l10n.studentW2PercentComplete((progressVal * 100).round()),
                style: tt.labelMedium?.copyWith(
                  color: cs.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          AppSpacing.vGap8,
          AppProgressBar(value: progressVal, height: 8, color: cs.primary),
          if (learningCount != null &&
              habitCount != null &&
              achievementCount != null) ...[
            AppSpacing.vGap16,
            AppStatStrip(
              stats: [
                AppStat(
                  value: '$learningCount',
                  label: l10n.studentW2BadgePillLearning,
                ),
                AppStat(
                  value: '$habitCount',
                  label: l10n.studentW2BadgePillHabit,
                ),
                AppStat(
                  value: '$achievementCount',
                  label: l10n.studentW2BadgePillFeat,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  (String, AchTone) _resolveTier(AppLocalizations l10n, int count) {
    if (count >= 18) return (l10n.studentW2TierPlatinum, AchTone.primary);
    if (count >= 12) return (l10n.studentW2TierGold, AchTone.warning);
    if (count >= 6) return (l10n.studentW2TierSilver, AchTone.neutral);
    return (l10n.studentW2TierBronze, AchTone.warning);
  }
}
