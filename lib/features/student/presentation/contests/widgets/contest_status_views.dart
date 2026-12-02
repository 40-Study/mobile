import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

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
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.paddingXl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ContestStateIcon(
              icon: Icons.error_outline_rounded,
              background: cs.errorContainer,
              color: cs.onErrorContainer,
            ),
            AppSpacing.vGap16,
            Text(title, textAlign: TextAlign.center, style: tt.titleLarge),
            if (f != null) ...[
              AppSpacing.vGap8,
              Text(
                ContestFormat.failure(l10n, f),
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
            if (canRetry) ...[
              AppSpacing.vGap24,
              AppButton(
                key: const Key('contest_retry'),
                label: l10n.tryAgainButton,
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
                expand: false,
                variant: AppButtonVariant.secondary,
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
    final tt = Theme.of(context).textTheme;
    final lines = message.split('\n\n');
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.paddingXl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ContestStateIcon(
              icon: icon,
              background: cs.primaryContainer,
              color: cs.onPrimaryContainer,
            ),
            AppSpacing.vGap16,
            // Dòng đầu là tiêu đề, phần sau là mô tả
            Text(
              lines.first,
              textAlign: TextAlign.center,
              style: tt.titleLarge,
            ),
            for (final line in lines.skip(1)) ...[
              AppSpacing.vGap8,
              Text(
                line,
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
            if (action != null) ...[AppSpacing.vGap24, action!],
          ],
        ),
      ),
    );
  }
}

/// Ô icon lớn cho trạng thái trống/lỗi.
class ContestStateIcon extends StatelessWidget {
  const ContestStateIcon({
    super.key,
    required this.icon,
    required this.background,
    required this.color,
  });

  final IconData icon;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Icon(icon, size: 36, color: color),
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
        color: highlight
            ? context.tokens.successContainer
            : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: highlight
              ? context.tokens.onSuccessContainer
              : cs.onSurfaceVariant,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
