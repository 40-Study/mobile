import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'instructor_format.dart';

/// Lỗi tải hồ sơ giảng viên + nút thử lại (giữ key `instructor_retry`).
class InstructorLoadError extends StatelessWidget {
  const InstructorLoadError({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  final Failure? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final f = failure;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: cs.errorContainer,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Icon(
              Icons.wifi_off_rounded,
              size: 36,
              color: cs.onErrorContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.studentInstructorLoadFailed,
            textAlign: TextAlign.center,
            style: tt.titleLarge,
          ),
          if (f != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              InstructorFormat.failure(l10n, f),
              textAlign: TextAlign.center,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            key: const Key('instructor_retry'),
            label: l10n.tryAgainButton,
            onPressed: onRetry,
            expand: false,
            variant: AppButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}
