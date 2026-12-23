import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/home/teacher_home_cubit.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_todo_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_row.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_absence_requests_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_home_repository.dart';
import 'package:study/features/teacher/repository/teacher_home_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/widgets/widgets.dart';

class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({
    super.key,
    required this.api,
    required this.organizationId,
    required this.workplaceLabel,
    required this.onSchedule,
    required this.onClasses,
    required this.onCourses,
    this.greetingName,
    this.onTodoCounts,
  });
  final TeacherApi api;
  final String? organizationId;
  final String workplaceLabel;
  final VoidCallback onSchedule;
  final VoidCallback onClasses;
  final VoidCallback onCourses;
  final String? greetingName;

  /// Báo số việc bài tập mới cho badge menu sau khi rời màn Việc bài tập.
  final ValueChanged<TeacherTodoCount>? onTodoCounts;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherHomeCubit(
      home: teacherRepo<TeacherHomeRepository>(
        api,
        TeacherHomeRepositoryImpl.new,
      ),
      requests: teacherRepo<TeacherRequestsRepository>(
        api,
        TeacherRequestsRepositoryImpl.new,
      ),
      todo: teacherRepo<TeacherAssignmentTodoRepository>(
        api,
        TeacherAssignmentTodoRepositoryImpl.new,
      ),
      organizationId: organizationId,
    )..load(),
    child: _TeacherHomeView(screen: this),
  );
}

class _TeacherHomeView extends StatelessWidget {
  const _TeacherHomeView({required this.screen});
  final TeacherHomeScreen screen;

  /// Quay về từ màn con → tải lại (giữ nội dung + thanh tiến độ).
  void _reload(BuildContext context, TeacherHomeCubit cubit) {
    if (context.mounted) unawaited(cubit.refresh());
  }

  Future<void> _todo(BuildContext context) async {
    final cubit = context.read<TeacherHomeCubit>();
    await teacherPush<void>(
      context,
      TeacherAssignmentTodoScreen(
        api: screen.api,
        organizationId: screen.organizationId,
        onCounts: (counts) {
          cubit.todoCountsChanged(counts);
          screen.onTodoCounts?.call(counts);
        },
      ),
    );
  }

  Future<void> _session(BuildContext context, TeacherOccurrence session) async {
    if (teacherSessionLockedTap(context, session)) return;
    final cubit = context.read<TeacherHomeCubit>();
    await teacherPush<Object?>(
      context,
      TeacherSessionScreen(
        api: screen.api,
        classId: session.classId,
        sessionId: session.sessionId,
        occurrence: session,
        workplaceLabel: screen.workplaceLabel,
      ),
    );
    if (context.mounted) _reload(context, cubit);
  }

  Future<void> _attendance(
    BuildContext context,
    TeacherOccurrence session,
  ) async {
    // Buổi chưa sinh session_id → mở chi tiết buổi để tạo trước
    if (session.sessionId == null) return _session(context, session);
    if (teacherSessionLockedTap(context, session)) return;
    final cubit = context.read<TeacherHomeCubit>();
    await teacherPush<Object?>(
      context,
      TeacherAttendanceScreen(
        api: screen.api,
        classId: session.classId,
        sessionId: session.sessionId!,
        title: session.classData.name,
      ),
    );
    if (context.mounted) _reload(context, cubit);
  }

  Future<void> _live(BuildContext context, String id) async {
    final cubit = context.read<TeacherHomeCubit>();
    await teacherPush<Object?>(
      context,
      TeacherLiveSessionScreen(api: screen.api, sessionId: id),
    );
    if (context.mounted) _reload(context, cubit);
  }

  Future<void> _absence(BuildContext context) async {
    final cubit = context.read<TeacherHomeCubit>();
    await teacherPush<void>(
      context,
      TeacherAbsenceRequestsScreen(api: screen.api),
    );
    if (context.mounted) _reload(context, cubit);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TeacherHomeCubit>();

    return RefreshIndicator(
      // Giống bản cũ: thả tay là xong, tiến độ hiện bằng thanh trên nội dung
      onRefresh: () async => unawaited(cubit.refresh()),
      child: BlocBuilder<TeacherHomeCubit, TeacherHomeState>(
        builder: (context, state) => TeacherLoadView<TeacherHomeData>(
          state: state.load,
          onRetry: cubit.load,
          builder: (context, data) => _content(context, data, state.todoFresh),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    TeacherHomeData data,
    TeacherTodoCount? todoFresh,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final sessions = data.sessions;
    final todoCounts = todoFresh ?? data.todo;
    final todoBadge = todoCounts?.badgeCount ?? 0;
    if (sessions.isEmpty &&
        data.pending.isEmpty &&
        data.lives.isEmpty &&
        todoBadge == 0) {
      return ListView(
        children: [
          const SizedBox(height: AppSpacing.xxl),
          AppStateView(
            icon: Icons.event_available_outlined,
            title: l10n.teacherHomeEmptyTitle,
            actionLabel: l10n.teacherHomeEmptyAction,
            onAction: screen.onSchedule,
          ),
        ],
      );
    }
    final active = sessions.where((s) => s.status != 'cancelled').toList();
    // Hết giờ mà chưa đủ điểm danh: BE tự completed lúc hết giờ nên
    // dựa vào attendance_complete; bỏ buổi mình chỉ là trợ giảng
    final unmarked = active
        .where(
          (s) =>
              teacherOccurrenceEnd(s).isBefore(now) &&
              s.json['attendance_complete'] != true &&
              s.json['student_count'] != 0 &&
              s.json['teacher_role'] != 'assistant',
        )
        .toList();
    final upcoming = active
        .where(
          (s) =>
              s.status != 'completed' &&
              (s.status == 'in_progress' ||
                  !teacherOccurrenceEnd(s).isBefore(now)),
        )
        .toList();
    // Buổi nổi bật trên dòng thời gian: đang dạy, không thì buổi kế tiếp
    final featured = upcoming.isEmpty
        ? null
        : upcoming.firstWhere(
            (s) => s.status == 'in_progress',
            orElse: () => upcoming.first,
          );
    final overlap = <TeacherOccurrence>{};
    for (var i = 0; i < active.length; i++) {
      for (var j = i + 1; j < active.length; j++) {
        if (active[j].start.compareTo(active[i].end) < 0 &&
            active[j].end.compareTo(active[i].start) > 0) {
          overlap
            ..add(active[i])
            ..add(active[j]);
        }
      }
    }
    final tasks = _urgentTasks(context, l10n, todoCounts, data, unmarked);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (data.lives.isNotEmpty)
          TeacherSection(
            title: l10n.teacherLiveOnAir,
            children: [
              for (final e in data.lives)
                AppListRow(
                  key: Key('teacher_home_live_${e['id']}'),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  leading: Icon(
                    Icons.videocam_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: '${e['title'] ?? ''}',
                  subtitle: e['class_name'] as String?,
                  showChevron: true,
                  onTap: () => _live(context, '${e['id']}'),
                ),
            ],
          ),
        if (tasks.isNotEmpty)
          TeacherSection(
            title: l10n.teacherHomeTodo,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: _urgentCard(context, l10n, tasks),
              ),
            ],
          ),
        TeacherSection(
          title: active.isEmpty
              ? l10n.teacherHomeTodaySchedule
              : l10n.teacherHomeTeachingToday(active.length),
          actionLabel: l10n.teacherHomeViewSchedule,
          onAction: screen.onSchedule,
          children: [
            if (active.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(l10n.teacherHomeNoSessionToday),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: DayTimeline(
                  key: const Key('teacher_home_timeline'),
                  entries: [
                    for (final s in active)
                      _timelineEntry(
                        context,
                        l10n,
                        s,
                        now: now,
                        featured: identical(s, featured),
                        overlap: overlap.contains(s),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Một buổi trên dòng thời gian: buổi đang dạy (hoặc buổi kế tiếp nếu
  /// chưa có buổi nào đang dạy) là thẻ có nút Điểm danh, còn lại là dòng gọn.
  DayTimelineEntry _timelineEntry(
    BuildContext context,
    AppLocalizations l10n,
    TeacherOccurrence s, {
    required DateTime now,
    required bool featured,
    required bool overlap,
  }) {
    final live = s.status == 'in_progress';
    if (featured) {
      return DayTimelineEntry(
        time: s.start,
        state: live ? DayTimelineState.live : DayTimelineState.upcoming,
        child: DayTimelineLiveCard(
          key: const Key('teacher_home_next'),
          status: live
              ? l10n.homeTimelineLiveUntil(s.end)
              : '${l10n.teacherHomeNextSession.toUpperCase()} · '
                    '${s.start}–${s.end}',
          title: s.classData.name,
          subtitle: s.topic.isEmpty ? null : s.topic,
          actionLabel: l10n.teacherHomeTakeAttendance,
          onAction: () => _attendance(context, s),
          onTap: () => _session(context, s),
        ),
      );
    }
    final done =
        !live &&
        (s.status == 'completed' || teacherOccurrenceEnd(s).isBefore(now));
    final subtitle = [
      if (s.topic.isNotEmpty) s.topic,
      if (done) teacherStatus(s.status, l10n: l10n),
    ].join(' · ');
    return DayTimelineEntry(
      time: s.start,
      state: done
          ? DayTimelineState.done
          : live
          ? DayTimelineState.live
          : DayTimelineState.upcoming,
      child: DayTimelineRow(
        title: s.classData.name,
        subtitle: subtitle.isEmpty ? null : subtitle,
        muted: done,
        trailing: overlap
            ? TeacherStatus(l10n.teacherHomeOverlap, tone: TeacherTone.warning)
            : null,
        onTap: () => _session(context, s),
      ),
    );
  }

  /// Việc cần xử lý theo thứ tự gấp: quá hạn > gia hạn chờ duyệt >
  /// treo chấm > chờ chốt điểm > buổi chưa điểm danh > đơn xin vắng.
  List<_UrgentTask> _urgentTasks(
    BuildContext context,
    AppLocalizations l10n,
    TeacherTodoCount? c,
    TeacherHomeData data,
    List<TeacherOccurrence> unmarked,
  ) {
    void todo() => _todo(context);
    final tasks = <_UrgentTask>[
      if (c != null && c.badgeCount > 0) ...[
        if (c.overdue > 0)
          _UrgentTask(
            count: c.overdue,
            title: l10n.teacherTodoSumOverdue(c.overdue),
            subtitle: l10n.teacherTodoOverdueHint,
            tone: UrgentTaskTone.danger,
            overdue: true,
            todo: true,
            onTap: todo,
          ),
        if (c.extensions > 0)
          _UrgentTask(
            count: c.extensions,
            title: l10n.teacherTodoSumExtensions(c.extensions),
            subtitle: l10n.teacherTodoExtensionHint,
            tone: UrgentTaskTone.warning,
            todo: true,
            onTap: todo,
          ),
        if (c.stuck > 0)
          _UrgentTask(
            count: c.stuck,
            title: l10n.teacherTodoSumStuck(c.stuck),
            subtitle: l10n.teacherTodoUngradedHint,
            todo: true,
            onTap: todo,
          ),
        if (c.awaiting > 0)
          _UrgentTask(
            count: c.awaiting,
            title: l10n.teacherTodoSumAwaiting(c.awaiting),
            subtitle: l10n.teacherTodoFinalizeHint,
            todo: true,
            onTap: todo,
          ),
      ],
    ];
    // Badge > 0 nhưng không rơi vào 4 nhóm trên → vẫn còn một dòng chung
    if (tasks.isEmpty && c != null && c.badgeCount > 0) {
      tasks.add(
        _UrgentTask(
          count: c.badgeCount,
          title: l10n.teacherTodoTitle,
          subtitle: teacherTodoSummary(l10n, c),
          todo: true,
          onTap: todo,
        ),
      );
    }
    return tasks..addAll([
      for (final s in unmarked)
        _UrgentTask(
          count: 1,
          title: l10n.teacherHomeAttendanceFor(s.classData.name),
          subtitle: l10n.teacherHomeSessionEnded(s.start),
          tone: UrgentTaskTone.danger,
          onTap: () => _attendance(context, s),
        ),
      if (data.pending.isNotEmpty)
        _UrgentTask(
          count: data.pending.length,
          title: l10n.teacherHomeAbsenceCount(data.pending.length),
          subtitle: {for (final r in data.pending) r.className}.join(', '),
          tone: UrgentTaskTone.warning,
          onTap: () => _absence(context),
        ),
    ]);
  }

  Widget _urgentCard(
    BuildContext context,
    AppLocalizations l10n,
    List<_UrgentTask> tasks,
  ) {
    final first = tasks.first;
    final rest = tasks.skip(1).toList();
    final restTodo = rest.where((t) => t.todo).isNotEmpty;
    return UrgentTaskCard(
      key: const Key('teacher_home_urgent'),
      label: first.overdue ? l10n.homeDoFirstOverdue : l10n.homeDoFirst,
      title: first.title,
      subtitle: first.subtitle,
      tone: first.tone,
      actionLabel: l10n.homeActionView,
      onAction: first.onTap,
      restSummary: rest.isEmpty
          ? null
          : l10n.homeRestTasks(
              rest.fold(0, (sum, t) => sum + t.count),
              rest.map((t) => t.title).join(', '),
            ),
      // Còn việc bài tập → mở danh sách Việc bài tập; không thì mở việc kế
      onRestTap: rest.isEmpty
          ? null
          : restTodo
          ? () => _todo(context)
          : rest.first.onTap,
    );
  }
}

/// Một việc trong thẻ "Cần xử lý".
class _UrgentTask {
  const _UrgentTask({
    required this.count,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.tone = UrgentTaskTone.neutral,
    this.overdue = false,
    this.todo = false,
  });
  final int count;
  final String title;
  final String? subtitle;
  final UrgentTaskTone tone;
  final VoidCallback onTap;

  /// Nhãn "LÀM TRƯỚC · QUÁ HẠN".
  final bool overdue;

  /// Thuộc màn Việc bài tập.
  final bool todo;
}
