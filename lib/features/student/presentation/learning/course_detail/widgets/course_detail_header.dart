import 'package:flutter/material.dart';
import 'package:study/features/student/presentation/report/report_sheet.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// AppBar trơn của màn chi tiết khoá: ← · lưu · chia sẻ · giỏ · ⋯.
class CourseDetailHeader extends StatelessWidget {
  const CourseDetailHeader({
    super.key,
    required this.isBookmarked,
    this.isBookmarkKnown = true,
    required this.onBack,
    required this.onBookmark,
    required this.onShare,
    this.cart,
    this.reportCourseId,
  });

  final bool isBookmarked;
  final bool isBookmarkKnown;
  final VoidCallback onBack;
  final VoidCallback? onBookmark;
  final VoidCallback onShare;

  /// Nút giỏ hàng có badge; null khi không phải học viên
  final Widget? cart;

  /// Có id → menu ⋯ có mục Báo cáo
  final String? reportCourseId;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      height: kToolbarHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBack,
            ),
            const Spacer(),
            IconButton(
              key: const Key('course_detail_header_bookmark'),
              tooltip: !isBookmarkKnown
                  ? null
                  : isBookmarked
                  ? l10n.studentCourseUnsaveTooltip
                  : l10n.studentCourseSaveTooltip,
              onPressed: onBookmark,
              icon: Icon(
                !isBookmarkKnown
                    ? Icons.help_outline
                    : isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_outline_rounded,
                color: isBookmarked ? cs.primary : cs.onSurfaceVariant,
              ),
            ),
            IconButton(
              key: const Key('course_detail_header_share'),
              tooltip: l10n.share,
              icon: Icon(Icons.ios_share_rounded, color: cs.onSurfaceVariant),
              onPressed: onShare,
            ),
            ?cart,
            if (reportCourseId case final id?)
              ReportMenuButton(type: ReportTargetType.course, id: id),
          ],
        ),
      ),
    );
  }
}
