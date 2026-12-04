import 'package:flutter/material.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/app_list_row.dart';

class CourseManagementActions extends StatelessWidget {
  const CourseManagementActions({
    super.key,
    required this.onEnrollments,
    this.onReviews,
    this.onDiscussions,
  });
  final VoidCallback onEnrollments;
  final VoidCallback? onReviews;
  final VoidCallback? onDiscussions;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: teacherDivided(context, [
        if (onDiscussions != null)
          AppListRow(
            title: l10n.teacherAdvancedDiscussionsTitle,
            onTap: onDiscussions,
          ),
        if (onReviews != null)
          AppListRow(title: l10n.teacherCourseReviews, onTap: onReviews),
        // Sửa thông tin/giá chỉ trên web (mobile chỉ xem khoá)
        AppListRow(
          title: l10n.teacherCourseEnrolledTitle,
          onTap: onEnrollments,
        ),
      ]),
    );
  }
}
