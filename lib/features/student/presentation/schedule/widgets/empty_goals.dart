import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Chưa có mục tiêu cho ngày: trạng thái trống phẳng + nút thêm.
class EmptyGoals extends StatelessWidget {
  const EmptyGoals({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIconBadge(
            Icons.track_changes_rounded,
            size: AppSpacing.xxxl,
          ),
          AppSpacing.vGap12,
          Text(
            l10n.studentGoalsEmptyDayTitle,
            style: tt.titleSmall,
            textAlign: TextAlign.center,
          ),
          AppSpacing.vGap4,
          Text(
            l10n.studentGoalsEmptyDaySubtitle,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          AppSpacing.vGap16,
          AppButton(
            label: l10n.studentGoalsAddFirst,
            icon: Icons.add_rounded,
            variant: AppButtonVariant.secondary,
            expand: false,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}
