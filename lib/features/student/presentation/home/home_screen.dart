import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/achievement/achievement_bloc.dart';
import 'package:study/features/student/bloc/achievement/achievement_event.dart';
import 'package:study/features/student/bloc/achievement/achievement_state.dart';
import 'package:study/features/student/bloc/assignments/student_assignments_cubit.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/home/home_bloc.dart';
import 'package:study/features/student/bloc/home/home_event.dart';
import 'package:study/features/student/bloc/home/home_state.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/assignments/student_assignment_detail_screen.dart';
import 'package:study/features/student/presentation/assignments/student_assignments_screen.dart';
import 'package:study/features/student/presentation/home/widgets/widgets.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail_screen.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/features/student/presentation/schedule/widgets/live_now_section.dart';
import 'package:study/features/student/presentation/widgets/widgets.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.userName,
    this.onDrawerTap,
    this.onNavigateToTab,
    this.onNotificationTap,
    this.hasUnreadNotifications = false,
  });

  final String? userName;
  final VoidCallback? onDrawerTap;
  final void Function(int tabIndex)? onNavigateToTab;
  // Shell truyền vào để badge theo unread_count server và refresh khi quay lại
  final VoidCallback? onNotificationTap;
  final bool hasUnreadNotifications;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Đổi key khi kéo làm mới → tạo lại cubit live, load lại danh sách
  int _liveReload = 0;

  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(const HomeStarted());
    context.read<AchievementBloc>().add(const AchievementStarted());
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final topSurfaceColor = isLight ? Colors.white : cs.surface;

    return Scaffold(
      backgroundColor: topSurfaceColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            StudentHomeTopBar(
              backgroundColor: topSurfaceColor,
              onDrawerTap: widget.onDrawerTap,
              hasUnreadNotifications: widget.hasUnreadNotifications,
              onNotificationTap:
                  widget.onNotificationTap ??
                  () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const NotificationScreen(),
                    ),
                  ),
              onAvatarTap: () => widget.onNavigateToTab?.call(4),
            ),
            Expanded(
              child: BlocConsumer<HomeBloc, HomeState>(
                listenWhen: (prev, curr) =>
                    curr is HomeSuccess && curr.classCourseNavigation != null,
                buildWhen: (prev, curr) {
                  if (prev is HomeSuccess && curr is HomeSuccess) {
                    return prev.continueLearning != curr.continueLearning ||
                        prev.scheduleItems != curr.scheduleItems ||
                        prev.assignments != curr.assignments;
                  }
                  return prev != curr;
                },
                listener: (context, state) {
                  if (state is HomeSuccess) {
                    _handleClassCourseNavigation(
                      context,
                      state.classCourseNavigation,
                    );
                  }
                },
                builder: (context, state) {
                  return switch (state) {
                    HomeInitial() || HomeInProgress() => const Center(
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                    HomeFailure(:final message) => _buildError(
                      context,
                      message,
                    ),
                    HomeSuccess() => _buildContent(context, state),
                  };
                },
              ),
            ),
          ],
        ),
      ),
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
              l10n.scheduleErrorLoadData,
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
                  context.read<HomeBloc>().add(const HomeStarted()),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgainButton),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, HomeSuccess state) {
    final activeScheduleId = _activeScheduleId(state.scheduleItems);
    final l10n = AppLocalizations.of(context)!;
    final firstName = _firstName(l10n, widget.userName);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<HomeBloc>().add(const HomeRefreshed());
        setState(() => _liveReload++);
        await Future<void>.delayed(const Duration(milliseconds: 600));
      },
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.md,
              AppSpacing.screenPadding,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting(l10n)}, $firstName',
                  style: tt.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.slate900,
                    letterSpacing: -0.5,
                  ),
                ),
                AppSpacing.vGap12,
                TodaySummary(
                  scheduleCount: state.scheduleItems.length,
                  assignmentCount: state.openAssignmentCount,
                ),
                AppSpacing.vGap16,
                // Buổi live đang diễn ra → vào lớp ngay (ẩn khi không có)
                LiveNowSection(key: ValueKey('home-live-$_liveReload')),
                if (state.continueLearning != null)
                  ContinueLearningCard(
                    enrollment: state.continueLearning!,
                    onContinueTap: () =>
                        _navigateToCourse(context, state.continueLearning!.id),
                  )
                else
                  ExploreCoursesCard(
                    onTap: () => widget.onNavigateToTab?.call(1),
                  ),
              ],
            ),
          ),
          CurvedSurfaceTray(
            child: _buildSections(context, state, activeScheduleId),
          ),
        ],
      ),
    );
  }

  Widget _buildSections(
    BuildContext context,
    HomeSuccess state,
    String? activeScheduleId,
  ) {
    final cs = Theme.of(context).colorScheme;
    final hasGoals = DailyGoalsStorage.instance
        .getGoals(DateTime.now())
        .isNotEmpty;

    // Build section widgets with hasData flag
    final sections =
        <({int order, bool hasData, Widget widget})>[
          // Schedule section
          (
            order: 0,
            hasData: state.scheduleItems.isNotEmpty,
            widget: _buildScheduleSection(context, state, activeScheduleId),
          ),
          // Daily goals section
          (
            order: 1,
            hasData: hasGoals,
            widget: _buildGoalsSection(context, cs),
          ),
          // Assignments section
          (
            order: 2,
            hasData: state.assignments.isNotEmpty,
            widget: _buildAssignmentsSection(context, state, cs),
          ),
          // Achievements section
          (
            order: 3,
            hasData: true, // Achievements always has stats
            widget: _buildAchievementsSection(context, cs),
          ),
        ]..sort((a, b) {
          if (a.hasData != b.hasData) return a.hasData ? -1 : 1;
          return a.order.compareTo(b.order);
        });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sections.map((s) => s.widget).toList(),
    );
  }

  Widget _buildScheduleSection(
    BuildContext context,
    HomeSuccess state,
    String? activeScheduleId,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: AppLocalizations.of(context)!.studentHomeScheduleTodayTitle,
          actionLabel: AppLocalizations.of(context)!.viewAll,
          onActionTap: () => widget.onNavigateToTab?.call(2),
        ),
        AppSpacing.vGap12,
        ScheduleTimeline(
          items: state.scheduleItems.map((item) {
            final subtitle =
                (item.instructorName != null && item.instructorName!.isNotEmpty)
                ? AppLocalizations.of(
                    context,
                  )!.studentScheduleTeacherShort(item.instructorName!)
                : (item.location != null && item.location!.isNotEmpty
                      ? item.location!
                      : AppLocalizations.of(
                          context,
                        )!.studentScheduleSelfStudyOnline);
            return ScheduleTimelineItemData(
              time: _formatTimeRange(item.startTime, item.endTime),
              title: item.title,
              subtitle: subtitle,
              type: _mapScheduleType(item.type),
              isActive: item.id == activeScheduleId,
              onTap: () => _onScheduleItemTap(context, item),
            );
          }).toList(),
        ),
        AppSpacing.vGap24,
      ],
    );
  }

  Widget _buildGoalsSection(BuildContext context, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: AppLocalizations.of(context)!.studentGoalsTodayTitle,
          iconColor: cs.secondary,
          actionLabel: AppLocalizations.of(context)!.viewAll,
          onActionTap: () => widget.onNavigateToTab?.call(2),
        ),
        AppSpacing.vGap12,
        HomeDailyGoalsCard(onTap: () => widget.onNavigateToTab?.call(2)),
        AppSpacing.vGap24,
      ],
    );
  }

  Widget _buildAssignmentsSection(
    BuildContext context,
    HomeSuccess state,
    ColorScheme cs,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: AppLocalizations.of(context)!.studentAssignmentsHomeTitle,
          iconColor: cs.tertiary,
          actionLabel: AppLocalizations.of(context)!.studentAssignmentsSeeAll,
          onActionTap: () => _openAllAssignments(context),
        ),
        AppSpacing.vGap12,
        AssignmentList(
          assignments: state.assignments,
          onItemTap: (assignment) => _openAssignment(context, assignment),
        ),
        AppSpacing.vGap24,
      ],
    );
  }

  Widget _buildAchievementsSection(BuildContext context, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: AppLocalizations.of(
            context,
          )!.studentHomeWeeklyAchievementsTitle,
          iconColor: cs.tertiary,
          actionLabel: AppLocalizations.of(context)!.viewAll,
          onActionTap: () => widget.onNavigateToTab?.call(3),
        ),
        AppSpacing.vGap12,
        BlocBuilder<AchievementBloc, AchievementState>(
          builder: (context, achievementState) {
            return switch (achievementState) {
              AchievementSuccess() => WeeklyAchievementCard(
                stats: achievementState.stats,
                earnedBadgeCount: achievementState.earnedBadges.length,
                onTap: () => widget.onNavigateToTab?.call(3),
              ),
              AchievementFailure() => AchievementPlaceholder(
                onTap: () => widget.onNavigateToTab?.call(3),
              ),
              _ => const AchievementLoadingCard(),
            };
          },
        ),
        AppSpacing.vGap24,
      ],
    );
  }

  Future<void> _onScheduleItemTap(
    BuildContext context,
    ScheduleItemModel item,
  ) async {
    if (item.lessonId != null) {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider(
            create: (_) =>
                diContainer<LessonBloc>()..add(LessonStarted(item.lessonId!)),
            child: LessonDetailScreen(courseId: item.courseId),
          ),
        ),
      );
    } else if (item.courseId != null) {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider(
            create: (_) =>
                diContainer<CourseDetailBloc>()
                  ..add(CourseDetailStarted(item.courseId!)),
            child: const CourseDetailScreen(),
          ),
        ),
      );
    } else if (item.classId != null) {
      context.read<HomeBloc>().add(HomeClassCourseRequested(item.classId!));
      return; // Navigation handled via BlocConsumer listener
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.scheduleOpenItem(item.title),
          ),
        ),
      );
      return;
    }
    // Refresh home data khi quay về
    if (context.mounted) {
      context.read<HomeBloc>().add(const HomeRefreshed());
    }
  }

  void _handleClassCourseNavigation(
    BuildContext context,
    ClassCourseNavigation? nav,
  ) {
    if (nav == null) return;

    final l10n = AppLocalizations.of(context)!;

    switch (nav) {
      case ClassCourseNavigationLoading():
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()),
        );
      case ClassCourseNavigationSuccess(:final enrollment):
        // Close loading dialog if open
        Navigator.of(context, rootNavigator: true).pop();
        context.read<HomeBloc>().add(const HomeClassCourseNavigationHandled());
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => BlocProvider(
              create: (_) =>
                  diContainer<CourseDetailBloc>()
                    ..add(CourseDetailStarted(enrollment.id)),
              child: const CourseDetailScreen(),
            ),
          ),
        ).then((_) {
          if (context.mounted) {
            context.read<HomeBloc>().add(const HomeRefreshed());
          }
        });
      case ClassCourseNavigationError(:final message):
        Navigator.of(context, rootNavigator: true).pop();
        context.read<HomeBloc>().add(const HomeClassCourseNavigationHandled());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message == 'course_not_found'
                  ? l10n.scheduleCourseNotFound
                  : l10n.scheduleNotEnrolled,
            ),
          ),
        );
    }
  }

  // Bài tập lớp nộp trên web → mở chi tiết (trạng thái nộp/chấm), không nhảy thẳng vào khoá
  Future<void> _openAssignment(
    BuildContext context,
    StudentAssignment assignment,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (pageContext) => StudentAssignmentDetailScreen(
          assignment: assignment,
          onOpenCourse: assignment.enrollmentId == null
              ? null
              : () => _navigateToCourse(pageContext, assignment.enrollmentId!),
        ),
      ),
    );
    if (context.mounted) {
      context.read<HomeBloc>().add(const HomeRefreshed());
    }
  }

  Future<void> _openAllAssignments(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              StudentAssignmentsCubit(diContainer<StudentRepository>())..load(),
          child: StudentAssignmentsScreen(
            onOpenAssignment: (ctx, a) => Navigator.push(
              ctx,
              MaterialPageRoute<void>(
                builder: (_) => StudentAssignmentDetailScreen(assignment: a),
              ),
            ),
          ),
        ),
      ),
    );
    if (context.mounted) {
      context.read<HomeBloc>().add(const HomeRefreshed());
    }
  }

  Future<void> _navigateToCourse(
    BuildContext context,
    String enrollmentId,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              diContainer<CourseDetailBloc>()
                ..add(CourseDetailStarted(enrollmentId)),
          child: const CourseDetailScreen(),
        ),
      ),
    );
    // Refresh home data khi quay về
    if (context.mounted) {
      context.read<HomeBloc>().add(const HomeRefreshed());
    }
  }

  String _formatTimeRange(DateTime start, DateTime end) {
    return '${_formatTime(start)} - ${_formatTime(end)}';
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  ScheduleItemType _mapScheduleType(String type) {
    return switch (type.toLowerCase()) {
      'livestream' => ScheduleItemType.livestream,
      'quiz' => ScheduleItemType.quiz,
      'deadline' => ScheduleItemType.deadline,
      _ => ScheduleItemType.video,
    };
  }

  String? _activeScheduleId(List<ScheduleItemModel> items) {
    final now = DateTime.now();
    ScheduleItemModel? current;
    ScheduleItemModel? next;

    for (final item in items) {
      final isCurrent =
          !item.startTime.isAfter(now) && item.endTime.isAfter(now);
      if (isCurrent &&
          (current == null || item.startTime.isBefore(current.startTime))) {
        current = item;
      } else if (item.startTime.isAfter(now) &&
          (next == null || item.startTime.isBefore(next.startTime))) {
        next = item;
      }
    }

    return current?.id ?? next?.id;
  }

  String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 11) return l10n.goodMorning;
    if (hour < 18) return l10n.goodAfternoon;
    return l10n.goodEvening;
  }

  String _firstName(AppLocalizations l10n, String? name) {
    final normalized = name?.trim();
    if (normalized == null || normalized.isEmpty) {
      return l10n.studentHomeGreetingFallbackName;
    }
    return normalized.split(RegExp(r'\s+')).last;
  }
}
