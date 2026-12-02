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
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tab Lịch học phụ huynh (header + chọn con do ParentTopBar của shell vẽ).
///
/// v6: lối nhanh Chuyên cần / Xin phép nghỉ, dải tuần (chấm buổi theo điểm
/// danh) + danh sách buổi theo ngày. Thời khoá biểu cố định ở Chi tiết lớp.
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
            return _AttendanceScope(
              childId: state.selectedChildId,
              child: _ScheduleContent(state: state),
            );
          },
        ),
      ),
    );
  }
}

/// Cấp [ChildAttendanceCubit] của con đang xem (số % + chấm dải tuần).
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
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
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
        ],
      ),
    );
  }
}

/// Một dòng chữ (qa): "Chuyên cần 92% ›" · "+ Xin phép nghỉ"; padding
/// 12/18/10, viền dưới 1dp, chữ 12.
class _QuickLinks extends StatelessWidget {
  const _QuickLinks({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final absenceRepo = diContainer.isRegistered<ChildAbsenceRepository>()
        ? diContainer<ChildAbsenceRepository>()
        : null;
    final base = tt.bodySmall?.copyWith(fontSize: 12, height: 1.3);
    Widget link({
      required Key key,
      required VoidCallback onTap,
      required Widget child,
    }) => InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: ConstrainedBox(
        // Vùng chạm tối thiểu, chữ vẫn 12
        constraints: const BoxConstraints(minHeight: 32),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: child,
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Padding(
        // 12/10 của bản xem trước trừ phần vùng chạm 32dp
        padding: const EdgeInsets.fromLTRB(kParentSectionHPadding, 4, 18, 2),
        child: Row(
          children: [
            Expanded(
              child: link(
                key: const Key('schedule_quick_attendance'),
                onTap: () => Navigator.of(context).push<void>(
                  parentScopedRoute<void>(
                    context,
                    (_) => ChildAttendanceScreen(childId: childId),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: _AttendanceLabel(
                        style: base?.copyWith(color: cs.onSurface),
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: cs.onSurface,
                    ),
                  ],
                ),
              ),
            ),
            if (absenceRepo != null) ...[
              AppSpacing.hGap8,
              link(
                key: const Key('schedule_quick_absence'),
                onTap: () => openChildAbsenceForm(
                  context,
                  childId: childId,
                  repository: absenceRepo,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: 16, color: cs.primary),
                    const SizedBox(width: 3),
                    Text(
                      l10n.parentDrawerAbsence,
                      maxLines: 1,
                      style: base?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Chuyên cần **92%**" từ trang đầu điểm danh; chưa có số → "Chuyên cần".
class _AttendanceLabel extends StatelessWidget {
  const _AttendanceLabel({required this.style});

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plain = Text(
      l10n.parentDrawerAttendance,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    final cubit = context.read<ChildAttendanceCubit?>();
    if (cubit == null) return plain;
    return BlocBuilder<ChildAttendanceCubit, ChildAttendanceState>(
      bloc: cubit,
      buildWhen: (a, b) => a.stats != b.stats,
      builder: (context, state) {
        final stats = state.stats;
        if (stats == null || stats.totalSessions == 0) return plain;
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '${l10n.parentDrawerAttendance} '),
              TextSpan(
                text: '${stats.attendanceRate.round()}%',
                style: TextStyle(
                  color: context.tokens.success,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      },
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
  });

  final DateTime selectedDate;
  final Map<DateTime, List<String>> eventsMap;
  final ValueChanged<DateTime> onSelected;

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
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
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
        if (marks != null) const _WeekLegend(),
      ],
    );
  }
}

Color _markColor(BuildContext context, _DayMark mark) => switch (mark) {
  _DayMark.present => context.tokens.success,
  _DayMark.absent => context.tokens.warning,
  _DayMark.upcoming ||
  _DayMark.session => Theme.of(context).colorScheme.primary,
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

/// Chú thích chấm (leg): Có mặt · Vắng · Sắp học.
class _WeekLegend extends StatelessWidget {
  const _WeekLegend();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final items = [
      (l10n.parentP2AttendancePresent, _DayMark.present),
      (l10n.parentP2AttendanceAbsent, _DayMark.absent),
      (l10n.parentSessionStatusUpcoming, _DayMark.upcoming),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kParentSectionHPadding,
        10,
        kParentSectionHPadding,
        4,
      ),
      child: Wrap(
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
    final cs = Theme.of(context).colorScheme;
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
    return Padding(
      // psec: 6/18/4
      padding: const EdgeInsets.fromLTRB(
        kParentSectionHPadding,
        6,
        kParentSectionHPadding,
        4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
            for (final (i, s) in e.value.indexed) ...[
              if (i > 0) Divider(height: 1, color: cs.outlineVariant),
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
          ],
        ],
      ),
    );
  }
}

/// Tiêu đề ngày (dh5): 800 11 viết hoa, onSurfaceVariant, padding trên 12.
class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        header: true,
        child: Text(
          text.toUpperCase(),
          style: tt.labelSmall?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.33,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Dòng buổi (r): giờ 44dp trái, tiêu đề 13/700 + dòng phụ 11.5.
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
    final room = parentRoomLabel(l10n, session.roomOrPlatform);
    // Tên con chỉ khi xem nhiều con; phòng là dòng phụ riêng
    final sub = [
      if (showChild && session.childName.trim().isNotEmpty) session.childName,
      ?room,
    ];
    final muted = tt.bodySmall?.copyWith(
      fontSize: 11.5,
      color: cs.onSurfaceVariant,
    );
    return InkWell(
      key: Key('parent_session_${session.id}'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Column(
                  children: [
                    Text(
                      hm.format(session.startTime),
                      maxLines: 1,
                      style: tt.titleMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      hm.format(session.endTime),
                      maxLines: 1,
                      style: muted?.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.subjectName,
                      style: tt.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    for (final line in sub) Text(line, style: muted),
                    if (status != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: ChildRecordsStatus(
                          label: status.$1,
                          tone: status.$2,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
