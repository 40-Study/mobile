import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Tóm tắt hôm nay: số ca học + bài cần làm.
/// [inline] = 1 dòng chữ mờ (Home mới), mặc định = 2 pill.
class TodaySummary extends StatelessWidget {
  const TodaySummary({
    super.key,
    required this.scheduleCount,
    required this.assignmentCount,
    this.inline = false,
  });

  final bool inline;

  final int scheduleCount;
  final int assignmentCount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    if (inline) {
      return Text(
        '${l10n.studentHomeTodaySessions(scheduleCount)}'
        ' · ${l10n.studentHomeTodayAssignments(assignmentCount)}',
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
      );
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        _PillBadge(
          icon: Icons.calendar_month_rounded,
          iconColor: cs.primary,
          bgColor: cs.primaryContainer,
          textColor: cs.onPrimaryContainer,
          label: l10n.studentHomeTodaySessions(scheduleCount),
        ),
        _PillBadge(
          icon: Icons.assignment_outlined,
          iconColor: cs.tertiary,
          bgColor: cs.tertiaryContainer,
          textColor: cs.onTertiaryContainer,
          label: l10n.studentHomeTodayAssignments(assignmentCount),
        ),
      ],
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.textColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color textColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: tt.labelMedium?.copyWith(color: textColor, height: 1.1),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
