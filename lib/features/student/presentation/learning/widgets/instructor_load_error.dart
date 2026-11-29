import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'instructor_format.dart';

/// Lỗi tải hồ sơ giảng viên + nút thử lại.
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
    final l10n = AppLocalizations.of(context)!;
    final f = failure;
    return Padding(
      padding: AppSpacing.paddingScreenAll,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: Theme.of(context).colorScheme.error,
          ),
          AppSpacing.vGap12,
          Text(l10n.studentInstructorLoadFailed, textAlign: TextAlign.center),
          if (f != null) ...[
            AppSpacing.vGap8,
            Text(
              InstructorFormat.failure(l10n, f),
              textAlign: TextAlign.center,
            ),
          ],
          AppSpacing.vGap16,
          FilledButton(
            key: const Key('instructor_retry'),
            onPressed: onRetry,
            child: Text(l10n.tryAgainButton),
          ),
        ],
      ),
    );
  }
}
