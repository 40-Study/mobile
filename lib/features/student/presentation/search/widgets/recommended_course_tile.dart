import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/data/models/recommended_course_item.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class RecommendedCourseTile extends StatelessWidget {
  const RecommendedCourseTile({super.key, required this.item});

  final RecommendedCourseItem item;

  void _onTap(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              diContainer<CourseDetailBloc>()
                ..add(CourseDetailStarted(item.course.id, isEnrollment: false)),
          child: const CourseDetailScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final course = item.course;
    final hasImage =
        course.thumbnailUrl != null && course.thumbnailUrl!.trim().isNotEmpty;
    final (reasonIcon, reasonColor) = _resolveReasonStyle(
      item.matchType,
      cs,
      context.tokens,
    );
    final meta = [
      if (course.instructorName?.isNotEmpty ?? false) course.instructorName!,
      if (course.totalLessons > 0)
        l10n.studentSearchLessons(course.totalLessons),
    ].join(' · ');

    return RepaintBoundary(
      child: InkWell(
        onTap: () => _onTap(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: hasImage
                      ? CachedNetworkImage(
                          imageUrl: course.thumbnailUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, _) => _buildFallbackThumbnail(cs),
                          errorWidget: (_, _, _) => _buildFallbackThumbnail(cs),
                        )
                      : _buildFallbackThumbnail(cs),
                ),
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: tt.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.vGap4,
                    Row(
                      children: [
                        if (course.averageRating > 0) ...[
                          Icon(
                            Icons.star_rounded,
                            size: AppIconSize.xs,
                            color: context.tokens.streak,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            course.averageRating.toStringAsFixed(1),
                            style: tt.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (meta.isNotEmpty)
                            Text(
                              ' · ',
                              style: tt.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                        ],
                        Expanded(
                          child: Text(
                            meta,
                            style: tt.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.vGap4,
                    // Nhãn lý do gợi ý
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: reasonColor.withValues(alpha: 0.12),
                        borderRadius: AppRadius.borderFull,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(reasonIcon, size: 12, color: reasonColor),
                            AppSpacing.hGap4,
                            Flexible(
                              child: Text(
                                switch (item.matchType) {
                                  RecommendationMatchType.searchHistory =>
                                    l10n.studentSearchHistoryReason,
                                  RecommendationMatchType.learningTrack =>
                                    l10n.studentSearchLearningReason,
                                  RecommendationMatchType.topRated =>
                                    l10n.studentSearchRatingReason(
                                      course.averageRating.toStringAsFixed(1),
                                    ),
                                  RecommendationMatchType.trending =>
                                    l10n.studentSearchDiscoverReason,
                                },
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.labelSmall?.copyWith(
                                  color: reasonColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.hGap8,
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackThumbnail(ColorScheme cs) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(Icons.school_rounded, color: cs.primary, size: 24),
    );
  }

  (IconData, Color) _resolveReasonStyle(
    RecommendationMatchType type,
    ColorScheme cs,
    AppTokens tokens,
  ) {
    return switch (type) {
      RecommendationMatchType.learningTrack => (
        Icons.auto_stories_rounded,
        cs.primary,
      ),
      RecommendationMatchType.searchHistory => (
        Icons.manage_search_rounded,
        cs.tertiary,
      ),
      RecommendationMatchType.topRated => (
        Icons.workspace_premium_rounded,
        tokens.medalGoldDeep,
      ),
      RecommendationMatchType.trending => (
        Icons.local_fire_department_rounded,
        tokens.streak,
      ),
    };
  }
}
