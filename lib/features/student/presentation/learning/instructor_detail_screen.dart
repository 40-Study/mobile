import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/features/student/bloc/instructor/instructor_reviews_cubit.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/features/student/data/models/teacher_review.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'instructor_courses_screen.dart';
import 'widgets/instructor_avatar_placeholder.dart';
import 'widgets/instructor_course_card.dart';
import 'widgets/instructor_course_navigation.dart';
import 'widgets/instructor_format.dart';
import 'widgets/instructor_load_error.dart';
import 'widgets/instructor_rating_summary_card.dart';
import 'widgets/instructor_review_item.dart';
import 'widgets/instructor_soft_icon_button.dart';
import 'widgets/instructor_stat_item.dart';
import 'widgets/instructor_vertical_divider.dart';

/// Trang giảng viên công khai, dữ liệu từ `GET /api/teachers/:id/public-profile`.
///
/// [instructorName]/[instructorAvatar] chỉ để hiện tạm khi đang tải.
class InstructorDetailScreen extends StatelessWidget {
  const InstructorDetailScreen({
    super.key,
    required this.instructorId,
    required this.instructorName,
    this.instructorAvatar,
    this.instructorTitle,
  });

  final String instructorId;
  final String instructorName;
  final String? instructorAvatar;

  /// Không còn dùng: chức danh lấy từ `specialization` của hồ sơ. Giữ cho call site cũ.
  final String? instructorTitle;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              diContainer<InstructorProfileCubit>()..load(instructorId),
        ),
        BlocProvider(
          create: (_) =>
              diContainer<InstructorReviewsCubit>()..load(instructorId),
        ),
      ],
      child: _InstructorDetailView(
        fallbackName: instructorName,
        fallbackAvatar: instructorAvatar,
      ),
    );
  }
}

class _InstructorDetailView extends StatelessWidget {
  const _InstructorDetailView({
    required this.fallbackName,
    required this.fallbackAvatar,
  });

  final String fallbackName;
  final String? fallbackAvatar;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  InstructorSoftIconButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Text(
                      l10n.studentInstructorProfileTitle,
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<InstructorProfileCubit, InstructorProfileState>(
                builder: (context, state) {
                  final profile = state.profile;
                  final name = profile?.displayName ?? fallbackName;
                  return ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenPadding,
                          AppSpacing.sm,
                          AppSpacing.screenPadding,
                          AppSpacing.lg,
                        ),
                        child: _Hero(
                          name: name.isEmpty
                              ? l10n.studentInstructorFallbackName
                              : name,
                          // Đã tải xong thì chỉ dùng avatar của hồ sơ (ẩn → null)
                          avatarUrl: profile != null
                              ? profile.avatarUrl
                              : fallbackAvatar,
                          profile: profile,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppRadius.xxl),
                          ),
                          border: Border(
                            top: BorderSide(
                              color: cs.outlineVariant.withValues(alpha: 0.3),
                            ),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenPadding,
                          AppSpacing.xl,
                          AppSpacing.screenPadding,
                          AppSpacing.xl,
                        ),
                        child: _body(context, state),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, InstructorProfileState state) {
    final profile = state.profile;
    if (profile == null) {
      return switch (state.status) {
        InstructorProfileStatus.failure => InstructorLoadError(
          failure: state.failure,
          onRetry: () => context.read<InstructorProfileCubit>().retry(),
        ),
        _ => const Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Center(child: CircularProgressIndicator()),
        ),
      };
    }
    final l10n = AppLocalizations.of(context)!;
    final stats = profile.stats;
    final hidden = profile.profileHidden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hidden) ...[
          _Notice(text: l10n.studentInstructorProfileHidden),
          AppSpacing.vGap24,
        ],
        if (!hidden && stats != null) ...[
          _StatsCard(stats: stats),
          AppSpacing.vGap24,
        ],
        if (!hidden && profile.hasIntro) ...[
          _About(profile: profile),
          AppSpacing.vGap24,
        ],
        _Courses(profile: profile),
        AppSpacing.vGap24,
        const _Reviews(),
        AppSpacing.vGap16,
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.name, required this.avatarUrl, this.profile});

  final String name;
  final String? avatarUrl;
  final PublicTeacherProfile? profile;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final p = profile;
    final visible = p != null && !p.profileHidden;
    final url = avatarUrl;
    final joinedAt = p?.joinedAt;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: cs.primary.withValues(alpha: 0.2),
                  width: 3,
                ),
              ),
              child: ClipOval(
                child: url != null
                    ? CachedNetworkImage(
                        imageUrl: url,
                        fit: BoxFit.cover,
                        memCacheWidth: 200,
                        memCacheHeight: 200,
                        placeholder: (_, _) =>
                            InstructorAvatarPlaceholder(name: name),
                        errorWidget: (_, _, _) =>
                            InstructorAvatarPlaceholder(name: name),
                      )
                    : InstructorAvatarPlaceholder(name: name),
              ),
            ),
            if (visible && p.isVerified)
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: cs.surface, width: 2.5),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: cs.onPrimary,
                    semanticLabel: l10n.studentInstructorVerified,
                  ),
                ),
              ),
          ],
        ),
        AppSpacing.hGap16,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSpacing.vGap4,
              Text(
                name,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (visible && p.specialization != null) ...[
                const SizedBox(height: 2),
                Text(
                  p.specialization!,
                  style: tt.bodyMedium?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (visible && p.isVerified) ...[
                AppSpacing.vGap8,
                Row(
                  children: [
                    Icon(Icons.verified_rounded, size: 16, color: cs.primary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        l10n.studentInstructorVerified,
                        style: tt.labelMedium?.copyWith(color: cs.primary),
                      ),
                    ),
                  ],
                ),
              ],
              if (visible && joinedAt != null) ...[
                AppSpacing.vGap4,
                Text(
                  l10n.studentInstructorJoinedSince(
                    InstructorFormat.date(l10n, joinedAt),
                  ),
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats});

  final PublicTeacherStats stats;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          InstructorStatItem(
            icon: Icons.menu_book_outlined,
            value: InstructorFormat.count(l10n, stats.courseCount),
            label: l10n.studentInstructorStatCourses,
          ),
          const InstructorVerticalDivider(),
          InstructorStatItem(
            icon: Icons.people_outline,
            value: InstructorFormat.count(l10n, stats.studentCount),
            label: l10n.studentInstructorStatStudents,
          ),
          const InstructorVerticalDivider(),
          InstructorStatItem(
            icon: Icons.rate_review_outlined,
            value: InstructorFormat.count(l10n, stats.reviewCount),
            label: l10n.studentInstructorStatReviews,
          ),
          const InstructorVerticalDivider(),
          InstructorStatItem(
            icon: Icons.star_outline_rounded,
            // Chưa có review thì không hiện 0.0
            value: stats.reviewCount > 0
                ? InstructorFormat.rating(l10n, stats.averageRating)
                : l10n.studentInstructorNoRating,
            label: l10n.studentInstructorStatRating,
          ),
        ],
      ),
    );
  }
}

class _About extends StatelessWidget {
  const _About({required this.profile});

  final PublicTeacherProfile profile;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final years = profile.experienceYears;
    final facts = [
      (l10n.studentInstructorSpecialization, profile.specialization),
      (l10n.studentInstructorEducation, profile.education),
      (
        l10n.studentInstructorExperience,
        years != null ? l10n.studentInstructorExperienceYears(years) : null,
      ),
      (l10n.studentInstructorDepartment, profile.department),
    ].where((f) => f.$2 != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.studentInstructorAbout,
          style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (profile.bio != null) ...[
          AppSpacing.vGap12,
          Text(
            profile.bio!,
            style: tt.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
        for (final fact in facts) ...[
          AppSpacing.vGap12,
          Text(
            fact.$1,
            style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            fact.$2!,
            style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ],
    );
  }
}

class _Courses extends StatelessWidget {
  const _Courses({required this.profile});

  final PublicTeacherProfile profile;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final courses = profile.courses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.studentInstructorCoursesOf(profile.displayName),
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (courses.isNotEmpty)
              Flexible(
                child: TextButton(
                  key: const Key('instructor_courses_see_all'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => InstructorCoursesScreen(
                        instructorId: profile.id,
                        instructorName: profile.displayName,
                        instructorAvatar: profile.avatarUrl,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.studentInstructorSeeAll,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.labelMedium?.copyWith(color: cs.primary),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: cs.primary,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        AppSpacing.vGap12,
        if (courses.isEmpty)
          Text(
            l10n.studentInstructorNoCourses,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          )
        else
          SizedBox(
            // Height co giãn theo text scale (thumbnail + padding cố định)
            height: 120 + MediaQuery.textScalerOf(context).scale(90),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: courses.length,
              separatorBuilder: (_, _) => AppSpacing.hGap12,
              itemBuilder: (context, i) => InstructorCourseCard(
                course: courses[i],
                onTap: () => openInstructorCourse(context, courses[i].id),
              ),
            ),
          ),
      ],
    );
  }
}

/// Đánh giá gộp mọi khoá của giảng viên (`/teachers/:id/reviews`), phân trang.
class _Reviews extends StatelessWidget {
  const _Reviews();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<InstructorReviewsCubit, InstructorReviewsState>(
      builder: (context, state) {
        final cubit = context.read<InstructorReviewsCubit>();
        final children = <Widget>[
          Text(
            l10n.studentInstructorReviewsTitle,
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          AppSpacing.vGap12,
        ];
        switch (state.status) {
          case InstructorReviewsStatus.initial ||
              InstructorReviewsStatus.loading:
            children.add(
              const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              ),
            );
          case InstructorReviewsStatus.failure:
            children.addAll([
              Text(
                l10n.studentInstructorReviewsLoadFailed,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              if (state.failure case final f?)
                Text(
                  InstructorFormat.failure(l10n, f),
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              TextButton(
                key: const Key('instructor_reviews_retry'),
                onPressed: cubit.retry,
                child: Text(l10n.tryAgainButton),
              ),
            ]);
          case InstructorReviewsStatus.success when state.reviews.isEmpty:
            children.add(
              Text(
                l10n.studentInstructorReviewsEmpty,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            );
          case InstructorReviewsStatus.success:
            children.addAll([
              InstructorRatingSummaryCard(
                averageRating: state.averageRating,
                reviewCount: state.total,
              ),
              AppSpacing.vGap12,
              for (final review in state.reviews) ...[
                _ReviewTile(review: review),
                AppSpacing.vGap12,
              ],
              if (state.isLoadingMore)
                const Center(child: CircularProgressIndicator(strokeWidth: 2))
              else if (state.loadMoreFailure case final f?) ...[
                Text(
                  InstructorFormat.failure(l10n, f),
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: cubit.loadMore,
                  child: Text(l10n.tryAgainButton),
                ),
              ] else if (state.hasMore)
                TextButton(
                  key: const Key('instructor_reviews_load_more'),
                  onPressed: cubit.loadMore,
                  child: Text(l10n.studentInstructorReviewsLoadMore),
                ),
            ]);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        );
      },
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final TeacherReview review;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final createdAt = review.createdAt;
    final courseId = review.courseId;
    return InstructorReviewItem(
      key: ValueKey('instructor-review-${review.id}'),
      // Ẩn danh: backend đã gửi "Học viên ẩn danh", không avatar
      name: review.userName ?? l10n.studentReviewAnonymous,
      avatar: review.isAnonymous ? null : review.avatarUrl,
      isVerified: false,
      date: createdAt != null ? InstructorFormat.date(l10n, createdAt) : '',
      rating: review.rating,
      content: review.comment ?? '',
      courseLabel: review.courseTitle.isEmpty
          ? null
          : l10n.studentInstructorReviewCourse(review.courseTitle),
      onCourseTap: courseId.isEmpty
          ? null
          : () => openInstructorCourse(context, courseId),
    );
  }
}
