import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'instructor_course_card.dart';
import 'instructor_format.dart';

/// Dòng khoá học full-width trong danh sách khoá của giảng viên.
class InstructorCourseListTile extends StatelessWidget {
  const InstructorCourseListTile({super.key, required this.course, this.onTap});

  final PublicTeacherCourse course;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final level = InstructorFormat.level(l10n, course.level);
    final meta = [
      l10n.studentInstructorLessons(course.totalLessons),
      if (course.totalDurationMinutes > 0)
        InstructorFormat.duration(l10n, course.totalDurationMinutes),
      l10n.studentInstructorStudentCount(course.totalStudents),
    ].join(' • ');
    final ratingText =
        '${InstructorFormat.rating(l10n, course.averageRating)} '
        '${l10n.studentInstructorReviewCount(course.totalReviews)}';

    return Material(
      color: cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.45),
              width: 0.8,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InstructorCourseThumbnail(
                url: course.thumbnailUrl,
                width: 96,
                height: 72,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.vGap4,
                    Text(
                      meta,
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.vGap4,
                    // Wrap để xuống dòng khi text scale lớn, tránh overflow
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Chưa có review thì không hiện sao 0.0
                        if (course.totalReviews > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(ratingText, style: tt.labelSmall),
                              ),
                            ],
                          ),
                        if (level != null)
                          Text(
                            level,
                            style: tt.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        Text(
                          InstructorFormat.price(l10n, course),
                          style: tt.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
