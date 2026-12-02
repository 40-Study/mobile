import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'instructor_format.dart';
import 'learning_list_parts.dart';

/// Dòng phẳng khoá của giảng viên; có phí chỉ hiện giá (mua trên web).
///
/// [compact] = chỉ số bài • thời lượng (dùng trong hồ sơ giảng viên).
class InstructorCourseListTile extends StatelessWidget {
  const InstructorCourseListTile({
    super.key,
    required this.course,
    this.onTap,
    this.compact = false,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.sm + 2,
    ),
  });

  final PublicTeacherCourse course;
  final VoidCallback? onTap;
  final bool compact;
  final EdgeInsetsGeometry padding;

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
      if (!compact) l10n.studentInstructorStudentCount(course.totalStudents),
    ].join(' • ');
    final ratingText =
        '${InstructorFormat.rating(l10n, course.averageRating)} '
        '${l10n.studentInstructorReviewCount(course.totalReviews)}';
    final price = InstructorFormat.price(l10n, course);
    final isFree = price == l10n.studentInstructorFree;
    final metaStyle = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            LearningThumb(
              url: course.thumbnailUrl,
              icon: Icons.play_circle_outline,
            ),
            AppSpacing.hGap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(meta, style: metaStyle),
                  if (!compact &&
                      (course.totalReviews > 0 || level != null)) ...[
                    AppSpacing.vGap4,
                    // Wrap để xuống dòng khi text scale lớn
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Chưa có review thì không hiện sao 0.0
                        if (course.totalReviews > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: AppIconSize.sm,
                                color: context.tokens.streak,
                              ),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(ratingText, style: metaStyle),
                              ),
                            ],
                          ),
                        if (level != null) LearningTag(label: level),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            AppSpacing.hGap8,
            // Giá giới hạn ~30% chiều ngang, chữ lớn thì thu nhỏ
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.3,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: isFree
                    ? LearningTag(label: price, tone: LearningTagTone.success)
                    : Text(
                        price,
                        maxLines: 1,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
