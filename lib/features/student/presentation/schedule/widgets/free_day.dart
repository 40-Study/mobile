import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Ngày không có ca học: trạng thái trống phẳng, không khung thẻ.
class FreeDay extends StatelessWidget {
  const FreeDay({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconBadge(
            Icons.event_available_rounded,
            size: AppSpacing.xxxl,
            color: tokens.onSuccessContainer,
            background: tokens.successContainer,
          ),
          AppSpacing.vGap12,
          Text(
            l10n.studentScheduleFreeDayTitle,
            style: tt.titleSmall,
            textAlign: TextAlign.center,
          ),
          AppSpacing.vGap4,
          Text(
            l10n.studentScheduleFreeDaySubtitle,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
