import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'learning_list_parts.dart';

/// Dải 3 lối tắt đầu tab Học tập.
class LearningShortcutStrip extends StatelessWidget {
  const LearningShortcutStrip({
    super.key,
    required this.onExplore,
    required this.onBookmarks,
    required this.onSearch,
  });

  final VoidCallback onExplore;
  final VoidCallback onBookmarks;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _ShortcutTile(
            key: const Key('learning_shortcut_explore'),
            icon: Icons.grid_view_rounded,
            label: l10n.studentLearningShortcutExplore,
            onTap: onExplore,
          ),
        ),
        AppSpacing.hGap8,
        Expanded(
          child: _ShortcutTile(
            key: const Key('learning_shortcut_bookmarks'),
            icon: Icons.bookmark_outline_rounded,
            label: l10n.drawerBookmarks,
            onTap: onBookmarks,
          ),
        ),
        AppSpacing.hGap8,
        Expanded(
          child: _ShortcutTile(
            key: const Key('learning_shortcut_search'),
            icon: Icons.search_rounded,
            label: l10n.studentLearningShortcutSearch,
            onTap: onSearch,
          ),
        ),
      ],
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppRadius.md + 2);
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: label,
      child: Material(
        color: cs.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: cs.outlineVariant, width: 1.5),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs + 2,
              vertical: AppSpacing.sm + 2,
            ),
            child: Column(
              children: [
                AppIconBadge(icon, size: 36),
                AppSpacing.vGap4,
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.labelMedium?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Thẻ duy nhất "Gần đây": khoá đang học dở gần nhất + nút Tiếp tục học.
class LearningRecentCard extends StatelessWidget {
  const LearningRecentCard({
    super.key,
    required this.enrollment,
    required this.onContinue,
  });

  final EnrollmentModel enrollment;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final course = enrollment.course;
    final percent = enrollment.progressPercentage;
    final radius = BorderRadius.circular(AppRadius.lg);

    return Material(
      color: cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: cs.outlineVariant, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                LearningThumb(url: course?.thumbnailUrl, size: 56),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course?.title ?? l10n.course,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.studentW1ContinueLessonMeta(
                          enrollment.completedLessons + 1,
                          course?.totalDurationMins ?? 0,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      AppSpacing.vGap8,
                      LearningProgressLine(
                        percent: percent,
                        label: '${percent.toStringAsFixed(0)}%',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.vGap12,
            AppButton(
              label: l10n.continueLearning,
              icon: Icons.play_arrow_rounded,
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}

/// Dòng phẳng khoá của tôi: ảnh, tên, giảng viên, tiến độ.
class LearningCourseRow extends StatelessWidget {
  const LearningCourseRow({
    super.key,
    required this.enrollment,
    required this.onTap,
  });

  final EnrollmentModel enrollment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final course = enrollment.course;
    final percent = enrollment.progressPercentage;
    final done = percent >= 100;
    final label = done
        ? l10n.studentCourseHeroCompleted
        : percent <= 0
        ? l10n.studentCourseHeroNotStarted
        : '${percent.toStringAsFixed(0)}%';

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
                    course?.instructorName ??
                        l10n.studentInstructorFallbackName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  AppSpacing.vGap4,
                  LearningProgressLine(
                    percent: percent,
                    label: label,
                    done: done,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ô gợi ý cuộn ngang: ảnh, tên, giá/miễn phí.
class LearningRecommendationTile extends StatelessWidget {
  const LearningRecommendationTile({
    super.key,
    required this.course,
    required this.onTap,
  });

  final CourseModel course;
  final VoidCallback onTap;

  static const double width = 136;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final meta = course.isFree
        ? l10n.studentInstructorFree
        : course.price > 0
        ? '${course.price.toStringAsFixed(0)}đ'
        : null;

    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: course.thumbnailUrl != null
                    ? Image.network(
                        course.thumbnailUrl!,
                        fit: BoxFit.cover,
                        cacheWidth: 300,
                        errorBuilder: (_, _, _) => _placeholder(cs),
                      )
                    : _placeholder(cs),
              ),
            ),
            AppSpacing.vGap4,
            Text(
              course.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (meta != null)
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.bodySmall?.copyWith(
                  color: course.isFree
                      ? context.tokens.success
                      : cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(ColorScheme cs) => ColoredBox(
    color: cs.primaryContainer,
    child: Center(
      child: Icon(Icons.auto_stories_outlined, color: cs.onPrimaryContainer),
    ),
  );
}
