import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import '../course_status_badge.dart';

class CourseDetailHeader extends StatelessWidget {
  const CourseDetailHeader({
    super.key,
    required this.course,
    this.moneyHidden = true,
  });
  final Map<String, dynamic> course;
  final bool moneyHidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final price = num.tryParse('${course['price']}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TeacherDetailHeader(
          overline: '${course['category_name'] ?? ''}',
          title: '${course['title'] ?? l10n.course}',
          status: CourseStatusBadge(status: '${course['status'] ?? ''}'),
        ),
        if (course['status'] == 'published')
          TeacherSection(
            children: [
              TeacherInlineStats(
                items: [
                  if (course['total_students'] != null)
                    (
                      '${course['total_students']}',
                      l10n.teacherCourseEnrolledTitle,
                    ),
                  if (course['average_rating'] != null)
                    ('${course['average_rating']} ★', ''),
                  if (price != null && price.isFinite)
                    (
                      teacherMaskMoney(
                        '${NumberFormat.decimalPattern('vi').format(price)} ₫',
                        hidden: moneyHidden,
                      ),
                      '',
                    ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}
