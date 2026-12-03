import 'package:flutter/material.dart';
import 'package:study/features/student/presentation/contests/open_contests.dart';
import 'package:study/features/student/presentation/leaderboard/open_leaderboard.dart';
import 'package:study/features/student/presentation/wallet/open_wallet.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'tone_chip.dart';

/// Dải lối tắt "Thi đua & Ví": mở đúng màn như drawer của shell.
/// Không hiện số liệu vì tab Thành tích không có dữ liệu đó.
class AchievementShortcuts extends StatelessWidget {
  const AchievementShortcuts({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = [
      (
        Icons.leaderboard_rounded,
        AchTone.primary,
        l10n.studentLeaderboardTitle,
        openLeaderboard,
      ),
      (
        Icons.emoji_events_rounded,
        AchTone.warning,
        l10n.studentContestsTitle,
        openContests,
      ),
      (
        Icons.toll_rounded,
        AchTone.warning,
        l10n.studentAchievementShortcutCoins,
        openCoins,
      ),
      (
        Icons.local_offer_rounded,
        AchTone.success,
        l10n.studentAchievementShortcutVouchers,
        openMyVouchers,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionTitle(l10n.studentAchievementCompeteWalletTitle),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (icon, tone, label, open) in items)
              Expanded(
                child: _ShortcutTile(
                  icon: icon,
                  tone: tone,
                  label: label,
                  onTap: () => open(context),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.icon,
    required this.tone,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final AchTone tone;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderMd,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.xs,
              horizontal: AppSpacing.xs / 2,
            ),
            child: Column(
              children: [
                ToneIcon(icon, tone: tone, size: AppIconSize.hero - 2),
                AppSpacing.vGap4,
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
