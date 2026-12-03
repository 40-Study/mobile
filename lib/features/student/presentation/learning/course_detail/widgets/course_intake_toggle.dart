import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Dòng công tắc "Nhận thông báo khai giảng" trên nền màn.
class CourseIntakeToggle extends StatelessWidget {
  const CourseIntakeToggle({
    super.key,
    required this.subscribed,
    required this.isBusy,
    required this.hasLoadError,
    required this.onToggle,
    required this.onRetry,
  });

  final bool subscribed;
  final bool isBusy;
  final bool hasLoadError;
  final VoidCallback onToggle;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    if (hasLoadError) {
      return TextButton.icon(
        key: const Key('course_intake_retry'),
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded, size: AppIconSize.md),
        label: Text('${l10n.courseIntakeLoadFailed} · ${l10n.tryAgainButton}'),
      );
    }

    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: MergeSemantics(
        child: SwitchListTile(
          key: const Key('course_intake_switch'),
          value: subscribed,
          onChanged: isBusy ? null : (_) => onToggle(),
          secondary: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              subscribed
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
              size: 20,
              color: cs.onPrimaryContainer,
            ),
          ),
          title: Text(
            l10n.courseIntakeNotifyTitle,
            style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
    );
  }
}
