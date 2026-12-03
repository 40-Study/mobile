import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/app_list_row.dart';
import '../course_status_badge.dart';

class TeacherCourseCard extends StatelessWidget {
  const TeacherCourseCard({
    super.key,
    required this.course,
    required this.onTap,
    this.moneyHidden = true,
  });
  final Map<String, dynamic> course;
  final VoidCallback onTap;
  final bool moneyHidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final price = teacherCoursePriceLabel(
      course,
      hidden: moneyHidden,
      l10n: l10n,
    );
    final reason = '${course['rejection_reason'] ?? ''}'.trim();
    return Column(
      children: [
        AppListRow(
          title: '${course['title'] ?? l10n.course}',
          subtitle: reason.isNotEmpty
              ? reason
              : [
                  ?price,
                  if (course['total_students'] != null)
                    l10n.teacherCourseStudentCount(
                      int.tryParse('${course['total_students']}') ?? 0,
                    )
                  else if (course['total_lessons'] != null)
                    l10n.teacherCourseLessonCount(
                      int.tryParse('${course['total_lessons']}') ?? 0,
                    ),
                ].join(' · '),
          trailing: SizedBox(
            width: 100,
            child: CourseStatusBadge(status: '${course['status'] ?? ''}'),
          ),
          onTap: onTap,
        ),
        const Divider(height: 1),
      ],
    );
  }
}
