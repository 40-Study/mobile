import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/attendance/child_attendance_cubit.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_event.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_state.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/home/widgets/parent_no_child_view.dart';
import 'package:study/features/parent/presentation/schedule/parent_session_detail_screen.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_room_label.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_sheet.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tab Lịch học phụ huynh (v7 phong cách B).
///
/// Vùng đầu teal 3 số (Buổi tuần này · Chuyên cần · Vắng chưa phép) + tấm
/// trắng: dải tuần ở đầu, danh sách buổi theo ngày bằng dòng vạch màu.
/// Thời khoá biểu cố định ở Chi tiết lớp.
class ParentScheduleScreen extends StatefulWidget {
  const ParentScheduleScreen({super.key, this.allChildren = false});

  /// Notices without a child ID must not inherit the currently selected child.
  final bool allChildren;

  @override
  State<ParentScheduleScreen> createState() => _ParentScheduleScreenState();
}

class _ParentScheduleScreenState extends State<ParentScheduleScreen> {
  @override
  void initState() {
    super.initState();
    // Có scope → tải đúng con đang chọn, bỏ lần tải "tất cả" thừa
    final childId = widget.allChildren
        ? null
        : context.read<ParentChildScopeCubit?>()?.state.singleChildId;
    context.read<ParentScheduleBloc>().add(
      ParentScheduleStarted(childId: childId),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold giữ ScaffoldMessenger/nền khi mở ngoài shell
    return Scaffold(
      body: BlocBuilder<ParentScheduleBloc, ParentScheduleState>(
        builder: (context, state) {
          final content = _AttendanceScope(
            childId: state.selectedChildId,
            child: _ScheduleContent(state: state),
          );
          if (!widget.allChildren) return content;
          return Column(
            children: [
              if (state.children.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Text(
                    AppLocalizations.of(
                      context,
                    )!.parentChildAll(state.children.length),
                    key: const Key('parent_schedule_all_children'),
                  ),
                ),
              Expanded(child: content),
            ],
          );
        },
      ),
    );
  }
}

/// Cấp [ChildAttendanceCubit] của con đang xem (số hero + chấm dải tuần).
/// Không có con cụ thể / chưa đăng ký DI → không cấp.
class _AttendanceScope extends StatelessWidget {
  const _AttendanceScope({required this.childId, required this.child});

  final String? childId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final id = childId;
    if (id == null || !diContainer.isRegistered<ChildAttendanceRepository>()) {
      return child;
    }
    return BlocProvider(
      // Đổi con → cubit mới
      key: ValueKey(id),
      create: (_) => ChildAttendanceCubit(
        diContainer<ChildAttendanceRepository>(),
        childId: id,
      )..load(),
      child: child,
    );
  }
}

class _ScheduleContent extends StatelessWidget {
  const _ScheduleContent({required this.state});

  final ParentScheduleState state;

  Future<void> _refresh(BuildContext context) async {
    final attendance = context.read<ChildAttendanceCubit?>();
    final bloc = context.read<ParentScheduleBloc>()
      ..add(const ParentScheduleRefreshed());
    await Future.wait([
      ?attendance?.load(),
      bloc.stream.firstWhere((s) => s.isSuccess || s.isFailure),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return ParentTabScaffold(
      hero: _ScheduleHero(state: state),
      onRefresh: () => _refresh(context),
      sheetChildren: _sheet(context),
    );
  }

  List<Widget> _sheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<ParentScheduleBloc>();
    if (state.isLoading && state.children.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
        ),
      ];
    }
    if (state.isFailure && state.children.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: AppStateView(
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
            onAction: () => bloc.add(const ParentScheduleRefreshed()),
          ),
        ),
      ];
    }
    if (state.children.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xl,
          ),
          child: ParentNoChildView(
            onLinkChild: () => openManageChildren(context),
          ),
        ),
      ];
    }
    final childId = state.selectedChildId;
    return [
      _WeekStrip(
        selectedDate: state.selectedDate,
        eventsMap: state.eventsMap,
        onSelected: (d) => bloc.add(ParentScheduleDateSelected(d)),
        absenceChildId: childId,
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
    ];
  }
}

void _openAttendance(BuildContext context, String childId) {
  Navigator.of(context).push<void>(
    parentScopedRoute<void>(
      context,
      (_) => ChildAttendanceScreen(childId: childId),
    ),
  );
}

/// Vùng đầu teal: Buổi tuần này · Chuyên cần % · Vắng chưa phép (cam).
/// Thiếu dữ liệu → "—"; chạm số chuyên cần mở màn Chuyên cần.
class _ScheduleHero extends StatelessWidget {
  const _ScheduleHero({required this.state});

  final ParentScheduleState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChildAttendanceCubit?>();
    if (cubit == null) return _build(context, null);
    return BlocBuilder<ChildAttendanceCubit, ChildAttendanceState>(
      bloc: cubit,
      buildWhen: (a, b) => a.stats != b.stats,
      builder: (context, att) => _build(context, att.stats),
    );
  }

  Widget _build(BuildContext context, ChildAttendanceStats? stats) {
    final l10n = AppLocalizations.of(context)!;
    final childId = state.selectedChildId;
    final hasWeek = state.isSuccess && state.children.isNotEmpty;
    final hasStats = stats != null && stats.totalSessions > 0;
    final unexcused = hasStats ? stats.absentCount : null;
    final open = childId == null
        ? null
        : () => _openAttendance(context, childId);
    return ParentTabHero(
      stats: [
        ParentHeroStat(
          key: const Key('schedule_stat_week'),
          value: hasWeek ? '${state.totalSessionsInWeek}' : null,
          label: l10n.parentScheduleStatWeekSessions,
        ),
        ParentHeroStat(
          key: const Key('schedule_quick_attendance'),
          value: hasStats ? '${stats.attendanceRate.round()}%' : null,
          label: l10n.parentDrawerAttendance,
          onTap: open,
        ),
        ParentHeroStat(
          key: const Key('schedule_stat_unexcused'),
          value: unexcused == null ? null : '$unexcused',
          label: l10n.parentScheduleStatUnexcused,
          tone: (unexcused ?? 0) > 0 ? ParentTone.warning : ParentTone.neutral,
          onTap: open,
        ),
      ],
    );
  }
}

/// Trạng thái chấm của một ngày trên dải tuần.
enum _DayMark { session, present, absent, upcoming }

// Gộp điểm danh theo ngày; nhiều buổi → lấy trạng thái xấu nhất
Map<DateTime, _DayMark> _attendanceMarks(List<ChildAttendanceRecord> records) {
  int rank(_DayMark m) => switch (m) {
    _DayMark.absent => 3,
    _DayMark.upcoming => 2,
    _DayMark.present => 1,
    _DayMark.session => 0,
  };
  final marks = <DateTime, _DayMark>{};
  for (final r in records) {
    final d = r.date;
    if (d == null) continue;
    final mark = switch (r.status) {
      ChildAttendanceStatus.present => _DayMark.present,
      ChildAttendanceStatus.absent ||
      ChildAttendanceStatus.late => _DayMark.absent,
      // Có phép = primary, cùng màu chấm "buổi"
      ChildAttendanceStatus.excused ||
      ChildAttendanceStatus.unknown => _DayMark.session,
    };
    final key = DateTime(d.year, d.month, d.day);
    final prev = marks[key];
    if (prev == null || rank(mark) > rank(prev)) marks[key] = mark;
  }
  return marks;
}

/// Dải 7 ngày (wk7) của tuần chứa ngày chọn; chấm 5dp dưới số.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.selectedDate,
    required this.eventsMap,
    required this.onSelected,
    this.absenceChildId,
  });

  final DateTime selectedDate;
  final Map<DateTime, List<String>> eventsMap;
  final ValueChanged<DateTime> onSelected;

  /// Con đang xem → hiện lối "+ Xin phép nghỉ" cạnh chú thích.
  final String? absenceChildId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChildAttendanceCubit?>();
    if (cubit == null) return _build(context, null);
    return BlocBuilder<ChildAttendanceCubit, ChildAttendanceState>(
      bloc: cubit,
      buildWhen: (a, b) => a.records != b.records,
      builder: (context, state) => _build(
        context,
        state.records.isEmpty ? null : _attendanceMarks(state.records),
      ),
    );
  }

  Widget _build(BuildContext context, Map<DateTime, _DayMark>? marks) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
    final selected = day(selectedDate);
    final monday = selected.subtract(Duration(days: selected.weekday - 1));
    final today = day(DateTime.now());
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    _DayMark? markOf(DateTime d) {
      final hasEvents = eventsMap[d]?.isNotEmpty ?? false;
      final fromAttendance = marks?[d];
      if (fromAttendance != null && !d.isAfter(today)) return fromAttendance;
      if (!hasEvents) return null;
      // Có điểm danh → buổi chưa tới là "sắp học"; không có → chỉ chấm buổi
      return marks != null && !d.isBefore(today)
          ? _DayMark.upcoming
          : _DayMark.session;
    }

    final arrow = IconButton.styleFrom(
      minimumSize: const Size.square(40),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Đổi tuần: giữ chức năng cũ, dòng gọn 40dp trên dải tuần
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
          child: Row(
            children: [
              IconButton(
                key: const Key('schedule_prev_week'),
                style: arrow,
                tooltip: l10n.parentSchedulePrevWeek,
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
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
                  style: tt.labelLarge?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                key: const Key('schedule_next_week'),
                style: arrow,
                tooltip: l10n.parentScheduleNextWeek,
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
                onPressed: () => onSelected(
                  DateTime(selected.year, selected.month, selected.day + 7),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
          child: Row(
            children: [
              for (final d in days)
                Expanded(
                  child: _DayCell(
                    date: d,
                    label: parentWeekdayShort(l10n, d.weekday),
                    selected: d == selected,
                    isToday: d == today,
                    mark: markOf(d),
                    onTap: () => onSelected(d),
                  ),
                ),
            ],
          ),
        ),
        _WeekLegend(showMarks: marks != null, absenceChildId: absenceChildId),
      ],
    );
  }
}

Color _markColor(BuildContext context, _DayMark mark) => switch (mark) {
  _DayMark.present => context.tokens.success,
  _DayMark.absent => context.tokens.warning,
  // Primary teal của phụ huynh gần màu success → sắp học dùng màu trung tính
  _DayMark.upcoming ||
  _DayMark.session => Theme.of(context).colorScheme.outline,
};

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.label,
    required this.selected,
    required this.isToday,
    required this.mark,
    required this.onTap,
  });

  final DateTime date;
  final String label;
  final bool selected;
  final bool isToday;
  final _DayMark? mark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final numberColor = selected
        ? cs.onPrimary
        : isToday
        ? cs.primary
        : cs.onSurface;
    final m = mark;
    // Chấm "buổi" trên ô chọn đổi sang onPrimary cho đủ tương phản
    final dotColor = m == null
        ? null
        : selected && (m == _DayMark.session || m == _DayMark.upcoming)
        ? cs.onPrimary
        : _markColor(context, m);
    final markLabel = switch (m) {
      _DayMark.present => l10n.parentP2AttendancePresent,
      _DayMark.absent => l10n.parentP2AttendanceAbsent,
      _DayMark.upcoming => l10n.parentSessionStatusUpcoming,
      _ => null,
    };
    return Semantics(
      button: true,
      selected: selected,
      label: ['$label ${formatChildShortDay(date)}', ?markLabel].join(', '),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: Key('schedule_day_${date.day}_${date.month}'),
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: selected ? cs.primary : null,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  style: tt.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? cs.onPrimary.withValues(alpha: 0.85)
                        : cs.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${date.day}',
                  maxLines: 1,
                  style: tt.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    height: 1.3,
                    color: numberColor,
                  ),
                ),
                const SizedBox(height: 2),
                ChildRecordsDot(size: 5, color: dotColor ?? Colors.transparent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Chú thích chấm (Có mặt · Vắng · Sắp học) + lối "+ Xin phép nghỉ".
class _WeekLegend extends StatelessWidget {
  const _WeekLegend({required this.showMarks, this.absenceChildId});

  final bool showMarks;
  final String? absenceChildId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final childId = absenceChildId;
    final absenceRepo =
        childId != null && diContainer.isRegistered<ChildAbsenceRepository>()
        ? diContainer<ChildAbsenceRepository>()
        : null;
    if (!showMarks && absenceRepo == null) return const SizedBox(height: 4);
    final items = [
      (l10n.parentP2AttendancePresent, _DayMark.present),
      (l10n.parentP2AttendanceAbsent, _DayMark.absent),
      (l10n.parentSessionStatusUpcoming, _DayMark.upcoming),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(kParentSectionHPadding, 6, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: showMarks
                ? Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    children: [
                      for (final (label, mark) in items)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ChildRecordsDot(color: _markColor(context, mark)),
                            const SizedBox(width: 6),
                            Text(
                              label,
                              style: tt.bodySmall?.copyWith(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
          // Không Flexible: chia 1:1 làm legend bị wrap 2 dòng
          if (absenceRepo != null)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.45,
              ),
              child: TextButton.icon(
                key: const Key('schedule_quick_absence'),
                onPressed: () => openChildAbsenceForm(
                  context,
                  childId: childId,
                  repository: absenceRepo,
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: tt.labelLarge?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(
                  l10n.parentDrawerAbsence,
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

/// Buổi từ ngày chọn tới hết tuần, nhóm theo ngày; dòng vạch màu + cột giờ.
class _DayList extends StatelessWidget {
  const _DayList({required this.state});

  final ParentScheduleState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChildAttendanceCubit?>();
    if (cubit == null) return _build(context, const []);
    return BlocBuilder<ChildAttendanceCubit, ChildAttendanceState>(
      bloc: cubit,
      buildWhen: (a, b) => a.records != b.records,
      builder: (context, s) => _build(context, s.records),
    );
  }

  Widget _build(BuildContext context, List<ChildAttendanceRecord> records) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final from = DateTime(
      state.selectedDate.year,
      state.selectedDate.month,
      state.selectedDate.day,
    );
    // upcoming_sessions chỉ có buổi tương lai → ngày đã qua lấy từ điểm danh
    final past = <DateTime, List<ChildAttendanceRecord>>{};
    for (final r in records) {
      final d = r.date;
      if (d == null) continue;
      final key = DateTime(d.year, d.month, d.day);
      if (key.isBefore(from) || !key.isBefore(today)) continue;
      past.putIfAbsent(key, () => []).add(r);
    }
    final sessions = [...state.weekSessions]
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final byDay = <DateTime, List<ParentScheduleSession>>{};
    for (final s in sessions) {
      final t = s.startTime;
      byDay.putIfAbsent(DateTime(t.year, t.month, t.day), () => []).add(s);
    }
    if (byDay.isEmpty && past.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: AppStateView(
          icon: Icons.event_available_outlined,
          title: l10n.parentScheduleEmptyWeekTitle,
          message: l10n.parentScheduleEmptyWeekBody,
        ),
      );
    }
    final days = {...past.keys, ...byDay.keys}.toList()..sort();
    // Xem tất cả con (không có scope) → ghi tên con ở dòng phụ
    final showChild = state.selectedChildId == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final day in days) ...[
          _DayHeader(
            text: day == today
                ? l10n.parentScheduleDayToday
                : l10n.parentScheduleDayHeader(
                    parentWeekdayName(l10n, day.weekday),
                    formatChildShortDay(day),
                  ),
          ),
          ParentStatusRows(
            children: [
              for (final r in past[day] ?? const <ChildAttendanceRecord>[])
                _AttendanceRow(record: r),
              for (final s in byDay[day] ?? const <ParentScheduleSession>[])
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

/// Buổi đã qua (từ điểm danh): tên lớp, giờ vào, trạng thái có mặt/vắng.
class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({required this.record});

  final ChildAttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, tone) = switch (record.status) {
      ChildAttendanceStatus.present => (
        l10n.parentP2AttendancePresent,
        ParentTone.success,
      ),
      ChildAttendanceStatus.late => (
        record.lateMinutes > 0
            ? l10n.parentP2AttendanceLateMinutes(record.lateMinutes)
            : l10n.parentP2AttendanceLate,
        ParentTone.warning,
      ),
      ChildAttendanceStatus.absent => (
        l10n.parentP2AttendanceAbsent,
        ParentTone.danger,
      ),
      ChildAttendanceStatus.excused => (
        l10n.parentP2AttendanceExcused,
        ParentTone.info,
      ),
      ChildAttendanceStatus.unknown => (
        l10n.parentP2AttendanceUnknown,
        ParentTone.neutral,
      ),
    };
    final checkIn = record.checkInTime;
    return ParentStatusRow(
      key: Key('parent_attendance_${record.id}'),
      title: record.className ?? l10n.parentP2AttendanceUnknown,
      subtitle: checkIn == null || checkIn.isEmpty
          ? null
          : l10n.parentP2AttendanceCheckIn(checkIn),
      tone: tone,
      trailingLabel: label,
    );
  }
}

/// Tiêu đề ngày (.sh h4 14): Nunito 900 14, padding 8/18/6.
class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kParentSectionHPadding,
        8,
        kParentSectionHPadding,
        6,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: tt.titleMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Dòng buổi: vạch màu theo trạng thái + cột giờ 44 + môn / phòng.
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
    final hm = DateFormat.Hm();
    final status = switch (session.status) {
      ParentSessionStatus.cancelled => (
        l10n.parentSessionStatusCancelled,
        ParentTone.danger,
      ),
      ParentSessionStatus.rescheduled => (
        l10n.parentSessionStatusRescheduled,
        ParentTone.warning,
      ),
      ParentSessionStatus.inProgress => (
        l10n.parentSessionStatusLive,
        ParentTone.success,
      ),
      ParentSessionStatus.completed => (null as String?, ParentTone.neutral),
      ParentSessionStatus.upcoming => (null as String?, ParentTone.info),
    };
    final room = parentRoomLabel(l10n, session.roomOrPlatform);
    // Tên con chỉ khi xem nhiều con
    final sub = [
      if (showChild && session.childName.trim().isNotEmpty) session.childName,
      ?room,
    ];
    return ParentStatusRow(
      key: Key('parent_session_${session.id}'),
      leading: ParentTimeCell(
        start: hm.format(session.startTime),
        end: hm.format(session.endTime),
      ),
      title: session.subjectName,
      subtitle: sub.isEmpty ? null : sub.join(' · '),
      tone: status.$2,
      trailingLabel: status.$1,
      onTap: onTap,
    );
  }
}
