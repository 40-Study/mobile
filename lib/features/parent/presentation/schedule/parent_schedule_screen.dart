import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/attendance/child_attendance_cubit.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_event.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_state.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_cubit.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_state.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/home/widgets/parent_no_child_view.dart';
import 'package:study/features/parent/presentation/schedule/parent_session_detail_screen.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekly_timetable_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/parent_schedule_repository_impl.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tab Lịch học phụ huynh (header + chọn con do ParentTopBar của shell vẽ).
///
/// Đầu màn: lối nhanh Chuyên cần / Xin phép nghỉ; dải tuần; buổi từ ngày
/// chọn tới hết tuần theo ngày; thời khoá biểu lặp tuần ở dưới.
class ParentScheduleScreen extends StatefulWidget {
  const ParentScheduleScreen({super.key});

  @override
  State<ParentScheduleScreen> createState() => _ParentScheduleScreenState();
}

class _ParentScheduleScreenState extends State<ParentScheduleScreen> {
  @override
  void initState() {
    super.initState();
    // Có scope → tải đúng con đang chọn, bỏ lần tải "tất cả" thừa
    final childId = context.read<ParentChildScopeCubit?>()?.state.singleChildId;
    context.read<ParentScheduleBloc>().add(
      ParentScheduleStarted(childId: childId),
    );
  }

  @override
  Widget build(BuildContext context) {
    const view = _ScheduleView();
    // Chưa đăng ký DI (test cũ) => bỏ khối thời khoá biểu
    if (!diContainer.isRegistered<ParentScheduleTimetableRepository>()) {
      return view;
    }
    return BlocProvider(
      create: (_) => ParentTimetableCubit(
        diContainer<ParentScheduleTimetableRepository>(),
      ),
      child: BlocListener<ParentScheduleBloc, ParentScheduleState>(
        // Chỉ tải khi danh sách con cần xem đổi; kéo làm mới gọi retry riêng
        listenWhen: (prev, curr) => !curr.isLoading,
        listener: (context, state) {
          final cubit = context.read<ParentTimetableCubit>();
          final ids = timetableChildIds(state);
          if (cubit.state.status == ParentTimetableStatus.initial ||
              !listEquals(ids, cubit.state.childIds)) {
            cubit.load(ids);
          }
        },
        child: view,
      ),
    );
  }
}

/// Con cần tải thời khoá biểu; bỏ con mẫu (dev) vì không có API thật.
@visibleForTesting
List<String> timetableChildIds(ParentScheduleState state) {
  const sampleIds = {
    ParentScheduleRepositoryImpl.studentMinhId,
    ParentScheduleRepositoryImpl.studentLanId,
  };
  // List mẫu (dev) có cả Tùng => loại luôn, chỉ dùng TKB của con thật
  final isSampleList = state.children.any((c) => sampleIds.contains(c.id));
  final excluded = {
    ...sampleIds,
    if (isSampleList) ParentScheduleRepositoryImpl.studentTungId,
  };
  final ids = state.selectedChildId != null
      ? [state.selectedChildId!]
      : state.children.map((c) => c.id).toList();
  return ids.where((id) => !excluded.contains(id)).toList();
}

class _ScheduleView extends StatelessWidget {
  const _ScheduleView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ParentScheduleBloc, ParentScheduleState>(
          builder: (context, state) {
            if (state.isLoading && state.children.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(strokeWidth: 2.5),
              );
            }
            if (state.isFailure && state.children.isEmpty) {
              return AppStateView(
                icon: Icons.sync_problem_rounded,
                isError: true,
                title: l10n.studentScheduleLoadError,
                message: state.errorMessage == null
                    ? null
                    : parentLoadErrorMessage(
                        l10n,
                        state.errorMessage!,
                        unknown: l10n.parentLoadErrorScheduleUnknown,
                      ),
                actionLabel: l10n.tryAgainButton,
                onAction: () => context.read<ParentScheduleBloc>().add(
                  const ParentScheduleRefreshed(),
                ),
              );
            }
            return _ScheduleContent(state: state);
          },
        ),
      ),
    );
  }
}

class _ScheduleContent extends StatelessWidget {
  const _ScheduleContent({required this.state});

  final ParentScheduleState state;

  bool _hasTimetable(BuildContext context) =>
      context.read<ParentTimetableCubit?>() != null;

  Future<void> _refresh(BuildContext context) async {
    if (_hasTimetable(context)) {
      unawaited(context.read<ParentTimetableCubit>().retry());
    }
    final bloc = context.read<ParentScheduleBloc>()
      ..add(const ParentScheduleRefreshed());
    await bloc.stream.firstWhere((s) => s.isSuccess || s.isFailure);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ParentScheduleBloc>();
    if (state.children.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _refresh(context),
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xl,
          ),
          children: [
            ParentNoChildView(onLinkChild: () => openManageChildren(context)),
          ],
        ),
      );
    }
    final childId = state.selectedChildId;
    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          if (childId != null) _QuickLinks(childId: childId),
          _WeekStrip(
            selectedDate: state.selectedDate,
            eventsMap: state.eventsMap,
            onSelected: (d) => bloc.add(ParentScheduleDateSelected(d)),
          ),
          if (state.isFailure && state.errorMessage != null)
            ChildRecordsStaleBanner(
              onRetry: () => bloc.add(const ParentScheduleRefreshed()),
            ),
          if (state.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
            )
          else
            _DayList(state: state),
          if (_hasTimetable(context))
            ParentWeeklyTimetableSection(children: state.children),
        ],
      ),
    );
  }
}

/// Một dòng chữ: "Chuyên cần 92% ›" · "+ Xin phép nghỉ".
class _QuickLinks extends StatelessWidget {
  const _QuickLinks({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final absenceRepo = diContainer.isRegistered<ChildAbsenceRepository>()
        ? diContainer<ChildAbsenceRepository>()
        : null;
    final attendance = TextButton.icon(
      key: const Key('schedule_quick_attendance'),
      onPressed: () => Navigator.of(context).push<void>(
        parentScopedRoute<void>(
          context,
          (_) => ChildAttendanceScreen(childId: childId),
        ),
      ),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.chevron_right_rounded),
      label: _AttendanceLabel(childId: childId),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
        0,
      ),
      // Spacer chiếm 1 phần flex => mỗi link chỉ còn 1/3 width, bị cắt chữ
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: attendance),
          if (absenceRepo != null)
            Flexible(
              child: TextButton.icon(
                key: const Key('schedule_quick_absence'),
                onPressed: () => openChildAbsenceForm(
                  context,
                  childId: childId,
                  repository: absenceRepo,
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  l10n.parentDrawerAbsence,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Chuyên cần 92%" từ trang đầu điểm danh; chưa có số → "Chuyên cần".
class _AttendanceLabel extends StatelessWidget {
  const _AttendanceLabel({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plain = Text(
      l10n.parentDrawerAttendance,
      overflow: TextOverflow.ellipsis,
    );
    if (!diContainer.isRegistered<ChildAttendanceRepository>()) return plain;
    return BlocProvider(
      key: ValueKey(childId),
      create: (_) => ChildAttendanceCubit(
        diContainer<ChildAttendanceRepository>(),
        childId: childId,
      )..load(),
      child: BlocBuilder<ChildAttendanceCubit, ChildAttendanceState>(
        builder: (context, state) {
          final stats = state.stats;
          if (stats == null || stats.totalSessions == 0) return plain;
          return Text(
            l10n.parentScheduleQuickAttendance(stats.attendanceRate.round()),
            overflow: TextOverflow.ellipsis,
          );
        },
      ),
    );
  }
}

/// Dải 7 ngày của tuần chứa ngày chọn; chấm dưới ngày có buổi.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.selectedDate,
    required this.eventsMap,
    required this.onSelected,
  });

  final DateTime selectedDate;
  final Map<DateTime, List<String>> eventsMap;
  final ValueChanged<DateTime> onSelected;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final selected = _day(selectedDate);
    final monday = selected.subtract(Duration(days: selected.weekday - 1));
    final today = _day(DateTime.now());
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('schedule_prev_week'),
                tooltip: l10n.parentSchedulePrevWeek,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => onSelected(
                  DateTime(selected.year, selected.month, selected.day - 7),
                ),
              ),
              Expanded(
                child: Text(
                  toBeginningOfSentenceCase(
                    DateFormat.yMMMM(locale).format(selected),
                  ),
                  textAlign: TextAlign.center,
                  style: tt.titleSmall,
                ),
              ),
              IconButton(
                key: const Key('schedule_next_week'),
                tooltip: l10n.parentScheduleNextWeek,
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => onSelected(
                  DateTime(selected.year, selected.month, selected.day + 7),
                ),
              ),
            ],
          ),
          Row(
            children: [
              for (final d in days)
                Expanded(
                  child: _DayCell(
                    date: d,
                    label: parentWeekdayShort(l10n, d.weekday),
                    selected: d == selected,
                    isToday: d == today,
                    hasEvents: eventsMap[d]?.isNotEmpty ?? false,
                    onTap: () => onSelected(d),
                    cs: cs,
                    tt: tt,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.label,
    required this.selected,
    required this.isToday,
    required this.hasEvents,
    required this.onTap,
    required this.cs,
    required this.tt,
  });

  final DateTime date;
  final String label;
  final bool selected;
  final bool isToday;
  final bool hasEvents;
  final VoidCallback onTap;
  final ColorScheme cs;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    final numberColor = selected
        ? cs.onPrimary
        : isToday
        ? cs.primary
        : cs.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label ${formatChildShortDay(date)}',
      excludeSemantics: true,
      child: InkWell(
        key: Key('schedule_day_${date.day}_${date.month}'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              AppSpacing.vGap4,
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? cs.primary : null,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${date.day}',
                  style: tt.titleSmall?.copyWith(color: numberColor),
                ),
              ),
              AppSpacing.vGap4,
              ChildRecordsDot(
                size: 5,
                color: hasEvents ? cs.primary : Colors.transparent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Buổi từ ngày chọn tới hết tuần, nhóm theo ngày; dòng phẳng.
class _DayList extends StatelessWidget {
  const _DayList({required this.state});

  final ParentScheduleState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sessions = [...state.weekSessions]
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    if (sessions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: AppStateView(
          icon: Icons.event_available_outlined,
          title: l10n.parentScheduleEmptyWeekTitle,
          message: l10n.parentScheduleEmptyWeekBody,
        ),
      );
    }
    final byDay = <DateTime, List<ParentScheduleSession>>{};
    for (final s in sessions) {
      final t = s.startTime;
      byDay.putIfAbsent(DateTime(t.year, t.month, t.day), () => []).add(s);
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Xem tất cả con (không có scope) → ghi tên con ở dòng phụ
    final showChild = state.selectedChildId == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in byDay.entries) ...[
          _DayHeader(
            text: e.key == today
                ? l10n.parentScheduleDayToday
                : l10n.parentScheduleDayHeader(
                    parentWeekdayName(l10n, e.key.weekday),
                    formatChildShortDay(e.key),
                  ),
          ),
          AppRowGroup(
            surface: false,
            children: [
              for (final s in e.value)
                _SessionRow(
                  session: s,
                  showChild: showChild,
                  onTap: () => ParentSessionDetailScreen.open(
                    context,
                    session: s,
                    child: state.children
                        .where((c) => c.id == s.childId)
                        .firstOrNull,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.session,
    required this.showChild,
    required this.onTap,
  });

  final ParentScheduleSession session;
  final bool showChild;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final hm = DateFormat.Hm();
    final status = switch (session.status) {
      ParentSessionStatus.cancelled => (
        l10n.parentSessionStatusCancelled,
        ChildRecordsTone.danger,
      ),
      ParentSessionStatus.rescheduled => (
        l10n.parentSessionStatusRescheduled,
        ChildRecordsTone.warning,
      ),
      ParentSessionStatus.inProgress => (
        l10n.parentSessionStatusLive,
        ChildRecordsTone.success,
      ),
      _ => null,
    };
    final sub = [
      if (showChild) session.childName,
      ?session.roomOrPlatform,
    ].where((s) => s.trim().isNotEmpty).join(' · ');
    return AppListRow(
      key: Key('parent_session_${session.id}'),
      leading: SizedBox(
        width: 52,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(hm.format(session.startTime), style: tt.titleSmall),
            Text(
              hm.format(session.endTime),
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
      title: session.subjectName,
      subtitle: sub,
      trailing: status == null
          ? null
          : ChildRecordsStatus(
              label: status.$1,
              tone: status.$2,
              trailing: true,
            ),
      onTap: onTap,
    );
  }
}
