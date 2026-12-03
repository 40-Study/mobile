import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/badge_model.dart';
import 'package:study/features/student/presentation/achievement/all_achievements_screen.dart';
import 'package:study/features/student/presentation/achievement/widgets/badge_item.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'tone_chip.dart';

class RecentBadges extends StatelessWidget {
  const RecentBadges({super.key, required this.badges});

  final List<BadgeModel> badges;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shown = badges.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionTitle(
          l10n.recentBadges,
          actionLabel: l10n.viewAll,
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => AllAchievementsScreen(badges: badges),
            ),
          ),
        ),
        AppSpacing.vGap4,
        if (badges.isEmpty)
          AppListRow(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            leading: const ToneIcon(
              Icons.military_tech_rounded,
              tone: AchTone.warning,
            ),
            title: l10n.studentW2RecentBadgesEmptyTitle,
            subtitle: l10n.studentW2RecentBadgesEmptyHint,
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: i < shown.length
                      ? BadgeItem(badge: shown[i], isNew: i == 0, colorIndex: i)
                      : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }
}
