import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Đáy cố định: nút tim (wishlist) + nút chính theo trạng thái khoá.
class CourseEnrollmentBar extends StatelessWidget {
  const CourseEnrollmentBar({
    super.key,
    this.isBookmarked = false,
    this.isBookmarkKnown = true,
    this.isBookmarkUpdating = false,
    this.onBookmark,
    this.action,
    this.leading,
  });

  /// Cùng state với nút bookmark ở header (wishlist server)
  final bool isBookmarked;
  final bool isBookmarkKnown;
  final bool isBookmarkUpdating;
  final VoidCallback? onBookmark;

  /// Nút chính (Học tiếp / Đăng ký / Mua ngay...); null → nút tài liệu bị khoá
  final Widget? action;

  /// Thay nút tim (vd giá + giỏ hàng khi khoá trả phí)
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          if (leading case final lead?)
            lead
          else
            SizedBox.square(
              dimension: 52,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  border: Border.all(color: cs.outline, width: 2),
                ),
                child: IconButton(
                  key: const Key('course_enrollment_bar_wishlist'),
                  tooltip: !isBookmarkKnown
                      ? null
                      : isBookmarked
                      ? l10n.studentCourseUnsaveTooltip
                      : l10n.studentCourseSaveTooltip,
                  // Disable khi đang chờ server để chặn bấm lặp
                  onPressed: isBookmarkUpdating ? null : onBookmark,
                  icon: Icon(
                    !isBookmarkKnown
                        ? Icons.help_outline
                        : isBookmarked
                        ? Icons.favorite_rounded
                        : Icons.favorite_outline_rounded,
                    color: isBookmarked ? cs.error : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          AppSpacing.hGap12,
          Expanded(
            child:
                action ??
                // Disable vì backend chưa có API tài liệu khóa học
                FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: Text(
                    l10n.studentCourseMaterialsUnavailable,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: courseCtaStyle(context),
                ),
          ),
        ],
      ),
    );
  }
}

/// Style nút chính cao 52 như AppButton nhưng giữ FilledButton (test đọc onPressed).
ButtonStyle courseCtaStyle(BuildContext context, {bool secondary = false}) {
  final cs = Theme.of(context).colorScheme;
  final tt = Theme.of(context).textTheme;
  return FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(52),
    backgroundColor: secondary ? cs.surfaceContainerLowest : cs.primary,
    foregroundColor: secondary ? cs.primary : cs.onPrimary,
    disabledBackgroundColor: cs.surfaceContainerHighest,
    disabledForegroundColor: cs.onSurfaceVariant,
    elevation: 0,
    side: secondary ? BorderSide(color: cs.outline, width: 2) : null,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    textStyle: tt.titleMedium,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
    ),
  );
}

/// Giá hiệu lực + giá gốc gạch ngang ở đáy chi tiết khoá.
class CourseBarPrice extends StatelessWidget {
  const CourseBarPrice({super.key, required this.price, this.oldPrice});

  final String price;
  final String? oldPrice;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 120),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (oldPrice case final old?)
              Text(
                old,
                style: tt.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            Text(
              price,
              key: const Key('course_bar_price'),
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nút vuông viền 52dp dùng cho tim / giỏ hàng ở đáy.
class CourseBarIconButton extends StatelessWidget {
  const CourseBarIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.busy = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.button),
          border: Border.all(color: cs.outline, width: 2),
        ),
        child: busy
            ? const Padding(
                padding: EdgeInsets.all(14),
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                tooltip: tooltip,
                onPressed: onPressed,
                icon: Icon(icon, color: cs.primary),
              ),
      ),
    );
  }
}
