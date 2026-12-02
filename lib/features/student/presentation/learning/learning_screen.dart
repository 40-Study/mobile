import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/learning/learning_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_event.dart';
import 'package:study/features/student/bloc/learning/learning_state.dart';
import 'package:study/features/student/presentation/bookmark/bookmark_screen.dart';
import 'package:study/features/student/presentation/learning/all_courses_screen.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/explore_courses_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_list_parts.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_tab_widgets.dart';
import 'package:study/features/student/presentation/search/search_screen.dart';
import 'package:study/features/student/presentation/widgets/student_tab_header.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  @override
  void initState() {
    super.initState();
    context.read<LearningBloc>().add(const LearningStarted());
  }

  void _navigateToCourseDetail(String enrollmentId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              diContainer<CourseDetailBloc>()
                ..add(CourseDetailStarted(enrollmentId)),
          child: const CourseDetailScreen(),
        ),
      ),
    );
  }

  // Gợi ý mở chi tiết theo course id (giống RecommendationCard cũ)
  void _navigateToRecommended(CourseModel course) {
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

  void _openAllCourses() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: context.read<LearningBloc>(),
          child: const AllCoursesScreen(),
        ),
      ),
    );
  }

  void _openExplore() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: context.read<LearningBloc>(),
          child: const ExploreCoursesScreen(),
        ),
      ),
    );
  }

  // Lối vào mới: giống drawer của shell đang mở
  void _openBookmarks() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const BookmarkScreen()),
    );
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.surfaceBg,
      body: BlocConsumer<LearningBloc, LearningState>(
        // Refresh lỗi vẫn giữ list cũ, chỉ báo lỗi qua SnackBar
        listenWhen: (prev, curr) =>
            curr is LearningSuccess &&
            curr.refreshFailed &&
            !(prev is LearningSuccess && prev.refreshFailed),
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(l10n.studentLearningRefreshFailed)),
            );
        },
        builder: (context, state) {
          final header = SliverToBoxAdapter(
            child: StudentTabHeader(
              title: l10n.studentNavLearning,
              bottom: state is LearningSuccess && state.enrollments.isNotEmpty
                  ? _statPills(l10n, state.enrollments)
                  : null,
            ),
          );
          return switch (state) {
            LearningInitial() || LearningInProgress() => CustomScrollView(
              slivers: [
                header,
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: AppSpacing.lg),
                    child: LearningRowsSkeleton(count: 6),
                  ),
                ),
              ],
            ),
            LearningFailure() => CustomScrollView(
              slivers: [
                header,
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppStateView(
                    icon: Icons.sync_problem_rounded,
                    isError: true,
                    title: l10n.studentLearningLoadError,
                    actionLabel: l10n.tryAgainButton,
                    onAction: () => context.read<LearningBloc>().add(
                      const LearningStarted(),
                    ),
                  ),
                ),
              ],
            ),
            LearningSuccess() => RefreshIndicator(
              onRefresh: () async {
                context.read<LearningBloc>().add(const LearningRefreshed());
                await Future<void>.delayed(const Duration(milliseconds: 600));
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [header, ..._contentSlivers(context, state)],
              ),
            ),
          };
        },
      ),
    );
  }

  Widget _statPills(AppLocalizations l10n, List<EnrollmentModel> all) {
    final completed = all.where((e) => e.progressPercentage >= 100).length;
    final lessons = all.fold<int>(0, (sum, e) => sum + e.completedLessons);
    return StatPills(
      items: [
        StatPillItem(
          value: '${all.length - completed}',
          label: l10n.studentLearningStatInProgress,
        ),
        StatPillItem(
          value: '$completed',
          label: l10n.studentLearningStatCompleted,
        ),
        StatPillItem(
          value: '$lessons',
          label: l10n.studentLearningStatLessonsDone,
        ),
      ],
    );
  }

  List<Widget> _contentSlivers(BuildContext context, LearningSuccess state) {
    final l10n = AppLocalizations.of(context)!;
    const hPad = EdgeInsets.symmetric(horizontal: AppSpacing.lg);

    if (state.enrollments.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppStateView(
            icon: Icons.school_outlined,
            title: l10n.studentLearningEmptyTitle,
            message: l10n.studentLearningEmptyMessage,
            actionLabel: l10n.studentLearningExploreCourses,
            onAction: _openAllCourses,
          ),
        ),
      ];
    }

    final continueLearning = _getContinueLearning(state);
    final mine = state.filteredEnrollments.take(5).toList();
    final recommended = state.recommendedCourses.take(6).toList();
    final recHeight = 84 + MediaQuery.textScalerOf(context).scale(64);

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md + 2,
          AppSpacing.md + 2,
          AppSpacing.md + 2,
          0,
        ),
        sliver: SliverToBoxAdapter(
          child: LearningShortcutStrip(
            onExplore: _openExplore,
            onBookmarks: _openBookmarks,
            onSearch: _openSearch,
          ),
        ),
      ),

      if (continueLearning != null) ...[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: AppSectionTitle(l10n.studentLearningRecent),
          ),
        ),
        SliverPadding(
          padding: hPad,
          sliver: SliverToBoxAdapter(
            child: LearningRecentCard(
              enrollment: continueLearning,
              onContinue: () => _navigateToCourseDetail(continueLearning.id),
            ),
          ),
        ),
      ],

      // Khoá của tôi: chip lọc ở đầu, dòng phẳng
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          0,
        ),
        sliver: SliverToBoxAdapter(
          child: AppSectionTitle(
            l10n.studentLearningMyCourses,
            actionLabel: l10n.viewAll,
            onAction: _openAllCourses,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: LearningFilterPillRow(
          children: [
            for (final (filter, label) in [
              (EnrollmentFilter.all, l10n.all),
              (EnrollmentFilter.inProgress, l10n.studying),
              (EnrollmentFilter.upcoming, l10n.studentCourseHeroNotStarted),
              (EnrollmentFilter.completed, l10n.completed),
            ])
              LearningFilterPill(
                label: label,
                selected: state.filter == filter,
                onTap: () => context.read<LearningBloc>().add(
                  LearningFilterChanged(filter),
                ),
              ),
          ],
        ),
      ),
      if (mine.isEmpty)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          sliver: SliverToBoxAdapter(
            child: Text(
              _emptyFilterMessage(l10n, state.filter),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        )
      else
        SliverList.separated(
          itemCount: mine.length,
          separatorBuilder: (_, _) => const LearningRowDivider(indent: 80),
          itemBuilder: (context, index) {
            final enrollment = mine[index];
            return LearningCourseRow(
              key: Key('my_course_${enrollment.id}'),
              enrollment: enrollment,
              onTap: () => _navigateToCourseDetail(enrollment.id),
            );
          },
        ),

      // Gợi ý cho bạn: cuộn ngang
      if (recommended.isNotEmpty)
        // Title + list chung 1 sliver để luôn build cùng nhau
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: AppSectionTitle(
                  l10n.studentLearningRecommended,
                  actionLabel: l10n.studentLearningShortcutExplore,
                  onAction: _openExplore,
                ),
              ),
              SizedBox(
                height: recHeight,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: hPad,
                  itemCount: recommended.length,
                  separatorBuilder: (_, _) => AppSpacing.hGap12,
                  itemBuilder: (context, index) => LearningRecommendationTile(
                    course: recommended[index],
                    onTap: () => _navigateToRecommended(recommended[index]),
                  ),
                ),
              ),
            ],
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.hero)),
    ];
  }

  EnrollmentModel? _getContinueLearning(LearningSuccess state) {
    final inProgress = state.enrollments.where(
      (e) => e.status == 'active' && e.progressPercentage < 100,
    );
    if (inProgress.isEmpty) return null;

    return inProgress.reduce((a, b) {
      final aTime = a.lastAccessedAt ?? DateTime(1970);
      final bTime = b.lastAccessedAt ?? DateTime(1970);
      return aTime.isAfter(bTime) ? a : b;
    });
  }

  String _emptyFilterMessage(AppLocalizations l10n, EnrollmentFilter filter) {
    return switch (filter) {
      EnrollmentFilter.all => l10n.studentLearningEmptyAll,
      EnrollmentFilter.inProgress => l10n.studentLearningEmptyInProgress,
      EnrollmentFilter.completed => l10n.studentLearningEmptyCompleted,
      EnrollmentFilter.upcoming => l10n.studentLearningEmptyUpcoming,
    };
  }
}
