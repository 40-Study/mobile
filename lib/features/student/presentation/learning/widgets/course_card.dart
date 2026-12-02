import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_list_parts.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Dòng phẳng khoá đã ghi danh: ảnh, tên, giảng viên · số bài, tiến độ.
class CourseCard extends StatelessWidget {
  const CourseCard({super.key, required this.enrollment, this.onTap});

  final EnrollmentModel enrollment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final course = enrollment.course;
    final percent = enrollment.progressPercentage;
    final isCompleted = percent >= 100;
    final subtitle = [
      course?.instructorName ?? l10n.studentInstructorFallbackName,
      l10n.studentLessonsProgressShort(
        enrollment.completedLessons,
        enrollment.totalLessons,
      ),
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm + 2,
        ),
        child: Row(
          children: [
            LearningThumb(url: course?.thumbnailUrl),
            AppSpacing.hGap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course?.title ?? l10n.course,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.xs + 1),
                  if (isCompleted)
                    LearningTag(
                      label: l10n.lessonCompleted,
                      tone: LearningTagTone.success,
                    )
                  else
                    LearningProgressLine(
                      percent: percent,
                      label: '${percent.toStringAsFixed(0)}%',
                    ),
                ],
              ),
            ),
            AppSpacing.hGap8,
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
