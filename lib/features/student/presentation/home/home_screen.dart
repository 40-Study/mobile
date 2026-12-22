import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/streak/streak_repository.dart';
import 'package:study/features/student/presentation/assignments/student_assignment_detail_screen.dart';
import 'package:study/features/student/presentation/assignments/student_assignments_screen.dart';
import 'package:study/features/student/presentation/home/widgets/widgets.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail_screen.dart';
import 'package:study/features/student/presentation/schedule/daily_goals_screen.dart';
import 'package:study/features/student/presentation/streak/learning_streak_section.dart';
import 'package:study/features/student/presentation/streak/streak_sheet.dart';
import 'package:study/features/student/presentation/widgets/widgets.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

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
  // Tăng khi kéo làm mới → tạo lại cubit live
  int _liveReload = 0;

  // Chuỗi ngày học cho dòng "sắp đứt"; null = chưa có/lỗi/không phải học viên
  LearningStreak? _learning;
  int _learningRequest = 0;

  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(const HomeStarted());
    context.read<AchievementBloc>().add(const AchievementStarted());
    unawaited(_loadLearningStreak());
  }

  Future<void> _loadLearningStreak() async {
    // Preview/test không đăng ký Dio thì bỏ qua dòng nhắc
    if (!diContainer.isRegistered<Dio>()) return;
    final token = ++_learningRequest;
    final result = await StreakRepository(diContainer<Dio>()).learning();
    if (!mounted || token != _learningRequest) return;
    setState(() => _learning = result.valueOrNull);
  }

  // Sheet chuỗi + "Học ngay": khoá đang học dở, không có thì tab Học tập
  Future<void> _openStreak(BuildContext context) async {
    final state = context.read<HomeBloc>().state;
    final enrollment = state is HomeSuccess ? state.continueLearning : null;
    await openStreakSheet(
      context,
      onStudyNow: () {
        if (!context.mounted) return;
        if (enrollment != null) {
          _navigateToCourse(context, enrollment.id);
        } else {
          widget.onNavigateToTab?.call(1);
        }
      },
    );
    if (mounted) unawaited(_loadLearningStreak());
  }

  // Mở màn mục tiêu hôm nay, quay về thì vẽ lại dòng mục tiêu
  Future<void> _openDailyGoals(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DailyGoalsScreen(date: DateTime.now()),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Nền canvas chung cho mọi tab student
      backgroundColor: context.surfaceBg,
      body: BlocConsumer<HomeBloc, HomeState>(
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
            _handleClassCourseNavigation(context, state.classCourseNavigation);
          }
        },
        builder: (context, state) {
          return switch (state) {
            HomeInitial() ||
            HomeInProgress() => _buildFrame(context, const [_HomeSkeleton()]),
            HomeFailure() => _buildError(context),
            HomeSuccess() => _buildContent(context, state),
          };
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StudentTabHeader(
      eyebrow: _greeting(l10n),
      title: l10n.studentHomeGreetingTitle(_firstName(l10n, widget.userName)),
      onMenuTap: widget.onDrawerTap,
      onNotificationTap: widget.onNotificationTap,
      // Chủ đề mùa: cảnh + Owly chỉ ở tab Trang chủ
      showSeasonScene: true,
    );
  }

  /// Header + nội dung cuộn (loading / success).
  Widget _buildFrame(BuildContext context, List<Widget> children) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildHeader(context)),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Không in message kỹ thuật ra màn, chỉ câu l10n + Thử lại
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHeader(context)),
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppStateView(
            icon: Icons.sync_problem_rounded,
            isError: true,
            title: l10n.scheduleErrorLoadData,
            actionLabel: l10n.tryAgainButton,
            onAction: () => context.read<HomeBloc>().add(const HomeStarted()),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, HomeSuccess state) {
    // Đổi key khi kéo làm mới → tạo lại cubit live
    return BlocProvider<StudentLiveSessionsCubit>(
      key: ValueKey('home-live-$_liveReload'),
      create: (_) => diContainer<StudentLiveSessionsCubit>()..load(),
      child: BlocBuilder<StudentLiveSessionsCubit, StudentLiveSessionsState>(
        builder: (context, live) => RefreshIndicator(
          onRefresh: () async {
            context.read<HomeBloc>().add(const HomeRefreshed());
            setState(() => _liveReload++);
            unawaited(_loadLearningStreak());
            await Future<void>.delayed(const Duration(milliseconds: 600));
          },
          child: _buildFrame(context, _buildSections(context, state, live)),
        ),
      ),
    );
  }

  List<Widget> _buildSections(
    BuildContext context,
    HomeSuccess state,
    StudentLiveSessionsState live,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final active = _activeScheduleItem(state.scheduleItems);
    final now = DateTime.now();

    // Thẻ nổi bật theo lúc: live → buổi kế tiếp → học tiếp
    final Widget hero;
    var heroIsContinue = false;
    if (live.sessions.isNotEmpty) {
      hero = HomeLiveHighlight(sessions: live.sessions);
    } else if (active != null) {
      hero = HomeSessionHighlight(
        item: active,
        isOngoing: !active.startTime.isAfter(now),
        onOpen: () => _onScheduleItemTap(context, active),
      );
    } else {
      heroIsContinue = true;
      hero = _continueWidget(context, state, compact: false);
    }

    var index = 0;
    Widget section(
      String title,
      Widget child, {
      String? actionLabel,
      VoidCallback? onAction,
    }) => AppEntrance(
      index: ++index,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionTitle(
              title: title,
              actionLabel: actionLabel,
              onAction: onAction,
            ),
            child,
          ],
        ),
      ),
    );

    final learning = _learning;
    return [
      if (learning != null && learning.atRisk)
        LearningStreakAtRiskRow(
          streak: learning,
          onTap: () => _openStreak(context),
        ),
      TodaySummary(
        scheduleCount: state.scheduleItems.length,
        assignmentCount: state.openAssignmentCount,
        inline: true,
      ),
      AppSpacing.vGap12,
      if (live.status == StudentLiveSessionsStatus.failure)
        HomeLiveErrorLine(
          onRetry: () => context.read<StudentLiveSessionsCubit>().load(),
        ),
      AppEntrance(child: hero),
      if (!heroIsContinue)
        section(
          l10n.continueLearning,
          _continueWidget(context, state, compact: true),
        ),
      section(
        l10n.studentHomeDueSoonTitle,
        AssignmentList(
          assignments: state.assignments,
          onItemTap: (assignment) => _openAssignment(context, assignment),
        ),
        actionLabel: l10n.studentAssignmentsSeeAll,
        onAction: () => _openAllAssignments(context),
      ),
      if (state.scheduleItems.isNotEmpty)
        section(
          l10n.studentHomeScheduleTodayTitle,
          HomeScheduleRows(
            items: state.scheduleItems,
            activeId: active?.id,
            onTap: (item) => _onScheduleItemTap(context, item),
          ),
          actionLabel: l10n.viewAll,
          onAction: () => widget.onNavigateToTab?.call(2),
        ),
      section(
        l10n.studentGoalsTodayTitle,
        HomeGoalRows(onTap: () => widget.onNavigateToTab?.call(2)),
        actionLabel: l10n.viewAll,
        onAction: () => _openDailyGoals(context),
      ),
      section(
        l10n.studentHomeWeeklyAchievementsTitle,
        _buildWeek(context),
        actionLabel: l10n.viewAll,
        onAction: () => widget.onNavigateToTab?.call(3),
      ),
    ];
  }

  /// Học tiếp: khoá đang học dở, chưa có thì gợi ý khám phá khoá học.
  Widget _continueWidget(
    BuildContext context,
    HomeSuccess state, {
    required bool compact,
  }) {
    final enrollment = state.continueLearning;
    if (enrollment == null) {
      return ExploreCoursesCard(
        compact: compact,
        onTap: () => widget.onNavigateToTab?.call(1),
      );
    }
    return ContinueLearningCard(
      enrollment: enrollment,
      compact: compact,
      onContinueTap: () => _navigateToCourse(context, enrollment.id),
    );
  }

  Widget _buildWeek(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void openAchievements() => widget.onNavigateToTab?.call(3);
    return BlocBuilder<AchievementBloc, AchievementState>(
      builder: (context, achievementState) {
        return switch (achievementState) {
          AchievementSuccess() => HomeWeekStrip(
            stats: achievementState.stats,
            earnedBadgeCount: achievementState.earnedBadges.length,
            onTap: openAchievements,
            onStreakTap: () => _openStreak(context),
          ),
          AchievementFailure() => AppListRow(
            padding: AppSpacing.paddingVerticalMd,
            onTap: openAchievements,
            leading: const AppIconBadge(Icons.emoji_events_rounded),
            title: l10n.studentHomeAchievementPlaceholderTitle,
            subtitle: l10n.studentHomeAchievementPlaceholderSubtitle,
          ),
          _ => const Padding(
            padding: AppSpacing.paddingVerticalMd,
            child: AppSkeleton(height: AppSpacing.xl),
          ),
        };
      },
    );
  }

  Future<void> _onScheduleItemTap(
    BuildContext context,
    ScheduleItemModel item,
  ) async {
    if (item.lessonId != null && item.courseId != null) {
      // Đi qua course detail để bài học có index/total/next đúng
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider(
            create: (_) =>
                diContainer<CourseDetailBloc>()
                  ..add(CourseDetailStarted(item.courseId!)),
            child: CourseDetailScreen(initialLessonId: item.lessonId),
          ),
        ),
      );
    } else if (item.lessonId != null) {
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
            onOpenAssignment: (ctx, a) async {
              await Navigator.push(
                ctx,
                MaterialPageRoute<void>(
                  builder: (_) => StudentAssignmentDetailScreen(assignment: a),
                ),
              );
              if (ctx.mounted) await ctx.read<StudentAssignmentsCubit>().load();
            },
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

  /// Buổi đang diễn ra, không có thì buổi sắp tới gần nhất.
  ScheduleItemModel? _activeScheduleItem(List<ScheduleItemModel> items) {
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

    return current ?? next;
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

/// Khung xương khi tải: thẻ nổi bật + vài dòng.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSkeleton(height: AppSpacing.md),
        AppSpacing.vGap12,
        const AppSkeleton(height: AppSpacing.section * 2, radius: AppRadius.lg),
        for (var i = 0; i < 5; i++) ...[
          AppSpacing.vGap24,
          const AppSkeleton(height: AppSpacing.xxxl, radius: AppRadius.md),
        ],
      ],
    );
  }
}

/// Tiêu đề khối + action phụ; action co lại khi chữ lớn để không tràn.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            // Không Flexible: chia flex đẩy action ra giữa
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.45,
              ),
              child: TextButton(
                onPressed: onAction,
                child: Text(
                  actionLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
