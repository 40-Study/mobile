import 'package:flutter/material.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/features/student/presentation/home/widgets/home_status_chip.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mục tiêu hôm nay dạng dòng phẳng (đọc DailyGoalsStorage như thẻ cũ).
class HomeGoalRows extends StatelessWidget {
  const HomeGoalRows({super.key, this.onTap, this.maxRows = 3});

  final VoidCallback? onTap;
  final int maxRows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final success = context.tokens.success;
    final goals = DailyGoalsStorage.instance.getGoals(DateTime.now());

    if (goals.isEmpty) {
      return AppListRow(
        padding: AppSpacing.paddingVerticalMd,
        onTap: onTap,
        leading: const AppIconBadge(Icons.flag_rounded),
        title: l10n.studentHomeGoalsSetTitle,
        subtitle: l10n.studentHomeGoalsSetSubtitle,
        trailing: HomeStatusChip(label: '+ ${l10n.add}', color: cs.primary),
      );
    }

    final done = goals.where((g) => g.isCompleted).length;
    final shown = goals.take(maxRows).toList();
    return Material(
      type: MaterialType.transparency,
      child: AppRowGroup(
        surface: false,
        indent: 0,
        children: [
          for (final goal in shown)
            AppListRow(
              padding: AppSpacing.paddingVerticalSm,
              onTap: onTap,
              leading: AppIconBadge(
                goal.isCompleted
                    ? Icons.check_rounded
                    : Icons.track_changes_rounded,
                size: AppIconSize.avatar - AppSpacing.sm,
                color: goal.isCompleted ? success : cs.onPrimaryContainer,
                background: goal.isCompleted
                    ? success.withValues(alpha: 0.12)
                    : cs.primaryContainer,
              ),
              title: goal.title,
              showChevron: false,
            ),
          // Tóm tắt tiến độ + lối vào màn mục tiêu
          AppListRow(
            padding: AppSpacing.paddingVerticalSm,
            onTap: onTap,
            title: done == goals.length
                ? l10n.studentHomeGoalsAllDone
                : l10n.studentHomeGoalsRemaining(goals.length - done),
            trailing: HomeStatusChip(
              label: '$done/${goals.length}',
              color: done == goals.length ? success : cs.primary,
            ),
          ),
        ],
      ),
    );
  }
}
