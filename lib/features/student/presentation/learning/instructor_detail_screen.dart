import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/features/student/bloc/instructor/instructor_reviews_cubit.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/features/student/data/models/teacher_review.dart';
import 'package:study/features/student/presentation/report/report_sheet.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'instructor_courses_screen.dart';
import 'instructor_reviews_screen.dart';
import 'widgets/instructor_avatar_placeholder.dart';
import 'widgets/instructor_course_list_tile.dart';
import 'widgets/instructor_course_navigation.dart';
import 'widgets/instructor_format.dart';
import 'widgets/instructor_load_error.dart';
import 'widgets/instructor_rating_summary_card.dart';
import 'widgets/instructor_review_item.dart';
import 'widgets/learning_list_parts.dart';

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

  /// Không còn dùng: chức danh lấy từ `specialization`. Giữ cho call site cũ.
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

class _InstructorDetailView extends StatefulWidget {
  const _InstructorDetailView({
    required this.fallbackName,
    required this.fallbackAvatar,
  });

  final String fallbackName;
  final String? fallbackAvatar;

  @override
  State<_InstructorDetailView> createState() => _InstructorDetailViewState();
}

class _InstructorDetailViewState extends State<_InstructorDetailView> {
  final _scroll = ScrollController();
  final _tabsKey = GlobalKey();
  final _aboutKey = GlobalKey();
  final _coursesKey = GlobalKey();
  final _reviewsKey = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Tab chỉ để nhảy nhanh tới mục, trừ chiều cao thanh tab dính
  void _jumpTo(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    if (box == null || !_scroll.hasClients) return;
    final viewport = RenderAbstractViewport.of(box);
    final tabsHeight = _tabsKey.currentContext?.size?.height ?? 0;
    final pos = _scroll.position;
    final target = (viewport.getOffsetToReveal(box, 0).offset - tabsHeight)
        .clamp(pos.minScrollExtent, pos.maxScrollExtent);
    if (AppMotion.reduced(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: AppMotion.medium,
        curve: AppMotion.standard,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(title: Text(l10n.studentInstructorProfileTitle)),
      body: BlocBuilder<InstructorProfileCubit, InstructorProfileState>(
        builder: (context, state) {
          final profile = state.profile;
          final name = profile?.displayName ?? widget.fallbackName;
          final visible = profile != null && !profile.profileHidden;
          return CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _Hero(
                    name: name.isEmpty
                        ? l10n.studentInstructorFallbackName
                        : name,
                    // Đã tải xong thì chỉ dùng avatar của hồ sơ (ẩn → null)
                    avatarUrl: profile != null
                        ? profile.avatarUrl
                        : widget.fallbackAvatar,
                    profile: profile,
                  ),
                ),
              ),
              if (profile == null)
                SliverToBoxAdapter(child: _placeholder(context, state))
              else ...[
                if (visible && profile.stats != null)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      0,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _Stats(stats: profile.stats!),
                    ),
                  ),
                if (visible)
                  PinnedHeaderSliver(
                    child: _JumpTabs(
                      key: _tabsKey,
                      showAbout: profile.hasIntro,
                      onAbout: () => _jumpTo(_aboutKey),
                      onCourses: () => _jumpTo(_coursesKey),
                      onReviews: () => _jumpTo(_reviewsKey),
                    ),
                  ),
                // Gộp các mục 1 sliver để key luôn được build khi nhảy tab
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.xxl,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (profile.profileHidden) ...[
                          _Notice(text: l10n.studentInstructorProfileHidden),
                          AppSpacing.vGap8,
                        ],
                        if (visible && profile.hasIntro)
                          _About(key: _aboutKey, profile: profile),
                        _Courses(key: _coursesKey, profile: profile),
                        InstructorReviewsSection(
                          key: _reviewsKey,
                          onSeeAll: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => InstructorReviewsScreen(
                                instructorId: profile.id,
                                instructorName: name,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _placeholder(BuildContext context, InstructorProfileState state) {
    if (state.status == InstructorProfileStatus.failure) {
      return InstructorLoadError(
        failure: state.failure,
        onRetry: () => context.read<InstructorProfileCubit>().retry(),
      );
    }
    return const Padding(
      padding: EdgeInsets.only(top: AppSpacing.lg),
      child: LearningRowsSkeleton(count: 4),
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
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: cs.primaryContainer, width: 3),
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
        AppSpacing.hGap16,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (visible && p.specialization != null) ...[
                const SizedBox(height: 2),
                Text(
                  p.specialization!,
                  style: tt.bodyMedium?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if (visible && p.isVerified) ...[
                AppSpacing.vGap4,
                Row(
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: AppIconSize.sm,
                      color: cs.primary,
                    ),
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
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: AppIconSize.md,
            color: cs.onPrimaryContainer,
          ),
          AppSpacing.hGap8,
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: cs.onPrimaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dải 4 số liệu thay thẻ thống kê.
class _Stats extends StatelessWidget {
  const _Stats({required this.stats});

  final PublicTeacherStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppStatStrip(
      stats: [
        AppStat(
          value: InstructorFormat.count(l10n, stats.courseCount),
          label: l10n.studentInstructorStatCourses,
        ),
        AppStat(
          value: InstructorFormat.count(l10n, stats.studentCount),
          label: l10n.studentInstructorStatStudents,
        ),
        AppStat(
          value: InstructorFormat.count(l10n, stats.reviewCount),
          label: l10n.studentInstructorStatReviews,
        ),
        AppStat(
          // Chưa có review thì không hiện 0.0
          value: stats.reviewCount > 0
              ? InstructorFormat.rating(l10n, stats.averageRating)
              : l10n.studentInstructorNoRating,
          label: l10n.studentInstructorStatRating,
        ),
      ],
    );
  }
}

/// Thanh tab dính, chỉ cuộn tới 3 mục sẵn có.
class _JumpTabs extends StatelessWidget {
  const _JumpTabs({
    super.key,
    required this.showAbout,
    required this.onAbout,
    required this.onCourses,
    required this.onReviews,
  });

  final bool showAbout;
  final VoidCallback onAbout;
  final VoidCallback onCourses;
  final VoidCallback onReviews;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    Widget tab(String label, VoidCallback onTap) => InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.xxxl),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: tt.titleSmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
    return Material(
      color: context.surfaceBg,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: cs.outlineVariant)),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Row(
            children: [
              if (showAbout) tab(l10n.studentInstructorAbout, onAbout),
              tab(l10n.courses, onCourses),
              tab(l10n.rating, onReviews),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tiêu đề mục + action phụ tuỳ chọn.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          ?action,
        ],
      ),
    );
  }
}

class _About extends StatelessWidget {
  const _About({super.key, required this.profile});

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
    ].where((f) => f.$2 != null).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(title: l10n.studentInstructorAbout),
        if (profile.bio != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              profile.bio!,
              style: tt.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        for (var i = 0; i < facts.length; i++)
          DecoratedBox(
            decoration: BoxDecoration(
              border: i < facts.length - 1
                  ? Border(bottom: BorderSide(color: cs.outlineVariant))
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      facts[i].$1,
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    flex: 2,
                    child: Text(
                      facts[i].$2!,
                      textAlign: TextAlign.end,
                      style: tt.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Courses extends StatelessWidget {
  const _Courses({super.key, required this.profile});

  final PublicTeacherProfile profile;

  // Hồ sơ chỉ hiện vài khoá, còn lại ở "Xem tất cả"
  static const _previewCount = 3;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final courses = profile.courses;
    final preview = courses.take(_previewCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: l10n.studentInstructorCoursesOf(profile.displayName),
          action: courses.isEmpty
              ? null
              : TextButton(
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
                  child: Text(l10n.studentInstructorSeeAll),
                ),
        ),
        if (courses.isEmpty)
          Text(
            l10n.studentInstructorNoCourses,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          )
        else
          for (var i = 0; i < preview.length; i++) ...[
            if (i > 0) const LearningRowDivider(indent: 64),
            InstructorCourseListTile(
              course: preview[i],
              compact: true,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
              onTap: () => openInstructorCourse(context, preview[i].id),
            ),
          ],
      ],
    );
  }
}

/// Đánh giá gộp mọi khoá của giảng viên (`/teachers/:id/reviews`), phân trang.
/// Dùng chung cho hồ sơ giảng viên và [InstructorReviewsScreen].
class InstructorReviewsSection extends StatelessWidget {
  const InstructorReviewsSection({
    super.key,
    this.onSeeAll,
    this.showHeader = true,
  });

  /// Lối vào màn tất cả đánh giá; null thì ẩn nút
  final VoidCallback? onSeeAll;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<InstructorReviewsCubit, InstructorReviewsState>(
      builder: (context, state) {
        final cubit = context.read<InstructorReviewsCubit>();
        final canSeeAll =
            onSeeAll != null &&
            state.status == InstructorReviewsStatus.success &&
            state.reviews.isNotEmpty;
        final children = <Widget>[
          if (showHeader)
            _SectionHeader(
              title: l10n.studentInstructorReviewsTitle,
              action: canSeeAll
                  ? TextButton(
                      key: const Key('instructor_reviews_see_all'),
                      onPressed: onSeeAll,
                      child: Text(l10n.viewAll),
                    )
                  : null,
            ),
        ];
        switch (state.status) {
          case InstructorReviewsStatus.initial ||
              InstructorReviewsStatus.loading:
            children.add(
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: LearningRowsSkeleton(count: 2),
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
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const Key('instructor_reviews_retry'),
                  onPressed: cubit.retry,
                  child: Text(l10n.tryAgainButton),
                ),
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
              for (final review in state.reviews) ...[
                Divider(height: 1, thickness: 1, color: cs.outlineVariant),
                _ReviewTile(review: review),
              ],
              AppSpacing.vGap8,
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
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton(
                    key: const Key('instructor_reviews_load_more'),
                    label: l10n.studentInstructorReviewsLoadMore,
                    onPressed: cubit.loadMore,
                    expand: false,
                    variant: AppButtonVariant.secondary,
                  ),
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

// Đánh giá của chính mình → không báo cáo
bool _isOwnReview(BuildContext context, TeacherReview review) {
  final auth = context.read<AuthBloc?>()?.state;
  return auth is AuthAuthenticated && auth.user.id == review.userId;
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
      trailing: review.id.isEmpty || _isOwnReview(context, review)
          ? null
          : ReportMenuButton(
              type: ReportTargetType.review,
              id: review.id,
              iconSize: AppIconSize.md,
            ),
    );
  }
}
