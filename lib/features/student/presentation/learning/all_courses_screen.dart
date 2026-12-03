import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/learning/learning_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_event.dart';
import 'package:study/features/student/bloc/learning/learning_state.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/explore_courses_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/course_card.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_list_parts.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

enum CourseStatusFilter { all, inProgress, completed }

enum CourseSortOption { recent, progressHigh, titleAZ }

class AllCoursesScreen extends StatefulWidget {
  const AllCoursesScreen({super.key});

  @override
  State<AllCoursesScreen> createState() => _AllCoursesScreenState();
}

class _AllCoursesScreenState extends State<AllCoursesScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  CourseStatusFilter _statusFilter = CourseStatusFilter.all;
  CourseSortOption _sortOption = CourseSortOption.recent;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToCourse(BuildContext context, String enrollmentId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              diContainer<CourseDetailBloc>()
                ..add(CourseDetailStarted(enrollmentId, isEnrollment: true)),
          child: const CourseDetailScreen(),
        ),
      ),
    );
  }

  List<EnrollmentModel> _filterAndSort(List<EnrollmentModel> list) {
    // Sort trên bản sao để "gần đây" luôn khôi phục được thứ tự server
    var result = List<EnrollmentModel>.of(list);

    // Search query filter
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((e) {
        final title = (e.course?.title ?? '').toLowerCase();
        final instructor = (e.course?.instructorName ?? '').toLowerCase();
        final category = (e.course?.categoryName ?? '').toLowerCase();
        return title.contains(q) ||
            instructor.contains(q) ||
            category.contains(q);
      }).toList();
    }

    // Status filter
    switch (_statusFilter) {
      case CourseStatusFilter.all:
        break;
      case CourseStatusFilter.inProgress:
        result = result.where((e) => e.progressPercentage < 100).toList();
        break;
      case CourseStatusFilter.completed:
        result = result.where((e) => e.progressPercentage >= 100).toList();
        break;
    }

    // Sort
    switch (_sortOption) {
      case CourseSortOption.recent:
        // Default backend order
        break;
      case CourseSortOption.progressHigh:
        result.sort(
          (a, b) => b.progressPercentage.compareTo(a.progressPercentage),
        );
        break;
      case CourseSortOption.titleAZ:
        result.sort(
          (a, b) => (a.course?.title ?? '').compareTo(b.course?.title ?? ''),
        );
        break;
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(title: Text(l10n.studentLearningMyCourses)),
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

          final allEnrollments = switch (state) {
            LearningSuccess(:final enrollments) => enrollments,
            _ => <EnrollmentModel>[],
          };

          if (allEnrollments.isEmpty) {
            return AppStateView(
              icon: Icons.school_outlined,
              title: l10n.studentAllCoursesEmptyTitle,
              message: l10n.studentAllCoursesEmptySubtitle,
              actionLabel: l10n.studentLearningExploreCourses,
              // Mở màn Khám phá, giữ LearningBloc hiện tại
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BlocProvider.value(
                    value: context.read<LearningBloc>(),
                    child: const ExploreCoursesScreen(),
                  ),
                ),
              ),
            );
          }

          final inProgressCount = allEnrollments
              .where((e) => e.progressPercentage < 100)
              .length;
          final completedCount = allEnrollments
              .where((e) => e.progressPercentage >= 100)
              .length;
          final avgProgress =
              allEnrollments.fold<double>(
                0.0,
                (sum, e) => sum + e.progressPercentage,
              ) /
              allEnrollments.length;

          final displayed = _filterAndSort(allEnrollments);

          return Column(
            children: [
              // Ô tìm + bộ lọc dính trên
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  0,
                ),
                child: LearningSearchField(
                  controller: _searchController,
                  hint: l10n.studentAllCoursesSearchHint,
                  showClear: _searchQuery.isNotEmpty,
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  onClear: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                ),
              ),
              AppSpacing.vGap4,
              LearningFilterPillRow(
                children: [
                  for (final (filter, label) in [
                    (
                      CourseStatusFilter.all,
                      l10n.studentAllCoursesFilterAll(allEnrollments.length),
                    ),
                    (
                      CourseStatusFilter.inProgress,
                      l10n.studentAllCoursesFilterInProgress(inProgressCount),
                    ),
                    (
                      CourseStatusFilter.completed,
                      l10n.studentAllCoursesFilterCompleted(completedCount),
                    ),
                  ])
                    LearningFilterPill(
                      label: label,
                      selected: _statusFilter == filter,
                      onTap: () => setState(() => _statusFilter = filter),
                    ),
                ],
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => context.read<LearningBloc>().add(
                    const LearningRefreshed(),
                  ),
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.md,
                          AppSpacing.lg,
                          AppSpacing.xs,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: AppStatStrip(
                            stats: [
                              AppStat(
                                value: '${avgProgress.toInt()}%',
                                label: l10n.studentAllCoursesStatAvgProgress,
                              ),
                              AppStat(
                                value: '${allEnrollments.length}',
                                label: l10n.studentAllCoursesStatTotal,
                              ),
                              AppStat(
                                value: '$inProgressCount',
                                label: l10n.studying,
                              ),
                              AppStat(
                                value: '$completedCount',
                                label: l10n.completed,
                                color: context.tokens.success,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: LearningSortBar<CourseSortOption>(
                          countLabel: l10n.studentAllCoursesCount(
                            displayed.length,
                          ),
                          value: _sortOption,
                          options: CourseSortOption.values,
                          labelOf: (opt) => switch (opt) {
                            CourseSortOption.recent =>
                              l10n.studentAllCoursesSortRecent,
                            CourseSortOption.progressHigh =>
                              l10n.studentAllCoursesSortProgress,
                            CourseSortOption.titleAZ =>
                              l10n.studentAllCoursesSortTitle,
                          },
                          onSelected: (opt) =>
                              setState(() => _sortOption = opt),
                        ),
                      ),
                      if (displayed.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: AppStateView(
                            icon: Icons.search_off_rounded,
                            title: l10n.studentCoursesNoMatchTitle,
                            message: l10n.studentAllCoursesNoMatchSubtitle,
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.xxl,
                          ),
                          sliver: SliverList.separated(
                            itemCount: displayed.length,
                            separatorBuilder: (_, _) =>
                                const LearningRowDivider(indent: 80),
                            itemBuilder: (context, index) {
                              final enrollment = displayed[index];
                              return CourseCard(
                                enrollment: enrollment,
                                onTap: () =>
                                    _navigateToCourse(context, enrollment.id),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
