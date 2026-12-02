import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/app_list_row.dart';
import '../../widgets/teacher_ui.dart';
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
    final price = num.tryParse('${course['price']}');
    final reason = '${course['rejection_reason'] ?? ''}'.trim();
    return Column(
      children: [
        AppListRow(
          title: '${course['title'] ?? l10n.course}',
          subtitle: reason.isNotEmpty
              ? reason
              : [
                  if (price != null)
                    teacherMaskMoney(
                      '${NumberFormat.decimalPattern('vi').format(price)} ₫',
                      hidden: moneyHidden,
                    ),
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
