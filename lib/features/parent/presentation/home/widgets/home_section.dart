import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Chấm màu + chữ trạng thái (Quá hạn, Chưa xin phép…): 11/800, chấm 8.
class HomeStatusLabel extends StatelessWidget {
  const HomeStatusLabel({
    super.key,
    required this.label,
    required this.color,
    this.dotColor,
  });

  final String label;
  final Color color;

  /// Cam: chấm dùng tokens.warning, chữ dùng tokens.warningText.
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    // Text.rich để xuống dòng được ở chữ lớn, không cần width bounded
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              width: 8,
              height: 8,
              margin: const EdgeInsetsDirectional.only(end: 5),
              decoration: BoxDecoration(
                color: dotColor ?? color,
                shape: BoxShape.circle,
              ),
            ),
          ),
          TextSpan(text: label),
        ],
      ),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

/// Dòng lỗi gọn trong khối, kèm nút Thử lại.
class HomeInlineError extends StatelessWidget {
  const HomeInlineError({
    super.key,
    required this.message,
    required this.onRetry,
    this.padding = EdgeInsets.zero,
  });

  final String message;
  final VoidCallback onRetry;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 18, color: cs.error),
          AppSpacing.hGap8,
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(AppLocalizations.of(context)!.tryAgainButton),
          ),
        ],
      ),
    );
  }
}

/// Dòng skeleton khi khối đang tải.
class HomeSkeletonRow extends StatelessWidget {
  const HomeSkeletonRow({super.key, this.horizontalPadding = 0});

  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: AppSpacing.md,
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSkeleton(width: 200),
          SizedBox(height: AppSpacing.sm),
          AppSkeleton(width: 96, height: 12),
        ],
      ),
    );
  }
}
