import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/personal_event/data/personal_event.dart';
import 'package:study/features/personal_event/data/personal_event_repository.dart';
import 'package:study/features/personal_event/presentation/personal_event_sheets.dart';
import 'package:study/features/personal_event/presentation/personal_event_widgets.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_cubit.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_live_session_form_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_row.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Tab Lịch: Tuần/Tháng + chip lọc lớp + dòng giờ học phẳng theo ngày.
class TeacherScheduleScreen extends StatefulWidget {
  const TeacherScheduleScreen({
    super.key,
    required this.api,
    required this.organizationId,
    required this.workplaceLabel,
    this.initialDate,
    this.personalEvents,
  });
  final TeacherApi api;
  final String? organizationId;
  final String workplaceLabel;

  /// Ngày mở sẵn (thông báo nhắc lịch riêng); null = hôm nay.
  final DateTime? initialDate;

  /// Mặc định dùng Dio của [api]; test truyền repository giả.
  final PersonalEventRepository? personalEvents;
  @override
  State<TeacherScheduleScreen> createState() => _TeacherScheduleScreenState();
}

class _TeacherScheduleScreenState extends State<TeacherScheduleScreen> {
  late final PersonalEventRepository _personal =
      widget.personalEvents ?? PersonalEventRepository(widget.api.dio);

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherScheduleCubit(
      schedule: teacherRepo<TeacherScheduleRepository>(
        widget.api,
        TeacherScheduleRepositoryImpl.new,
      ),
      personalEvents: _personal,
      organizationId: widget.organizationId,
      // Ngày mở sẵn (thông báo nhắc lịch riêng); null = hôm nay
      initialDate: widget.initialDate ?? teacherVnToday(),
    )..load(),
    child: _TeacherScheduleView(screen: widget, personal: _personal),
  );
}

class _TeacherScheduleView extends StatelessWidget {
  const _TeacherScheduleView({required this.screen, required this.personal});
  final TeacherScheduleScreen screen;

  /// Lịch riêng trong khoảng đang xem (GET /me/events), trộn vào lịch dạy.
  final PersonalEventRepository personal;

  /// Sau khi thêm/sửa/xoá: nhảy tới ngày của lịch riêng rồi tải lại.
  void _applyChange(TeacherScheduleCubit cubit, PersonalEventChange? change) {
    if (change == null || cubit.isClosed) return;
    if (change case PersonalEventSaved(:final event)) {
      cubit.focus(event.start);
    } else {
      cubit.refresh();
    }
  }

  Future<void> _newEvent(BuildContext context) async {
    final cubit = context.read<TeacherScheduleCubit>();
    _applyChange(
      cubit,
      await openPersonalEventCreate(
        context,
        personal,
        date: cubit.state.selected,
      ),
    );
  }

  Future<void> _openEvent(BuildContext context, PersonalEvent event) async {
    final cubit = context.read<TeacherScheduleCubit>();
    _applyChange(
      cubit,
      await openPersonalEventDetail(context, personal, event),
    );
  }

  /// Lịch riêng chỉ hiện khi xem "Tất cả lớp".
  List<PersonalEvent> _visibleEvents(TeacherScheduleState state) =>
      state.classId == null ? state.load.data?.events ?? const [] : const [];

  Set<String> _busyDays(
    TeacherScheduleState state,
    List<TeacherOccurrence>? sessions,
  ) {
    final days = {
      for (final s in sessions ?? const <TeacherOccurrence>[])
        if (s.status != 'cancelled') teacherDate(s.date),
    };
    final events = _visibleEvents(state);
    if (events.isEmpty) return days;
    final from = state.from;
    final count = state.month ? state.to.day : 7;
    for (var i = 0; i < count; i++) {
      final d = DateTime(from.year, from.month, from.day + i);
      if (events.any((e) => e.occursOn(d))) days.add(teacherDate(d));
    }
    return days;
  }

  void _onSwipe(TeacherScheduleCubit cubit, DragEndDetails details) {
    final v = details.primaryVelocity ?? 0;
    if (v.abs() < 200) return;
    cubit.move(v < 0 ? 1 : -1);
  }

  Future<void> _newLive(BuildContext context) async {
    final cubit = context.read<TeacherScheduleCubit>();
    final created = await teacherPush<Object?>(
      context,
      TeacherLiveSessionFormScreen(
        api: screen.api,
        organizationId: screen.organizationId,
        classId: cubit.state.classId,
      ),
    );
    if (created != null && context.mounted) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      BlocBuilder<TeacherScheduleCubit, TeacherScheduleState>(
        builder: _buildSchedule,
      ),
      Positioned(
        right: AppSpacing.lg,
        bottom: AppSpacing.lg,
        child: FloatingActionButton(
          key: const Key('teacher_schedule_new_event'),
          heroTag: 'teacher_schedule_new_event',
          tooltip: AppLocalizations.of(context)!.personalEventAddTitle,
          onPressed: () => _newEvent(context),
          child: const Icon(Icons.add_rounded),
        ),
      ),
    ],
  );

  Widget _buildSchedule(BuildContext context, TeacherScheduleState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<TeacherScheduleCubit>();
    final classes = state.classes;
    final classIds = [for (final c in classes) c.id];
    final selected = state.selected;
    final weekStart = state.weekStart;
    final load = state.load;
    final sessions = load.data?.sessions
        .where((s) => state.classId == null || s.classId == state.classId)
        .toList();
    final header = state.month
        ? _MonthGrid(
            month: DateTime(selected.year, selected.month),
            selected: selected,
            busy: _busyDays(state, sessions),
            onSelect: cubit.select,
            onSwipe: (d) => _onSwipe(cubit, d),
            onMove: cubit.move,
          )
        : _WeekStrip(
            start: weekStart,
            selected: selected,
            busy: _busyDays(state, sessions),
            onSelect: cubit.select,
            onSwipe: (d) => _onSwipe(cubit, d),
            onMove: cubit.move,
          );
    final failure = load.failure;
    final Widget body;
    if (load.status == TeacherLoadStatus.failure && failure != null) {
      body = Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xl),
        child: TeacherErrorView(failure: failure, onRetry: cubit.refresh),
      );
    } else if (sessions == null) {
      body = const SizedBox(height: 320, child: TeacherListPlaceholder());
    } else {
      body = _Agenda(
        sessions: sessions,
        events: _visibleEvents(state),
        onOpenEvent: (e) => _openEvent(context, e),
        from: selected,
        // Tuần: từ ngày chọn tới hết tuần; Tháng: chỉ ngày chọn
        to: state.month
            ? selected
            : DateTime(weekStart.year, weekStart.month, weekStart.day + 6),
        api: screen.api,
        workplaceLabel: screen.workplaceLabel,
        onChanged: cubit.refresh,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.sm,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    // primaryContainer giống chip lọc (M3 mặc định secondary)
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      selectedForegroundColor: Theme.of(
                        context,
                      ).colorScheme.onPrimaryContainer,
                    ),
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(l10n.teacherScheduleWeek),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(l10n.teacherScheduleMonth),
                      ),
                    ],
                    selected: {state.month},
                    onSelectionChanged: (value) => cubit.setMonth(value.first),
                  ),
                ),
              ),
              TextButton.icon(
                key: const Key('teacher_schedule_new_live'),
                onPressed: () => _newLive(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.teacherSchedNewLive),
              ),
            ],
          ),
        ),
        TeacherFilterChips(
          labels: [
            l10n.teacherScheduleAllClasses,
            for (final c in classes) c.name,
          ],
          selected: state.classId == null
              ? 0
              : classIds.indexOf(state.classId!) + 1,
          onSelected: (i) => cubit.filter(i == 0 ? null : classIds[i - 1]),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: cubit.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              // Chừa chỗ cho nút + lịch riêng
              padding: const EdgeInsets.only(
                bottom: AppSpacing.xl + AppSpacing.hero,
              ),
              children: [header, body],
            ),
          ),
        ),
      ],
    );
  }
}

/// Danh sách theo ngày: tiêu đề ngày + dòng giờ học.
class _Agenda extends StatelessWidget {
  const _Agenda({
    required this.sessions,
    required this.events,
    required this.onOpenEvent,
    required this.from,
    required this.to,
    required this.api,
    required this.workplaceLabel,
    required this.onChanged,
  });
  final List<TeacherOccurrence> sessions;
  final List<PersonalEvent> events;
  final ValueChanged<PersonalEvent> onOpenEvent;
  final DateTime from;
  final DateTime to;
  final TeacherApi api;
  final String workplaceLabel;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final conflicts = teacherSessionConflicts(sessions);
    final today = teacherDate(teacherVnToday());
    // Mỗi ngày: (mốc sắp xếp, dòng); lịch riêng cả ngày lên đầu
    final days = <String, List<(DateTime, Widget)>>{};
    for (final s in sessions) {
      if (s.date.isBefore(from) || s.date.isAfter(to)) continue;
      days.putIfAbsent(teacherDate(s.date), () => []).add((
        teacherOccurrenceStart(s),
        TeacherSessionRow(
          session: s,
          api: api,
          workplaceLabel: workplaceLabel,
          conflict: conflicts.contains(s),
          onChanged: onChanged,
        ),
      ));
    }
    for (
      var d = DateTime(from.year, from.month, from.day);
      !d.isAfter(to);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      for (final e in events.where((e) => e.occursOn(d))) {
        days.putIfAbsent(teacherDate(d), () => []).add((
          e.isAllDay || e.start.isBefore(d) ? d : e.start,
          PersonalEventRow(event: e, onTap: () => onOpenEvent(e)),
        ));
      }
    }
    if (days.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Icon(Icons.event_available_outlined, size: 32, color: cs.outline),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.teacherSchedEmpty, style: tt.titleSmall),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final entry
              in days.entries.toList()
                ..sort((a, b) => a.key.compareTo(b.key))) ...[
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.lg,
                bottom: AppSpacing.xs,
              ),
              child: Text(
                entry.key == today
                    ? l10n.teacherScheduleToday
                    : teacherShortDay(DateTime.parse(entry.key)),
                style: tt.labelLarge?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ...teacherDivided(context, [
              for (final (_, row)
                  in entry.value.toList()..sort((a, b) => a.$1.compareTo(b.$1)))
                row,
            ]),
          ],
        ],
      ),
    );
  }
}

List<String> _weekdays(AppLocalizations l10n) => [
  l10n.teacherScheduleWeekdayMon,
  l10n.teacherScheduleWeekdayTue,
  l10n.teacherScheduleWeekdayWed,
  l10n.teacherScheduleWeekdayThu,
  l10n.teacherScheduleWeekdayFri,
  l10n.teacherScheduleWeekdaySat,
  l10n.teacherScheduleWeekdaySun,
];

/// Ô ngày: số đậm + chấm khi có buổi; ngày chọn tô nền primary.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.busy,
    required this.onTap,
    this.label,
  });
  final DateTime day;
  final bool selected;
  final bool busy;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final today = teacherDate(day) == teacherDate(teacherVnToday());
    final fg = selected ? cs.onPrimary : cs.onSurface;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: selected ? cs.primary : null,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: today && !selected
                ? Border.all(color: cs.primary, width: 1.5)
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label != null)
                Text(
                  label!,
                  style: tt.labelSmall?.copyWith(
                    color: selected ? cs.onPrimary : cs.onSurfaceVariant,
                  ),
                ),
              Text(
                '${day.day}',
                style: tt.titleSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: busy
                      ? (selected ? cs.onPrimary : cs.primary)
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dải 7 ngày; vuốt ngang để sang tuần khác.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.start,
    required this.selected,
    required this.busy,
    required this.onSelect,
    required this.onSwipe,
    required this.onMove,
  });
  final DateTime start;
  final DateTime selected;
  final Set<String> busy;
  final ValueChanged<DateTime> onSelect;
  final GestureDragEndCallback onSwipe;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = _weekdays(l10n);
    return Semantics(
      // Thay cho cử chỉ vuốt khi dùng trình đọc màn hình
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.teacherSchedulePrevious): () =>
            onMove(-1),
        CustomSemanticsAction(label: l10n.teacherScheduleNext): () => onMove(1),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragEnd: onSwipe,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            0,
          ),
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Builder(
                      builder: (context) {
                        final day = DateTime(
                          start.year,
                          start.month,
                          start.day + i,
                        );
                        return _DayCell(
                          day: day,
                          label: labels[i],
                          selected: teacherDate(day) == teacherDate(selected),
                          busy: busy.contains(teacherDate(day)),
                          onTap: () => onSelect(day),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lưới tháng 7 cột, chấm ngày có buổi; vuốt ngang đổi tháng.
class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.busy,
    required this.onSelect,
    required this.onSwipe,
    required this.onMove,
  });
  final DateTime month;
  final DateTime selected;
  final Set<String> busy;
  final ValueChanged<DateTime> onSelect;
  final GestureDragEndCallback onSwipe;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final lead = month.weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final cells = ((lead + days) / 7).ceil() * 7;
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.teacherSchedulePrevious): () =>
            onMove(-1),
        CustomSemanticsAction(label: l10n.teacherScheduleNext): () => onMove(1),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragEnd: onSwipe,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.sm),
                child: Text(
                  '${month.month.toString().padLeft(2, '0')}/${month.year}',
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Row(
                children: [
                  for (final d in _weekdays(l10n))
                    Expanded(
                      child: Text(
                        d,
                        textAlign: TextAlign.center,
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
              for (var row = 0; row < cells ~/ 7; row++)
                Row(
                  children: [
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Builder(
                            builder: (context) {
                              final n = row * 7 + col - lead + 1;
                              if (n < 1 || n > days) {
                                return const SizedBox(height: 48);
                              }
                              final day = DateTime(month.year, month.month, n);
                              return _DayCell(
                                day: day,
                                selected:
                                    teacherDate(day) == teacherDate(selected),
                                busy: busy.contains(teacherDate(day)),
                                onTap: () => onSelect(day),
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
