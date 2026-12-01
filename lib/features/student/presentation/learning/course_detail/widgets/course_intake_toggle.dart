import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Nút bật/tắt "Nhận thông báo khai giảng", đặt trong thẻ giá (nền primary).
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
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final labelStyle = tt.bodyMedium?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w600,
    );

    if (hasLoadError) {
      return TextButton.icon(
        key: const Key('course_intake_retry'),
        onPressed: onRetry,
        style: TextButton.styleFrom(foregroundColor: Colors.white),
        icon: const Icon(Icons.refresh_rounded, size: AppIconSize.md),
        label: Text(
          '${l10n.courseIntakeLoadFailed} · ${l10n.tryAgainButton}',
          style: tt.bodySmall?.copyWith(color: Colors.white),
        ),
      );
    }

    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: MergeSemantics(
        child: ListTileTheme.merge(
          dense: true,
          child: SwitchListTile(
            key: const Key('course_intake_switch'),
            value: subscribed,
            onChanged: isBusy ? null : (_) => onToggle(),
            secondary: Icon(
              subscribed
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
              color: Colors.white,
            ),
            title: Text(l10n.courseIntakeNotifyTitle, style: labelStyle),
            // Nền thẻ luôn là gradient primary (cả dark mode) → dùng trắng
            // thay vì cs.primary để thumb không chìm trên track sáng
            activeThumbColor: Colors.white,
            activeTrackColor: Colors.white.withValues(alpha: 0.45),
            inactiveThumbColor: Colors.white70,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
            trackOutlineColor: const WidgetStatePropertyAll(Colors.white54),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        ),
      ),
    );
  }
}
