import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Dải thông báo Cột mốc Học vụ & Trạng thái Mở khóa (Milestone Unlock Strip)
/// Thiết kế phẳng, tối giản học thuật, không dùng Card lơ lửng
class MilestoneUnlockStrip extends StatelessWidget {
  const MilestoneUnlockStrip({
    super.key,
    required this.isPassed,
    this.nextLessonTitle,
    this.remainingAttempts = 2,
  });

  final bool isPassed;
  final String? nextLessonTitle;
  final int remainingAttempts;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final Color stripBg;
    final Color stripBorder;
    final Color iconColor;
    final IconData icon;
    final String headline;
    final String subtitle;

    if (isPassed) {
      stripBg = context.learningPalette.successSurfaceSoft; // Soft Emerald Mint
      stripBorder = context.learningPalette.successBright.withValues(
        alpha: 0.3,
      );
      iconColor = context.learningPalette.success;
      icon = Icons.lock_open_rounded;
      headline = AppLocalizations.of(context)!.studentQuizNextUnlocked;
      subtitle = nextLessonTitle != null && nextLessonTitle!.isNotEmpty
          ? nextLessonTitle!
          : AppLocalizations.of(context)!.studentQuizNextUnlockedDesc;
    } else {
      stripBg = context.learningPalette.warningSurfaceSoft; // Soft Amber
      stripBorder = context.learningPalette.warningBright.withValues(
        alpha: 0.3,
      );
      iconColor = context.learningPalette.warning;
      icon = Icons.lock_clock_rounded;
      headline = AppLocalizations.of(context)!.studentQuizNextLocked;
      subtitle = AppLocalizations.of(
        context,
      )!.studentQuizNextLockedDesc(remainingAttempts);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: stripBg,
        borderRadius: BorderRadius.circular(6), // Bo góc 6px sắc sảo
        border: Border.all(color: stripBorder, width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  headline,
                  style: tt.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: iconColor,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: tt.labelMedium?.copyWith(
                    color: cs.slate800,
                    height: 1.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
