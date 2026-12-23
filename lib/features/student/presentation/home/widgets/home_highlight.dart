import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Dòng báo lỗi tải buổi live (không in chi tiết kỹ thuật) + Thử lại.
class HomeLiveErrorLine extends StatelessWidget {
  const HomeLiveErrorLine({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(Icons.sensors_off_rounded, size: AppIconSize.sm, color: cs.error),
        AppSpacing.hGap8,
        Expanded(
          child: Text(
            l10n.studentLiveSessionsError,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: cs.error),
          ),
        ),
        TextButton(onPressed: onRetry, child: Text(l10n.tryAgainButton)),
      ],
    );
  }
}
