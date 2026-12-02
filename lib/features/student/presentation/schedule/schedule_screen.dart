import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/attendance/student_attendance_cubit.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/grades/student_grades_cubit.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/schedule/schedule_bloc.dart';
import 'package:study/features/student/bloc/schedule/schedule_event.dart';
import 'package:study/features/student/bloc/schedule/schedule_state.dart';
import 'package:study/features/student/data/models/schedule_item_model.dart';
import 'package:study/features/student/presentation/attendance/student_attendance_screen.dart';
import 'package:study/features/student/presentation/grades/student_grades_screen.dart';
import 'package:study/features/student/presentation/home/widgets/schedule_timeline.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail_screen.dart';
import 'package:study/features/student/presentation/schedule/widgets/widgets.dart';
import 'package:study/features/student/presentation/widgets/widgets.dart';
import 'package:study/features/student/repository/student_records_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  // Đổi key khi kéo làm mới → load lại danh sách live
  int _liveReload = 0;

  @override
  void initState() {
    super.initState();
    context.read<ScheduleBloc>().add(const ScheduleStarted());
  }

  void _openGrades(BuildContext context) {
    final repository = diContainer<StudentRecordsRepository>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RepositoryProvider.value(
          value: repository,
          child: BlocProvider(
            create: (_) => StudentGradesCubit(repository)..load(),
            child: const StudentGradesScreen(),
          ),
        ),
      ),
    );
  }

  void _openAttendance(BuildContext context) {
    final repository = diContainer<StudentRecordsRepository>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => StudentAttendanceCubit(repository)..load(),
          child: const StudentAttendanceScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.surfaceBg,
      body: BlocConsumer<ScheduleBloc, ScheduleState>(
        listenWhen: (prev, curr) =>
            curr is ScheduleSuccess && curr.classCourseNavigation != null,
        listener: (context, state) {
          if (state is ScheduleSuccess) {
            _handleClassCourseNavigation(context, state.classCourseNavigation);
          }
        },
        builder: (context, state) {
          final bottomInset = MediaQuery.paddingOf(context).bottom;
          return RefreshIndicator(
            // Chỉ kéo làm mới khi đã có lịch (giữ hành vi cũ)
            notificationPredicate: (notification) =>
                state is ScheduleSuccess && notification.depth == 0,
            onRefresh: () async {
              context.read<ScheduleBloc>().add(const ScheduleStarted());
              setState(() => _liveReload++);
              await Future<void>.delayed(const Duration(milliseconds: 600));
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(context, state)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(child: _buildQuickLinks(context)),
                ),
                ...switch (state) {
                  ScheduleInitial() || ScheduleInProgress() => [
                    const SliverPadding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      sliver: SliverToBoxAdapter(child: LoadingSchedule()),
                    ),
                  ],
                  ScheduleFailure() => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppStateView(
                        icon: Icons.sync_problem_rounded,
                        isError: true,
                        title: AppLocalizations.of(
                          context,
                        )!.studentScheduleLoadError,
                        actionLabel: AppLocalizations.of(
                          context,
                        )!.tryAgainButton,
                        onAction: () => context.read<ScheduleBloc>().add(
                          const ScheduleStarted(),
                        ),
                      ),
                    ),
                  ],
                  ScheduleSuccess() => [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        AppSpacing.xxl + bottomInset,
                      ),
                      sliver: SliverList.list(
                        children: _buildContent(context, state),
                      ),
                    ),
                  ],
                },
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ScheduleState state) {
    final l10n = AppLocalizations.of(context)!;
    return StudentTabHeader(
      title: l10n.studentScheduleTitle,
      bottom: state is ScheduleSuccess
          ? _HeaderStrip(
              stats: [
                AppStat(
                  value:
                      '${state.currentMonth.month}/${state.currentMonth.year}',
                  label: l10n.studentScheduleStripMonth,
                ),
                AppStat(
                  value: '${state.eventDates.length}',
                  label: l10n.studentScheduleStripEventDays,
                ),
                AppStat(
                  value: '${state.selectedDateItems.length}',
                  label: l10n.studentScheduleStripDayActivities,
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildQuickLinks(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppButton(
            label: l10n.studentGradesTitle,
            icon: Icons.school_outlined,
            variant: AppButtonVariant.secondary,
            onPressed: () => _openGrades(context),
          ),
        ),
        AppSpacing.hGap8,
        Expanded(
          child: AppButton(
            label: l10n.studentAttendanceTitle,
            icon: Icons.fact_check_outlined,
            variant: AppButtonVariant.secondary,
            onPressed: () => _openAttendance(context),
          ),
        ),
        AppSpacing.hGap8,
        SizedBox.square(
          dimension: AppButton.height,
          child: IconButton.filledTonal(
            tooltip: l10n.studentScheduleTodayBadge,
            style: IconButton.styleFrom(
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            onPressed: () {
              context.read<ScheduleBloc>().add(
                ScheduleDateSelected(DateTime.now()),
              );
            },
            icon: const Icon(Icons.today_rounded),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildContent(BuildContext context, ScheduleSuccess state) {
    return [
      // Buổi học đang diễn ra → nút vào lớp trực tiếp (ẩn khi không có)
      LiveNowSection(key: ValueKey('schedule-live-$_liveReload')),

      // Lịch tháng: thẻ duy nhất của màn
      CalendarWidget(
        currentMonth: state.currentMonth,
        selectedDate: state.selectedDate,
        eventDates: state.eventDates,
        onDateSelected: (date) {
          context.read<ScheduleBloc>().add(ScheduleDateSelected(date));
        },
        onMonthChanged: (month) {
          context.read<ScheduleBloc>().add(ScheduleMonthChanged(month));
        },
      ),
      AppSpacing.vGap24,

      // Tiêu đề ngày được chọn
      SelectedDateHeader(
        selectedDate: state.selectedDate,
        itemCount: state.selectedDateItems.length,
      ),
      AppSpacing.vGap8,

      // Ca học trong ngày
      if (state.isLoadingDay)
        const LoadingSchedule()
      else if (state.selectedDateItems.isEmpty)
        const FreeDay()
      else
        ScheduleTimeline(
          items: state.selectedDateItems.map((item) {
            final hasInstructor =
                item.instructorName != null && item.instructorName!.isNotEmpty;
            final hasLocation =
                item.location != null && item.location!.isNotEmpty;
            final subtitle = hasInstructor
                ? AppLocalizations.of(
                    context,
                  )!.studentScheduleTeacherShort(item.instructorName!)
                : (hasLocation
                      ? item.location!
                      : AppLocalizations.of(
                          context,
                        )!.studentScheduleSelfStudyOnline);
            return ScheduleTimelineItemData(
              time: _formatTimeRange(item.startTime, item.endTime),
              title: item.title,
              subtitle: subtitle,
              type: _mapScheduleType(item.type),
              isActive: _isCurrentOrNext(item.startTime, item.endTime),
              onTap: () => _onScheduleItemTap(context, item),
            );
          }).toList(),
        ),

      AppSpacing.vGap24,

      // Mục tiêu hàng ngày
      DailyGoalsSection(date: state.selectedDate),
    ];
  }

  void _onScheduleItemTap(BuildContext context, ScheduleItemModel item) {
    if (item.lessonId != null) {
      Navigator.push(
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
      Navigator.push(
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
      context.read<ScheduleBloc>().add(
        ScheduleClassCourseRequested(item.classId!),
      );
    }
  }

  void _handleClassCourseNavigation(
    BuildContext context,
    ScheduleClassCourseNavigation? nav,
  ) {
    if (nav == null) return;

    switch (nav) {
      case ScheduleClassCourseNavigationLoading():
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()),
        );
      case ScheduleClassCourseNavigationSuccess(:final enrollment):
        Navigator.of(context, rootNavigator: true).pop();
        context.read<ScheduleBloc>().add(
          const ScheduleClassCourseNavigationHandled(),
        );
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
        );
      case ScheduleClassCourseNavigationError(:final message):
        Navigator.of(context, rootNavigator: true).pop();
        context.read<ScheduleBloc>().add(
          const ScheduleClassCourseNavigationHandled(),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message == 'course_not_found'
                  ? AppLocalizations.of(
                      context,
                    )!.studentScheduleClassCourseNotFound
                  : AppLocalizations.of(
                      context,
                    )!.studentScheduleClassCourseNotEnrolled,
            ),
          ),
        );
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

  bool _isCurrentOrNext(DateTime start, DateTime end) {
    final now = DateTime.now();
    return !start.isAfter(now) && end.isAfter(now);
  }
}

/// Dải số liệu trong dải màu header: chữ/vạch theo màu trên dải.
/// Không cuộn ngang để màn chỉ có một Scrollable.
class _HeaderStrip extends StatelessWidget {
  const _HeaderStrip({required this.stats});

  final List<AppStat> stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onBand = context.tokens.onRoleBand(AppRole.student, scheme);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Theme(
        data: theme.copyWith(
          colorScheme: scheme.copyWith(
            onSurfaceVariant: onBand.withValues(alpha: 0.8),
            outlineVariant: onBand.withValues(alpha: 0.24),
          ),
        ),
        child: AppStatStrip(
          stats: [
            for (final stat in stats)
              AppStat(value: stat.value, label: stat.label, color: onBand),
          ],
        ),
      ),
    );
  }
}
