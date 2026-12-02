import 'package:flutter/material.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/app_list_row.dart';

class CourseManagementActions extends StatelessWidget {
  const CourseManagementActions({
    super.key,
    required this.writable,
    required this.onEdit,
    required this.onEnrollments,
  });
  final bool writable;
  final VoidCallback onEdit;
  final VoidCallback onEnrollments;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: teacherDivided(context, [
        AppListRow(
          title: l10n.teacherCourseInfoAndPrice,
          onTap: writable ? onEdit : null,
          trailing: writable ? null : const Icon(Icons.lock_outline),
        ),
        AppListRow(
          title: l10n.teacherCourseEnrolledTitle,
          onTap: onEnrollments,
        ),
      ]),
    );
  }
}
