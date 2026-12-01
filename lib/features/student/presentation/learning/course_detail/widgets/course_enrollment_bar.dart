import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';
import 'package:study/l10n/app_localizations.dart';

class CourseEnrollmentBar extends StatelessWidget {
  const CourseEnrollmentBar({
    super.key,
    this.isBookmarked = false,
    this.isBookmarkKnown = true,
    this.isBookmarkUpdating = false,
    this.onBookmark,
  });

  /// Cùng state với nút bookmark ở header (wishlist server)
  final bool isBookmarked;
  final bool isBookmarkKnown;
  final bool isBookmarkUpdating;
  final VoidCallback? onBookmark;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.md,
        AppSpacing.screenPadding,
        AppSpacing.md + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(
          top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.4)),
        ),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.6),
                width: 0.8,
              ),
            ),
            child: IconButton(
              key: const Key('course_enrollment_bar_wishlist'),
              tooltip: !isBookmarkKnown
                  ? null
                  : isBookmarked
                  ? AppLocalizations.of(context)!.studentCourseUnsaveTooltip
                  : AppLocalizations.of(context)!.studentCourseSaveTooltip,
              // Disable khi đang chờ server để chặn bấm lặp
              onPressed: isBookmarkUpdating ? null : onBookmark,
              icon: Icon(
                !isBookmarkKnown
                    ? Icons.help_outline
                    : isBookmarked
                    ? Icons.favorite_rounded
                    : Icons.favorite_outline_rounded,
                color: isBookmarked ? Colors.redAccent : cs.slate600,
              ),
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            // Disable vì backend chưa có API tài liệu khóa học
            child: FilledButton.icon(
              onPressed: null,
              icon: const Icon(Icons.download_rounded, size: 20),
              label: Text(
                AppLocalizations.of(context)!.studentCourseMaterialsUnavailable,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: cs.surfaceContainerHighest,
                disabledForegroundColor: cs.slate500,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
