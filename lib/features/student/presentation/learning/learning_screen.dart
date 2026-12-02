import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/learning/learning_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_event.dart';
import 'package:study/features/student/bloc/learning/learning_state.dart';
import 'package:study/features/student/presentation/learning/all_courses_screen.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/explore_courses_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/widgets.dart';
import 'package:study/features/student/presentation/search/search_screen.dart';
import 'package:study/features/student/presentation/widgets/widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/empty_state.dart';
import 'package:study/widgets/section_header.dart';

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
          create: (_) => diContainer<CourseDetailBloc>()
            ..add(CourseDetailStarted(enrollmentId)),
          child: const CourseDetailScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.surfaceBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            StudentAppHeader(
              categoryLabel: l10n.studentLearningCategory,
              title: l10n.studentLearningTitle,
              icon: Icons.school_rounded,
              showNotification: false,
              showAvatar: false,
              trailing: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const SearchScreen(),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.35),
                        width: 0.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: cs.shadow.withValues(alpha: 0.025),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.search_rounded,
                      color: cs.slate700,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocConsumer<LearningBloc, LearningState>(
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
                  return switch (state) {
                    LearningInitial() ||
                    LearningInProgress() =>
                      _buildLoading(context),
                    LearningFailure(:final message) =>
                      _buildError(context, message),
                    LearningSuccess() => _buildContent(context, state),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        // Continue learning skeleton
        Container(
          height: 140,
          decoration: BoxDecoration(
            color: cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        AppSpacing.vGap24,
        // My courses skeleton
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            separatorBuilder: (_, _) => AppSpacing.hGap12,
            itemBuilder: (_, _) => Container(
              width: 172,
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context, String message) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: AppSpacing.paddingScreenAll,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: cs.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.sync_problem, color: cs.onErrorContainer),
            ),
            AppSpacing.vGap16,
            Text(
              l10n.studentLearningLoadError,
              style: tt.titleMedium,
              textAlign: TextAlign.center,
            ),
            AppSpacing.vGap4,
            Text(
              message,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            AppSpacing.vGap16,
            FilledButton.icon(
              onPressed: () =>
                  context.read<LearningBloc>().add(const LearningStarted()),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgainButton),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, LearningSuccess state) {
    if (state.enrollments.isEmpty) {
      return _buildEmptyState(context);
    }

    final continueLearning = _getContinueLearning(state);
    final l10n = AppLocalizations.of(context)!;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<LearningBloc>().add(const LearningRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 600));
      },
      child: CustomScrollView(
        slivers: [
          // Continue Learning
          if (continueLearning != null) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.md,
                  AppSpacing.screenPadding,
                  0,
                ),
                child: ContinueLearningCard(
                  enrollment: continueLearning,
                  onContinue: () =>
                      _navigateToCourseDetail(continueLearning.id),
                ),
              ),
            ),
          ],

          // My Courses
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.lg,
                AppSpacing.screenPadding,
                AppSpacing.md,
              ),
              child: SectionHeader(
                title: l10n.studentLearningMyCourses,
                actionLabel: l10n.viewAll,
                onActionTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => BlocProvider.value(
                      value: context.read<LearningBloc>(),
                      child: const AllCoursesScreen(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 236,
              child: Builder(
                builder: (context) {
                  // Sort: in-progress first, completed last
                  final sorted = List.of(state.enrollments)
                    ..sort((a, b) {
                      final aCompleted = a.progressPercentage >= 100;
                      final bCompleted = b.progressPercentage >= 100;
                      if (aCompleted != bCompleted) {
                        return aCompleted ? 1 : -1;
                      }
                      return 0;
                    });
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: sorted.length,
                    separatorBuilder: (_, _) => AppSpacing.hGap12,
                    itemBuilder: (context, index) {
                      final enrollment = sorted[index];
                      return MyCourseCard(
                        key: Key('my_course_${enrollment.id}'),
                        enrollment: enrollment,
                        onTap: () => _navigateToCourseDetail(enrollment.id),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // Lower Task Tray: Curved Surface Tray
          const SliverToBoxAdapter(
            child: AppSpacing.vGap24,
          ),
          SliverToBoxAdapter(
            child: CurvedSurfaceTray(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Filter Chips
                  FilterChipsRow(
                    selectedFilter: state.filter,
                    onFilterChanged: (filter) {
                      context
                          .read<LearningBloc>()
                          .add(LearningFilterChanged(filter));
                    },
                  ),
                  AppSpacing.vGap16,

                  // Recent Learning Header
                  SectionHeader(title: l10n.studentLearningRecent),
                  AppSpacing.vGap12,

                  if (state.filteredEnrollments.isEmpty)
                    EmptyState(
                      style: EmptyStateStyle.compactCard,
                      icon: Icons.school_outlined,
                      message: _emptyFilterMessage(l10n, state.filter),
                    )
                  else
                    ...state.filteredEnrollments.take(5).map(
                          (enrollment) => RecentLearningItem(
                            enrollment: enrollment,
                            onTap: () => _navigateToCourseDetail(enrollment.id),
                          ),
                        ),

                  // Recommendations
                  if (state.recommendedCourses.isNotEmpty) ...[
                    AppSpacing.vGap24,
                    SectionHeader(
                      title: l10n.studentLearningRecommended,
                      actionLabel: l10n.viewAll,
                      onActionTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => BlocProvider.value(
                            value: context.read<LearningBloc>(),
                            child: const ExploreCoursesScreen(),
                          ),
                        ),
                      ),
                    ),
                    AppSpacing.vGap12,
                    SizedBox(
                      height: 180,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: state.recommendedCourses.length > 6
                            ? 6
                            : state.recommendedCourses.length,
                        separatorBuilder: (_, _) => AppSpacing.hGap12,
                        itemBuilder: (context, index) {
                          return RecommendationCard(
                            course: state.recommendedCourses[index],
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: AppSpacing.paddingScreenAll,
        child: EmptyState(
          style: EmptyStateStyle.fullPage,
          icon: Icons.school_outlined,
          title: l10n.studentLearningEmptyTitle,
          message: l10n.studentLearningEmptyMessage,
          actionLabel: l10n.studentLearningExploreCourses,
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider.value(
                value: context.read<LearningBloc>(),
                child: const AllCoursesScreen(),
              ),
            ),
          ),
        ),
      ),
    );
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

  String _emptyFilterMessage(
    AppLocalizations l10n,
    EnrollmentFilter filter,
  ) {
    return switch (filter) {
      EnrollmentFilter.all => l10n.studentLearningEmptyAll,
      EnrollmentFilter.inProgress => l10n.studentLearningEmptyInProgress,
      EnrollmentFilter.completed => l10n.studentLearningEmptyCompleted,
      EnrollmentFilter.upcoming => l10n.studentLearningEmptyUpcoming,
    };
  }
}
