import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_state.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/learning/learning_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_event.dart';
import 'package:study/features/student/bloc/learning/learning_state.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/course_delivery_mode_badge.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_failure_message.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_list_parts.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

enum ExploreSortOption {
  popular,
  newest,
  rating,
  priceLow,
  priceHigh;

  String label(AppLocalizations l10n) => switch (this) {
    popular => l10n.studentExploreSortPopular,
    newest => l10n.studentExploreSortNewest,
    rating => l10n.studentExploreSortRating,
    priceLow => l10n.studentExploreSortPriceLow,
    priceHigh => l10n.studentExploreSortPriceHigh,
  };
}

enum PriceFilterOption {
  all,
  free,
  paid;

  String label(AppLocalizations l10n) => switch (this) {
    all => l10n.all,
    free => l10n.studentExplorePriceFree,
    paid => l10n.studentExplorePricePaid,
  };
}

class ExploreCoursesScreen extends StatefulWidget {
  const ExploreCoursesScreen({super.key});

  @override
  State<ExploreCoursesScreen> createState() => _ExploreCoursesScreenState();
}

class _ExploreCoursesScreenState extends State<ExploreCoursesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Tất cả';
  PriceFilterOption _priceFilter = PriceFilterOption.all;
  ExploreSortOption _sortOption = ExploreSortOption.popular;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedCategory = 'Tất cả';
      _priceFilter = PriceFilterOption.all;
      _sortOption = ExploreSortOption.popular;
    });
  }

  List<CourseModel> _filterAndSortCourses(List<CourseModel> courses) {
    var result = List<CourseModel>.from(courses);

    // 1. Search Query Filter
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      result = result.where((c) {
        final title = c.title.toLowerCase();
        final instructor = (c.instructorName ?? '').toLowerCase();
        final category = (c.categoryName ?? '').toLowerCase();
        final desc = (c.shortDescription ?? '').toLowerCase();
        return title.contains(q) ||
            instructor.contains(q) ||
            category.contains(q) ||
            desc.contains(q);
      }).toList();
    }

    // 2. Category Filter
    if (_selectedCategory != 'Tất cả') {
      result = result.where((c) {
        return c.categoryName == _selectedCategory;
      }).toList();
    }

    // 3. Price Filter
    switch (_priceFilter) {
      case PriceFilterOption.all:
        break;
      // Free chỉ theo `price == 0` (khớp accessStatus ở chi tiết khoá học)
      case PriceFilterOption.free:
        result = result.where((c) => c.price == 0).toList();
        break;
      case PriceFilterOption.paid:
        result = result.where((c) => c.price > 0).toList();
        break;
    }

    // 4. Sorting
    switch (_sortOption) {
      case ExploreSortOption.popular:
        result.sort((a, b) {
          final cmp = b.totalStudents.compareTo(a.totalStudents);
          if (cmp != 0) return cmp;
          return b.averageRating.compareTo(a.averageRating);
        });
        break;
      case ExploreSortOption.newest:
        result.sort((a, b) {
          final da = a.createdAt ?? DateTime(2000);
          final db = b.createdAt ?? DateTime(2000);
          return db.compareTo(da);
        });
        break;
      case ExploreSortOption.rating:
        result.sort((a, b) => b.averageRating.compareTo(a.averageRating));
        break;
      case ExploreSortOption.priceLow:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ExploreSortOption.priceHigh:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
    }

    return result;
  }

  List<String> _extractCategories(List<CourseModel> courses) {
    final set = <String>{};
    for (final c in courses) {
      if (c.categoryName != null && c.categoryName!.trim().isNotEmpty) {
        set.add(c.categoryName!.trim());
      }
    }
    final sorted = set.toList()..sort();
    return ['Tất cả', ...sorted];
  }

  @override
  Widget build(BuildContext context) {
    // Nút lưu dùng wishlist server, không giữ set local
    return BlocProvider(
      create: (_) => diContainer<CourseWishlistCubit>()..load(),
      child: BlocListener<CourseWishlistCubit, CourseWishlistState>(
        listenWhen: (_, curr) => curr.failure != null,
        listener: (context, state) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(wishlistFailureMessage(context, state.failure!)),
            ),
          ),
        child: _buildScaffold(context),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(title: Text(l10n.studentLearningExploreCourses)),
      body: BlocBuilder<LearningBloc, LearningState>(
        builder: (context, state) {
          if (state is LearningInProgress) {
            return const SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: LearningRowsSkeleton(count: 6),
            );
          }

          if (state is LearningFailure) {
            // Không in message kỹ thuật từ server
            return AppStateView(
              icon: Icons.wifi_off_rounded,
              isError: true,
              title: l10n.studentExploreLoadError,
              actionLabel: l10n.tryAgainButton,
              onAction: () =>
                  context.read<LearningBloc>().add(const LearningRefreshed()),
            );
          }

          final allCourses = switch (state) {
            LearningSuccess(:final recommendedCourses) => recommendedCourses,
            _ => <CourseModel>[],
          };

          final categories = _extractCategories(allCourses);
          final displayedCourses = _filterAndSortCourses(allCourses);

          // Spotlight khi không tìm/lọc danh mục
          final spotlightCourse =
              (_searchQuery.isEmpty &&
                  _selectedCategory == 'Tất cả' &&
                  allCourses.isNotEmpty)
              ? allCourses.first
              : null;

          return RefreshIndicator(
            onRefresh: () async =>
                context.read<LearningBloc>().add(const LearningRefreshed()),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Ô tìm + chip danh mục dính trên
                PinnedHeaderSliver(
                  child: ColoredBox(
                    color: context.surfaceBg,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.sm,
                            AppSpacing.lg,
                            0,
                          ),
                          child: LearningSearchField(
                            controller: _searchController,
                            hint: l10n.studentExploreSearchHint,
                            showClear: _searchQuery.isNotEmpty,
                            onChanged: (val) =>
                                setState(() => _searchQuery = val),
                            onClear: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          ),
                        ),
                        AppSpacing.vGap4,
                        LearningFilterPillRow(
                          children: [
                            for (final cat in categories)
                              LearningFilterPill(
                                label: cat == 'Tất cả' ? l10n.all : cat,
                                selected: cat == _selectedCategory,
                                onTap: () =>
                                    setState(() => _selectedCategory = cat),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      0,
                    ),
                    child: _PriceSegmented(
                      value: _priceFilter,
                      onChanged: (opt) => setState(() => _priceFilter = opt),
                    ),
                  ),
                ),
                if (spotlightCourse != null &&
                    _priceFilter == PriceFilterOption.all)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      0,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _SpotlightCard(
                        course: spotlightCourse,
                        onTap: () =>
                            _navigateToCourse(context, spotlightCourse),
                      ),
                    ),
                  ),
                if (displayedCourses.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppStateView(
                      icon: Icons.search_off_rounded,
                      title: l10n.studentCoursesNoMatchTitle,
                      message: l10n.studentExploreNoMatchSubtitle,
                      actionLabel: l10n.studentExploreResetFilters,
                      onAction: _clearFilters,
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    sliver: SliverToBoxAdapter(
                      child: LearningSortBar<ExploreSortOption>(
                        countLabel: l10n.studentAllCoursesCount(
                          displayedCourses.length,
                        ),
                        value: _sortOption,
                        options: ExploreSortOption.values,
                        labelOf: (opt) => opt.label(l10n),
                        onSelected: (val) => setState(() => _sortOption = val),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.hero),
                    sliver: SliverList.separated(
                      itemCount: displayedCourses.length,
                      separatorBuilder: (_, _) =>
                          const LearningRowDivider(indent: 80),
                      itemBuilder: (context, index) {
                        final course = displayedCourses[index];
                        return BlocSelector<
                          CourseWishlistCubit,
                          CourseWishlistState,
                          bool
                        >(
                          selector: (s) => s.isSaved(course.id),
                          builder: (context, saved) => _ExploreCourseCard(
                            course: course,
                            isBookmarked: saved,
                            onBookmarkToggle: () => context
                                .read<CourseWishlistCubit>()
                                .toggle(course.id),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _navigateToCourse(BuildContext context, CourseModel course) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              diContainer<CourseDetailBloc>()
                ..add(CourseDetailStarted(course.id, isEnrollment: false)),
          child: const CourseDetailScreen(),
        ),
      ),
    );
  }
}

/// Lọc giá dạng segmented 3 nút.
class _PriceSegmented extends StatelessWidget {
  const _PriceSegmented({required this.value, required this.onChanged});

  final PriceFilterOption value;
  final ValueChanged<PriceFilterOption> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (final opt in PriceFilterOption.values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: opt == value,
                  child: InkWell(
                    onTap: () => onChanged(opt),
                    borderRadius: BorderRadius.circular(AppRadius.sm + 1),
                    child: AnimatedContainer(
                      duration: AppMotion.of(context, AppMotion.fast),
                      constraints: const BoxConstraints(minHeight: 42),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: opt == value
                            ? cs.surfaceContainerLowest
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.sm + 1),
                        boxShadow: opt == value ? AppShadows.soft : null,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          opt.label(l10n),
                          maxLines: 1,
                          style: tt.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: opt == value
                                ? cs.onSurface
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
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

/// Thẻ duy nhất "Khóa học nổi bật".
class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({required this.course, required this.onTap});

  final CourseModel course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(AppRadius.lg);
    return Material(
      color: cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: cs.outlineVariant, width: 1.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: AppIconSize.xs,
                    color: context.tokens.streak,
                  ),
                  AppSpacing.hGap4,
                  Flexible(
                    child: Text(
                      l10n.studentExploreFeaturedBadge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.labelSmall?.copyWith(
                        color: context.tokens.streak,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ),
              AppSpacing.vGap8,
              Row(
                children: [
                  LearningThumb(url: course.thumbnailUrl, size: 56),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            // Chưa có đánh giá → ẩn sao, không bịa số
                            if (course.averageRating > 0) ...[
                              Icon(
                                Icons.star_rounded,
                                size: AppIconSize.xs,
                                color: context.tokens.streak,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                course.averageRating.toStringAsFixed(1),
                                key: const Key('explore_spotlight_rating'),
                                style: tt.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                ' • ',
                                style: tt.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                            Text(
                              l10n.studentLessonCount(course.totalLessons),
                              style: tt.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dòng phẳng khoá trong danh sách khám phá; có phí chỉ hiện giá.
class _ExploreCourseCard extends StatelessWidget {
  const _ExploreCourseCard({
    required this.course,
    this.isBookmarked = false,
    this.onBookmarkToggle,
  });

  final CourseModel course;
  final bool isBookmarked;
  final VoidCallback? onBookmarkToggle;

  static String _formatPrice(double price) {
    final intVal = price.toInt();
    final s = intVal.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(s[i]);
    }
    return '${buffer.toString()}đ';
  }

  /// null khi thiếu/lạ level → ẩn nhãn, không đoán "Mọi trình độ".
  static String? _levelLabel(AppLocalizations l10n, String? level) {
    if (level == null || level.trim().isEmpty) return null;
    return switch (level.toLowerCase()) {
      'beginner' => l10n.studentInstructorLevelBeginner,
      'intermediate' => l10n.studentInstructorLevelIntermediate,
      'advanced' => l10n.studentInstructorLevelAdvanced,
      'all_levels' => l10n.studentExploreLevelAll,
      // Giá trị lạ → ẩn, không hiện chuỗi thô từ server
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final level = _levelLabel(l10n, course.level);
    final hasRating = course.averageRating > 0;
    final meta = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    return InkWell(
      onTap: () => _navigateToCourse(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm + 2,
          AppSpacing.xs,
          AppSpacing.sm + 2,
        ),
        child: Row(
          children: [
            LearningThumb(url: course.thumbnailUrl),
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
                  // Wrap để xuống dòng khi hẹp/chữ lớn
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        course.instructorName ??
                            l10n.studentInstructorFallbackName,
                        style: meta,
                      ),
                      Text(' · ', style: meta),
                      if (hasRating) ...[
                        Icon(
                          Icons.star_rounded,
                          size: AppIconSize.xs,
                          color: context.tokens.streak,
                        ),
                        Text(
                          course.averageRating.toStringAsFixed(1),
                          style: meta?.copyWith(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(' (${course.totalRatings})', style: meta),
                      ] else
                        // Chưa có đánh giá → nhãn l10n, không bịa số
                        Text(l10n.studentExploreNoRating, style: meta),
                      Text(' · ', style: meta),
                      Text(
                        l10n.studentLessonCountShort(course.totalLessons),
                        style: meta,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs + 1),
                  Wrap(
                    spacing: AppSpacing.xs + 2,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (level != null) LearningTag(label: level),
                      if (course.price == 0)
                        LearningTag(
                          label: l10n.studentInstructorFree,
                          tone: LearningTagTone.success,
                        )
                      else
                        Text(
                          _formatPrice(course.price),
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      // Chỉ gắn nhãn khoá cohort; tự học là mặc định
                      if (course.isCohort)
                        const CourseDeliveryModeBadge(
                          mode: CourseDeliveryMode.cohort,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onBookmarkToggle,
              tooltip: isBookmarked
                  ? l10n.studentBookmarkRemoveTooltip
                  : l10n.drawerBookmarks,
              icon: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: isBookmarked ? cs.primary : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToCourse(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              diContainer<CourseDetailBloc>()
                ..add(CourseDetailStarted(course.id, isEnrollment: false)),
          child: const CourseDetailScreen(),
        ),
      ),
    );
  }
}
