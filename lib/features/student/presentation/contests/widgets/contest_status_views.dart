import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'contest_format.dart';

/// Lỗi tải + nút thử lại (ẩn nút với lỗi "không có dữ liệu").
class ContestErrorView extends StatelessWidget {
  const ContestErrorView({
    super.key,
    required this.title,
    required this.failure,
    this.onRetry,
  });

  final String title;
  final Failure? failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final f = failure;
    final canRetry =
        onRetry != null && (f == null || !ContestFormat.isTerminal(f));
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.paddingXl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            AppSpacing.vGap12,
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (f != null) ...[
              AppSpacing.vGap8,
              Text(ContestFormat.failure(l10n, f), textAlign: TextAlign.center),
            ],
            if (canRetry) ...[
              AppSpacing.vGap16,
              FilledButton(
                key: const Key('contest_retry'),
                onPressed: onRetry,
                child: Text(l10n.tryAgainButton),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lỗi refresh khi vẫn còn dữ liệu cũ: dải báo lỗi nhỏ, không thay nội dung.
class ContestInlineError extends StatelessWidget {
  const ContestInlineError({super.key, required this.failure, this.onRetry});

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final canRetry = onRetry != null && !ContestFormat.isTerminal(failure);
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('contest_inline_error'),
        width: double.infinity,
        color: cs.errorContainer,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: cs.onErrorContainer),
            AppSpacing.hGap8,
            Expanded(
              child: Text(
                ContestFormat.failure(l10n, failure),
                style: TextStyle(color: cs.onErrorContainer),
              ),
            ),
            if (canRetry)
              TextButton(onPressed: onRetry, child: Text(l10n.tryAgainButton)),
          ],
        ),
      ),
    );
  }
}

class ContestMessageView extends StatelessWidget {
  const ContestMessageView({
    super.key,
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.paddingXl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: cs.onSurfaceVariant),
            AppSpacing.vGap12,
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[AppSpacing.vGap16, action!],
          ],
        ),
      ),
    );
  }
}

/// Chip nhỏ cho phase/loại.
class ContestChip extends StatelessWidget {
  const ContestChip({super.key, required this.label, this.highlight = false});

  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: highlight ? cs.primaryContainer : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: highlight ? cs.onPrimaryContainer : cs.onSurfaceVariant,
        ),
      ),
    );
  }
}
