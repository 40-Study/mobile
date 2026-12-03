import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/l10n/app_localizations.dart';
import '../widgets/teacher_ui.dart';

class CourseStatusBadge extends StatelessWidget {
  const CourseStatusBadge({super.key, required this.status});
  final String status;
  @override
  Widget build(BuildContext context) => TeacherStatus(
    teacherCourseStatus(status, l10n: AppLocalizations.of(context)),
    tone: switch (status) {
      'published' => TeacherTone.success,
      'rejected' => TeacherTone.danger,
      'pending_review' => TeacherTone.warning,
      _ => TeacherTone.neutral,
    },
  );
}
