import 'dart:async';

import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/data/teacher_session_phase.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_timeline.dart';
import 'package:study/features/teacher/presentation/leave/teacher_leave_list_screen.dart';
import 'package:study/features/teacher/presentation/profile/teacher_reminders_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_needs_info_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_row.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';
import 'package:study/features/teacher/presentation/widgets/session_card.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_visual_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_expandable_calendar.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_swipe_action.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_empty_state.dart';
import 'package:study/theme/theme.dart';

class TeacherScheduleScreen extends StatefulWidget {
  const TeacherScheduleScreen({
    super.key,
    required this.api,
    this.leaveApi,
    required this.organizationId,
    required this.workplaceLabel,
    this.teacherName,
    this.onNavigateToReport,
    this.onNeedsAttentionCountChanged,
    this.onSessionChanged,
    this.now = DateTime.now,
    this.refreshToken,
  });
  final TeacherApi api;
  final TeacherApi? leaveApi;
  final String? organizationId;
  final String workplaceLabel;
  final String? teacherName;

  /// Callback để chuyển sang tab Báo cáo (tap vào dòng tổng tháng)
  final ValueChanged<DateTime>? onNavigateToReport;

  /// Callback để sync số buổi cần xử lý lên WorkplaceController
  final void Function(int count)? onNeedsAttentionCountChanged;
  final VoidCallback? onSessionChanged;
  final DateTime Function() now;
  final Object? refreshToken;

  @override
  State<TeacherScheduleScreen> createState() => _TeacherScheduleScreenState();
}

class _TeacherScheduleScreenState extends State<TeacherScheduleScreen> {
  late DateTime _selected;
  late Future<_ScheduleData> _future;
  String? _classId;
  bool _month = false;
  final _classNames = <String, String>{};
  bool _showOnlyNeedsAttention = false;
  final _agendaKey = GlobalKey();
  int _loadRevision = 0;
  (int, Offset)? _backSwipe;
  int _attendanceEpoch = 0;
  int _attendanceRunning = 0;
  final _attendance = <String, TeacherAttendanceCounts?>{};
  // Buổi đã đủ điểm danh thì không đọc lại khi reload
  final _fullyMarked = <String>{};
  final _rosters = <String, Future<List<Map<String, dynamic>>>>{};
  List<TeacherOccurrence> _needsAttention = const [];
  bool _attentionLoading = false;
  bool _attentionPartial = false;
  final _attendancePending = <String>{};
  final _attendancePermissions = <String, Future<bool>>{};
  late final AppLifecycleListener _lifecycle;
  Timer? _minuteTimer;
  DateTime? _nextSessionBoundary;

  @override
  void initState() {
    super.initState();
    final now = widget.now();
    _selected = DateTime(now.year, now.month, now.day);
    _future = _load();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _scheduleMinuteTick();
        _reload();
      },
    );
    _scheduleMinuteTick();
  }

  @override
  void didUpdateWidget(covariant TeacherScheduleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.organizationId != widget.organizationId ||
        oldWidget.api != widget.api) {
      _classId = null;
      _classNames.clear();
      _showOnlyNeedsAttention = false;
      _fullyMarked.clear();
      _needsAttention = const [];
      _invalidateAttendance();
      _future = _load();
    } else if (oldWidget.refreshToken != widget.refreshToken) {
      _invalidateAttendance();
      _future = _load();
    }
  }

  @override
  void dispose() {
    _minuteTimer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _scheduleMinuteTick() {
    _minuteTimer?.cancel();
    final now = widget.now();
    final nextMinute = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute + 1,
    );
    final boundary = _nextSessionBoundary;
    final tick =
        boundary != null &&
            boundary.isAfter(now) &&
            boundary.isBefore(nextMinute)
        ? boundary
        : nextMinute;
    _minuteTimer = Timer(tick.difference(now), () {
      if (!mounted) return;
      if (boundary != null && !widget.now().isBefore(boundary)) {
        _nextSessionBoundary = null;
        _reload();
      } else {
        setState(() {});
      }
      _scheduleMinuteTick();
    });
  }

  void _invalidateAttendance() {
    _attendanceEpoch++;
    _attendance.clear();
    _attendancePending.clear();
    _attendancePermissions.clear();
    _rosters.clear();
  }

  DateTime get _weekStart => DateTime(
    _selected.year,
    _selected.month,
    _selected.day - _selected.weekday + 1,
  );

  String _formatSelectedDate() {
    final now = widget.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(_selected.year, _selected.month, _selected.day);

    if (selected == today) return context.l10n.teacherScheduleToday;
    if (selected == today.add(const Duration(days: 1))) return 'Ngày mai';
    if (selected == today.subtract(const Duration(days: 1))) return 'Hôm qua';

    final weekdays = [
      '',
      context.l10n.teacherScheduleWeekdayMon,
      context.l10n.teacherScheduleWeekdayTue,
      context.l10n.teacherScheduleWeekdayWed,
      context.l10n.teacherScheduleWeekdayThu,
      context.l10n.teacherScheduleWeekdayFri,
      context.l10n.teacherScheduleWeekdaySat,
      context.l10n.teacherScheduleWeekdaySun,
    ];
    return '${weekdays[_selected.weekday]}, ${DateFormat('dd/MM').format(_selected)}';
  }

  Future<_ScheduleData> _load() async {
    final revision = ++_loadRevision;
    final api = widget.api;
    final organizationId = widget.organizationId;
    final selected = _selected;
    final monthStart = DateTime(selected.year, selected.month);
    final monthEnd = DateTime(selected.year, selected.month + 1, 0);
    final weekStart = _weekStart;
    final weekEnd = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day + 6,
    );
    final from = weekStart.isBefore(monthStart) ? weekStart : monthStart;
    final to = weekEnd.isAfter(monthEnd) ? weekEnd : monthEnd;
    final classes = await teacherAssignedClasses(api);
    if (!mounted || revision != _loadRevision)
      return const _ScheduleData.empty();
    unawaited(_loadAttention(classes, revision));
    final sessions = await teacherLoadTimetable(
      api,
      organizationId,
      from,
      to,
      assignedClasses: classes,
    );
    if (!mounted || revision != _loadRevision)
      return const _ScheduleData.empty();
    final monthSessions = sessions.where(
      (s) => s.date.year == selected.year && s.date.month == selected.month,
    );

    final now = widget.now();

    // Tính tổng tháng theo giờ đã diễn ra
    var monthCompletedSessions = 0;
    var monthMinutes = 0;
    for (final s in monthSessions) {
      if (s.phase(now) == TeacherSessionPhase.done) {
        monthCompletedSessions++;
        final startTime = s.json['start_time']?.toString() ?? '00:00';
        final endTime = s.json['end_time']?.toString() ?? '00:00';
        final startParts = startTime.split(':');
        final endParts = endTime.split(':');
        final startMin =
            (int.tryParse(startParts.first) ?? 0) * 60 +
            (int.tryParse(startParts.length > 1 ? startParts[1] : '0') ?? 0);
        final endMin =
            (int.tryParse(endParts.first) ?? 0) * 60 +
            (int.tryParse(endParts.length > 1 ? endParts[1] : '0') ?? 0);
        if (endMin > startMin) monthMinutes += endMin - startMin;
      }
    }

    if (mounted && revision == _loadRevision) {
      DateTime? boundary;
      for (final session in sessions) {
        if (!_isOpenSession(session) || session.projected) continue;
        for (final field in ['start_time', 'end_time']) {
          final time = teacherSessionTime(
            teacherDate(session.date),
            session.json[field],
          );
          if (time != null &&
              time.isAfter(now) &&
              (boundary == null || time.isBefore(boundary))) {
            boundary = time;
          }
        }
      }
      _nextSessionBoundary = boundary;
      _scheduleMinuteTick();
    }

    return _ScheduleData(
      sessions: sessions,
      classes: classes.where((c) => c.inScope(organizationId)).toList(),
      monthCompletedSessions: monthCompletedSessions,
      monthMinutes: monthMinutes,
    );
  }

  void _sessionChanged() {
    if (!mounted) return;
    _reload();
    widget.onSessionChanged?.call();
  }

  void _reload() => setState(() {
    _invalidateAttendance();
    _future = _load();
  });

  /// Buổi đã qua trong 30 ngày còn thiếu điểm danh, độc lập tháng đang xem.
  Future<void> _loadAttention(
    List<TeacherClassData> classes,
    int revision,
  ) async {
    final api = widget.api;
    final now = widget.now();
    bool stale() => !mounted || revision != _loadRevision;
    _attentionLoading = true;
    final found = <TeacherOccurrence>[];
    var partial = false;
    try {
      final sessions = await teacherLoadTimetable(
        api,
        widget.organizationId,
        DateTime(now.year, now.month, now.day - 30),
        DateTime(now.year, now.month, now.day),
        assignedClasses: classes,
      );
      if (stale()) return;
      final past = sessions
          .where((s) => s.phase(now) == TeacherSessionPhase.done)
          .toList();
      for (var i = 0; i < past.length; i += 4) {
        final batch = past.skip(i).take(4).toList();
        final results = await Future.wait(batch.map(_attentionState));
        if (stale()) return;
        for (final (index, needed) in results.indexed) {
          if (needed == null) partial = true;
          if (needed == true) found.add(batch[index]);
        }
      }
    } catch (_) {
      partial = true;
    }
    if (stale()) return;
    setState(() {
      _needsAttention = found;
      _attentionPartial = partial;
      _attentionLoading = false;
    });
    if (!partial) widget.onNeedsAttentionCountChanged?.call(found.length);
  }

  // null: chưa kiểm tra được, không coi là đủ hay thiếu
  Future<bool?> _attentionState(TeacherOccurrence session) async {
    if (session.json['hour_confirmation_status'] == 'needs_info') return true;
    if (_fullyMarked.contains(session.sessionId)) return false;
    try {
      if (!await _canManageClass(session.classId)) return false;
      return !(await _fetchCounts(session)).complete;
    } catch (_) {
      return null;
    }
  }

  Future<bool> _canManageClass(String classId) async {
    final future = _attendancePermissions.putIfAbsent(
      classId,
      () async => TeacherClassData(
        teacherPayload(await widget.api.get('/classes/$classId')),
      ).canManage,
    );
    try {
      return await future;
    } catch (_) {
      _attendancePermissions.remove(classId);
      rethrow;
    }
  }

  Future<TeacherAttendanceCounts> _fetchCounts(
    TeacherOccurrence session,
  ) async {
    final epoch = _attendanceEpoch;
    final api = widget.api;
    final roster = await _rosters.putIfAbsent(
      session.classId,
      () => teacherClassRoster(api, session.classId),
    );
    final response = await api.get(
      '/sessions/${session.sessionId}/attendances',
    );
    final rows = response is Map ? response['data'] : response;
    if (rows is! List ||
        !rows.every((row) => row is Map && row['student_id'] != null)) {
      throw const FormatException('Dữ liệu điểm danh không hợp lệ.');
    }
    final counts = teacherCountAttendance(
      roster: roster,
      rows: rows.map(teacherMap).toList(),
      date: session.date,
    );
    if (epoch == _attendanceEpoch) {
      _attendance[session.sessionId!] = counts;
      if (counts.complete) _fullyMarked.add(session.sessionId!);
    }
    return counts;
  }

  void _showCalendar() => setState(() => _showOnlyNeedsAttention = false);

  /// Navigate to session detail screen
  Future<void> _navigateToSession(TeacherOccurrence session) async {
    final result = await teacherPush<bool>(
      context,
      TeacherSessionScreen(
        api: widget.api,
        classId: session.classId,
        sessionId: session.sessionId,
        occurrence: session,
        workplaceLabel: widget.workplaceLabel,
      ),
    );
    if (result == true) _sessionChanged();
  }

  /// Long-press preview cho session
  Future<void> _showSessionPreview(
    BuildContext context,
    TeacherOccurrence session,
  ) async {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final role = session.json['teacher_role']?.toString();
    final studentCount = session.json['student_count'];

    final openDetail = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.paddingLg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  TeacherClassIcon(className: session.classData.name, size: 48),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.classData.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          DateFormat('dd/MM/yyyy').format(session.date),
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (role != null) ...[
                AppSpacing.vGap8,
                TeacherRoleBadge(role: role),
              ],
              AppSpacing.vGap16,
              // Info rows
              _PreviewInfoRow(
                icon: Icons.access_time,
                label: 'Thời gian',
                value: '${session.start} - ${session.end}',
              ),
              if (session.topic.isNotEmpty)
                _PreviewInfoRow(
                  icon: Icons.subject,
                  label: context.l10n.teacherScheduleTopic,
                  value: session.topic,
                ),
              if (studentCount is num)
                _PreviewInfoRow(
                  icon: Icons.people_outline,
                  label: context.l10n.teacherStudentFallbackName,
                  value: '$studentCount',
                ),
              _PreviewInfoRow(
                icon: Icons.info_outline,
                label: context.l10n.status,
                value: session.phase(widget.now()).label,
              ),
              AppSpacing.vGap16,
              // Actions
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Xem chi tiết'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (openDetail == true && mounted) await _navigateToSession(session);
  }

  void _move(int direction) => setState(() {
    _selected = _month
        ? _inMonth(_selected.month + direction)
        : DateTime(
            _selected.year,
            _selected.month,
            _selected.day + 7 * direction,
          );
    _future = _load();
  });

  DateTime _inMonth(int month) {
    final start = DateTime(_selected.year, month);
    final last = DateTime(start.year, start.month + 1, 0).day;
    return DateTime(
      start.year,
      start.month,
      _selected.day > last ? last : _selected.day,
    );
  }

  Future<void> _filter() async {
    final selection = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .7,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: AppSpacing.paddingScreenAll,
                child: Text(
                  context.l10n.teacherScheduleFilterTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ListTile(
                title: Text(context.l10n.teacherScheduleAllClasses),
                selected: _classId == null,
                trailing: _classId == null ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, ''),
              ),
              for (final entry in _classNames.entries)
                ListTile(
                  title: Text(entry.value),
                  selected: _classId == entry.key,
                  trailing: _classId == entry.key
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () => Navigator.pop(context, entry.key),
                ),
            ],
          ),
        ),
      ),
    );
    if (selection != null && mounted)
      setState(() => _classId = selection.isEmpty ? null : selection);
  }

  bool get _isToday => teacherDate(_selected) == teacherDate(widget.now());

  void _selectDay(DateTime date) {
    final sameMonth =
        date.year == _selected.year && date.month == _selected.month;
    setState(() {
      final previousWeek = _weekStart;
      _selected = date;
      if (!sameMonth || previousWeek != _weekStart) _future = _load();
    });
    if (!_month) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final anchor = _agendaKey.currentContext;
      if (mounted && anchor != null && _selected == date) {
        Scrollable.ensureVisible(
          anchor,
          alignment: 0.25,
          duration: const Duration(milliseconds: 200),
        );
      }
    });
  }

  void _today() {
    final now = widget.now();
    setState(() {
      _selected = DateUtils.dateOnly(now);
      _showOnlyNeedsAttention = false;
      _invalidateAttendance();
      _future = _load();
    });
  }

  Widget _calendarMenu(BuildContext context) => PopupMenuButton<String>(
    tooltip: context.l10n.teacherScheduleOptions,
    icon: const Icon(Icons.more_vert),
    onSelected: (value) {
      if (value == 'leave')
        teacherPush<Object?>(
          context,
          TeacherLeaveListScreen(
            api: widget.leaveApi ?? widget.api,
            organizationId: widget.organizationId,
            workplaceLabel: widget.workplaceLabel,
          ),
        );
      if (value == 'reminders')
        teacherPush<Object?>(context, TeacherRemindersScreen(api: widget.api));
      if (value == 'refresh') _reload();
      if (value == 'sample-needs-info') {
        teacherPush<void>(
          context,
          TeacherNeedsInfoScreen(
            api: widget.api,
            classId: 'sample-class',
            sessionId: 'sample-session',
            className: 'Buổi dạy mẫu',
            date: teacherDate(widget.now()),
            sample: true,
            initial: const {
              'start_time': '09:00',
              'end_time': '10:30',
              'rejection_reason': 'Bổ sung nội dung đã dạy.',
            },
          ),
        );
      }
    },
    itemBuilder: (_) => [
      PopupMenuItem(value: 'leave', child: Text('Xin nghỉ')),
      PopupMenuItem(
        value: 'reminders',
        child: Text(context.l10n.teacherScheduleReminders),
      ),
      if (teacherDevSamplesEnabled)
        PopupMenuItem(
          value: 'sample-needs-info',
          child: Text('Thử gửi bổ sung giờ dạy'),
        ),
      PopupMenuItem(
        value: 'refresh',
        child: Text(context.l10n.teacherScheduleReload),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_showOnlyNeedsAttention,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _showOnlyNeedsAttention) _showCalendar();
      },
      child: Listener(
        onPointerDown: (event) {
          if (_showOnlyNeedsAttention && event.localPosition.dx < 24) {
            _backSwipe = (event.pointer, event.localPosition);
          }
        },
        onPointerCancel: (_) => _backSwipe = null,
        onPointerUp: (event) {
          final swipe = _backSwipe;
          if (swipe == null || swipe.$1 != event.pointer) return;
          _backSwipe = null;
          final movement = event.localPosition - swipe.$2;
          if (_showOnlyNeedsAttention &&
              movement.dx > 55 &&
              movement.dx > movement.dy.abs() * 2)
            _showCalendar();
        },
        child: _schedulePage(context),
      ),
    );
  }

  Widget _schedulePage(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surface,
    body: Column(
      children: [
        Expanded(
          child: FutureBuilder<_ScheduleData>(
            future: _future,
            builder: (context, snapshot) {
              final done = snapshot.connectionState == ConnectionState.done;
              final ready = done && snapshot.hasData;
              final data = ready ? snapshot.data! : const _ScheduleData.empty();
              final sessions = data.sessions;
              if (ready) {
                _classNames
                  ..clear()
                  ..addEntries(data.classes.map((c) => MapEntry(c.id, c.name)));
              }

              final daySessions = sessions
                  .where(
                    (session) => DateUtils.isSameDay(session.date, _selected),
                  )
                  .toList();
              final rows = _showOnlyNeedsAttention
                  ? _needsAttention
                        .where(
                          (session) =>
                              _classId == null || session.classId == _classId,
                        )
                        .toList()
                  : daySessions
                        .where(
                          (session) =>
                              _classId == null || session.classId == _classId,
                        )
                        .toList();
              final now = widget.now();
              final next = !_showOnlyNeedsAttention && _isToday
                  ? _heroSession(rows, now)
                  : null;
              if (ready && !_showOnlyNeedsAttention) {
                _scheduleAttendanceReads(_month ? daySessions : sessions, now);
              }

              return RefreshIndicator(
                onRefresh: () async {
                  _reload();
                  try {
                    await _future;
                  } catch (_) {
                    // FutureBuilder đã hiện lỗi
                  }
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    if (!_showOnlyNeedsAttention) ...[
                      // Expandable Calendar (week/month)
                      TeacherExpandableCalendar(
                        selectedDate: _selected,
                        weekStart: _weekStart,
                        isExpanded: _month,
                        sessions: sessions,
                        classFilter: _classId,
                        now: now,
                        onToday: _today,
                        dotFor: (session) => _dotFor(session, now),
                        onDateSelected: _selectDay,
                        onToggleExpand: () => setState(() => _month = !_month),
                        onWeekChanged: (delta) => _move(delta),
                      ),
                      AppSpacing.vGap12,
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child:
                                    _classNames.length > 1 || _classId != null
                                    ? OutlinedButton.icon(
                                        onPressed: ready ? _filter : null,
                                        icon: const Icon(Icons.filter_list),
                                        label: Text(
                                          _classId == null
                                              ? context
                                                    .l10n
                                                    .teacherScheduleAllClasses
                                              : _classNames[_classId] ??
                                                    context
                                                        .l10n
                                                        .teacherScheduleSelectedClass,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ),
                            _calendarMenu(context),
                          ],
                        ),
                      ),
                      if (_needsAttention.isNotEmpty || _attentionPartial)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.sm,
                            AppSpacing.lg,
                            0,
                          ),
                          child: Material(
                            color: Theme.of(
                              context,
                            ).colorScheme.tertiaryContainer,
                            borderRadius: AppRadius.borderMd,
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              textColor: Theme.of(
                                context,
                              ).colorScheme.onTertiaryContainer,
                              iconColor: Theme.of(
                                context,
                              ).colorScheme.onTertiaryContainer,
                              leading: const Icon(Icons.fact_check_outlined),
                              title: Text(
                                _needsAttention.isEmpty
                                    ? 'Chưa kiểm tra hết buổi'
                                    : 'Thiếu điểm danh (${_needsAttention.length})',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => setState(
                                () => _showOnlyNeedsAttention = true,
                              ),
                            ),
                          ),
                        ),
                      Padding(
                        key: _agendaKey,
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onHorizontalDragEnd: (details) {
                            final velocity = details.primaryVelocity ?? 0;
                            if (velocity > 200) {
                              _selectDay(
                                _selected.subtract(const Duration(days: 1)),
                              );
                            } else if (velocity < -200) {
                              _selectDay(
                                _selected.add(const Duration(days: 1)),
                              );
                            }
                          },
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () => _selectDay(
                                  _selected.subtract(const Duration(days: 1)),
                                ),
                                icon: const Icon(Icons.chevron_left),
                                tooltip: 'Ngày trước',
                                visualDensity: VisualDensity.compact,
                              ),
                              Expanded(
                                child: Text(
                                  ready && rows.isNotEmpty
                                      ? '${rows.length} buổi · ${_formatSelectedDate()}'
                                      : _formatSelectedDate(),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              IconButton(
                                onPressed: () => _selectDay(
                                  _selected.add(const Duration(days: 1)),
                                ),
                                icon: const Icon(Icons.chevron_right),
                                tooltip: 'Ngày sau',
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    if (done && snapshot.hasError)
                      _buildErrorState(context, snapshot.error!)
                    else if (!ready)
                      const Center(child: CircularProgressIndicator())
                    else if (rows.isEmpty && !_showOnlyNeedsAttention)
                      _buildEmptyDayState(data),
                    if (_showOnlyNeedsAttention) ...[
                      Padding(
                        padding: AppSpacing.paddingHorizontalLg,
                        child: Row(
                          children: [
                            BackButton(onPressed: _showCalendar),
                            Expanded(
                              child: Text(
                                _attentionLoading
                                    ? 'Đang kiểm tra điểm danh…'
                                    : '${rows.length} buổi cần xử lý',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            TextButton(
                              onPressed: _showCalendar,
                              child: Text(context.l10n.teacherHomeViewSchedule),
                            ),
                          ],
                        ),
                      ),
                      // Empty state khi không còn buổi cần xử lý
                      if (_attentionPartial)
                        Padding(
                          padding: AppSpacing.paddingHorizontalLg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Chưa kiểm tra được một số buổi.'),
                              TextButton(
                                onPressed: _reload,
                                child: Text(context.l10n.tryAgainButton),
                              ),
                            ],
                          ),
                        )
                      else if (ready && !_attentionLoading && rows.isEmpty)
                        const TeacherEmptyStateInline(
                          icon: Icons.check_circle_outline,
                          message:
                              'Các buổi trong 30 ngày qua đã điểm danh đủ.',
                        ),
                    ],

                    if (_showOnlyNeedsAttention)
                      for (final session in rows)
                        Padding(
                          padding: AppSpacing.paddingHorizontalLg,
                          child: _swipeSession(
                            session,
                            now,
                            GestureDetector(
                              onLongPress: () =>
                                  _showSessionPreview(context, session),
                              child: TeacherSessionRow(
                                onChanged: _sessionChanged,
                                includeDate: true,
                                session: session,
                                api: widget.api,
                                workplaceLabel: widget.workplaceLabel,
                                now: now,
                                attendance: _attendance[session.sessionId],
                                onAttendance: () => _openAttendance(session),
                              ),
                            ),
                          ),
                        )
                    else if (rows.isNotEmpty) ...[
                      if (next != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            0,
                            AppSpacing.lg,
                            AppSpacing.lg,
                          ),
                          child: _swipeSession(
                            next,
                            now,
                            _timelineCard(next, now, hero: true),
                          ),
                        ),
                      TeacherScheduleTimeline(
                        rows: rows.where((row) => row != next).toList(),
                        daySessions: daySessions,
                        dotFor: (session) => _dotFor(session, now),
                        buildCard: (session) => _swipeSession(
                          session,
                          now,
                          _timelineCard(session, now, hero: false),
                        ),
                      ),
                    ],

                    // Dòng tổng tháng cuối danh sách
                    if (!_showOnlyNeedsAttention &&
                        data.monthCompletedSessions > 0)
                      _buildMonthlySummary(context, data),

                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    ),
  );

  Widget _buildEmptyDayState(_ScheduleData data) {
    final weekEnd = DateTime(
      _weekStart.year,
      _weekStart.month,
      _weekStart.day + 6,
    );
    final hasSessions = data.sessions.any(
      (s) => _month
          ? s.date.month == _selected.month && s.date.year == _selected.year
          : !s.date.isBefore(_weekStart) && !s.date.isAfter(weekEnd),
    );
    final String message;
    if (data.classes.isEmpty) {
      message = 'Bạn chưa được phân công lớp tại nơi làm việc này.';
    } else if (_classId != null) {
      message = 'Lớp đã chọn không có buổi dạy trong ngày này.';
    } else if (hasSessions) {
      message = 'Không có buổi dạy trong ngày này.';
    } else {
      message = _month
          ? 'Không có buổi dạy trong tháng này.'
          : 'Không có buổi dạy trong tuần này.';
    }
    return TeacherEmptyStateInline(
      icon: Icons.event_available_outlined,
      message: message,
    );
  }

  bool _isOpenSession(TeacherOccurrence session) =>
      session.status == 'scheduled' ||
      session.status == 'in_progress' ||
      (session.projected && session.status == 'active');

  TeacherCalendarDot _dotFor(TeacherOccurrence session, DateTime now) {
    final phase = session.phase(now);
    if (phase.started) {
      final counts = _attendance[session.sessionId];
      if (counts == null) return TeacherCalendarDot.neutral;
      if (counts.complete) return TeacherCalendarDot.completed;
      return TeacherCalendarDot.unmarked;
    }
    final start = teacherScheduleTime(session, session.start);
    return _isOpenSession(session) && start != null && start.isAfter(now)
        ? TeacherCalendarDot.upcoming
        : TeacherCalendarDot.neutral;
  }

  void _scheduleAttendanceReads(
    List<TeacherOccurrence> sessions,
    DateTime now,
  ) {
    if (_attendanceRunning >= 4) return;
    final first = _month ? _selected : _weekStart;
    final last = DateTime(
      first.year,
      first.month,
      first.day + (_month ? 0 : 6),
    );
    final candidates = sessions
        .where((session) {
          final id = session.sessionId;
          final date = DateUtils.dateOnly(session.date);
          return id != null &&
              id.isNotEmpty &&
              !_attendance.containsKey(id) &&
              !_attendancePending.contains(id) &&
              (_classId == null || session.classId == _classId) &&
              !date.isBefore(first) &&
              !date.isAfter(last) &&
              session.phase(now).started;
        })
        .take(4 - _attendanceRunning)
        .toList();
    if (candidates.isEmpty) return;

    final revision = _loadRevision;
    final epoch = _attendanceEpoch;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          revision != _loadRevision ||
          epoch != _attendanceEpoch ||
          _showOnlyNeedsAttention)
        return;
      for (final session in candidates) {
        final id = session.sessionId!;
        if (_attendanceRunning >= 4) break;
        if (_attendance.containsKey(id) || !_attendancePending.add(id))
          continue;
        _attendanceRunning++;
        unawaited(_readAttendance(session, epoch));
      }
    });
  }

  Future<void> _readAttendance(TeacherOccurrence session, int epoch) async {
    final id = session.sessionId!;
    try {
      await _fetchCounts(session);
    } catch (_) {
      // Unknown attendance: card ghi "Chưa kiểm tra được"
    } finally {
      _attendanceRunning--;
    }
    if (!mounted) return;
    setState(() {
      if (epoch == _attendanceEpoch) {
        _attendancePending.remove(id);
        _attendance.putIfAbsent(id, () => null);
      }
    });
  }

  TeacherOccurrence? _heroSession(List<TeacherOccurrence> rows, DateTime now) {
    TeacherOccurrence? due;
    TeacherOccurrence? upcoming;
    for (final row in rows) {
      if (!_isOpenSession(row)) continue;
      final start = teacherScheduleTime(row, row.start);
      final end = teacherScheduleTime(row, row.end);
      if (start == null ||
          end == null ||
          !end.isAfter(start) ||
          !end.isAfter(now))
        continue;
      if (start.isAfter(now)) {
        upcoming ??= row;
      } else {
        if (!row.projected) return row;
        due ??= row;
      }
    }
    return due ?? upcoming;
  }

  String _heroLabel(TeacherOccurrence session, DateTime now) {
    final start = teacherScheduleTime(session, session.start)!;
    final end = teacherScheduleTime(session, session.end)!;
    if (start.isAfter(now)) {
      final minutes = (start.difference(now).inSeconds / 60).ceil().clamp(
        1,
        1440,
      );
      return minutes >= 60
          ? 'Bắt đầu sau ${minutes ~/ 60} giờ ${minutes % 60} phút'
          : 'Bắt đầu sau $minutes phút';
    }
    if (!session.projected) {
      final minutes = (end.difference(now).inSeconds / 60).ceil().clamp(
        1,
        1440,
      );
      return 'Đang diễn ra · Còn $minutes phút';
    }
    return 'Đến giờ dạy';
  }

  void _openAttendance(TeacherOccurrence session) {
    final start = teacherSessionTime(
      teacherDate(session.date),
      session.json['start_time'],
    );
    if (start == null || widget.now().isBefore(start)) return;
    teacherPush<Object?>(
      context,
      TeacherAttendanceScreen(
        api: widget.api,
        classId: session.classId,
        sessionId: session.sessionId!,
        title: session.classData.name,
        sessionDate: teacherDate(session.date),
        startTime: session.start,
        endTime: session.end,
        onSaved: _sessionChanged,
        now: widget.now,
      ),
    );
  }

  Widget _timelineCard(
    TeacherOccurrence session,
    DateTime now, {
    required bool hero,
  }) {
    final liveId =
        session.json['livestream_session_id']?.toString().trim() ?? '';
    final roomLink = session.json['room_link']?.toString().trim() ?? '';
    final phase = session.phase(now);
    Widget card({bool canAttend = false}) => TeacherTimelineCard(
      session: session,
      now: now,
      dot: _dotFor(session, now),
      attendance: _attendance[session.sessionId],
      attendanceFailed:
          _attendance.containsKey(session.sessionId) &&
          _attendance[session.sessionId] == null,
      heroLabel: hero ? _heroLabel(session, now) : null,
      onDetails: () => _navigateToSession(session),
      onPreview: () => _showSessionPreview(context, session),
      onAttendance: canAttend ? () => _openAttendance(session) : null,
      onJoin: hero && (liveId.isNotEmpty || roomLink.isNotEmpty)
          ? () {
              if (liveId.isNotEmpty) {
                teacherPush<void>(
                  context,
                  TeacherLiveSessionScreen(api: widget.api, sessionId: liveId),
                );
              } else {
                launchTeacherUrl(context, roomLink);
              }
            }
          : null,
    );
    if (!_wantsAttendance(session, phase)) return card();
    return FutureBuilder<bool>(
      future: _canManageClass(session.classId),
      builder: (context, snapshot) => card(canAttend: snapshot.data == true),
    );
  }

  bool _wantsAttendance(TeacherOccurrence session, TeacherSessionPhase phase) =>
      widget.api is! TeacherPreviewApi &&
      (session.sessionId?.isNotEmpty ?? false) &&
      session.json['teacher_role'] != 'assistant' &&
      (phase == TeacherSessionPhase.live ||
          phase == TeacherSessionPhase.done &&
              _attendance[session.sessionId]?.complete != true);

  // Swipe chỉ là lối tắt; thẻ luôn có nút tương đương
  Widget _swipeSession(TeacherOccurrence session, DateTime now, Widget child) =>
      TeacherSwipeToAction(
        itemKey: ValueKey((
          session.classId,
          session.sessionId,
          session.json['schedule_id'],
          session.date,
          session.start,
        )),
        icon: Icons.fact_check_outlined,
        label: context.l10n.teacherSessionAttendance,
        color: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        enabled: _wantsAttendance(session, session.phase(now)),
        direction: DismissDirection.startToEnd,
        onAction: () async {
          _openAttendance(session);
          return false;
        },
        child: child,
      );

  /// State 04: Lỗi mạng
  Widget _buildErrorState(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(teacherErrorMessage(error), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _reload,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.tryAgainButton),
            ),
          ],
        ),
      ),
    );
  }

  /// Dòng tổng tháng cuối danh sách
  Widget _buildMonthlySummary(BuildContext context, _ScheduleData data) {
    final cs = Theme.of(context).colorScheme;
    final hours = data.monthMinutes ~/ 60;
    final mins = data.monthMinutes % 60;
    final hoursText = hours > 0
        ? '$hours giờ${mins > 0 ? ' $mins phút' : ''}'
        : context.l10n.teacherLessonMinutes('$mins');

    return Padding(
      padding: AppSpacing.paddingHorizontalLg.copyWith(top: AppSpacing.lg),
      child: Material(
        color: cs.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.borderLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onNavigateToReport == null
              ? null
              : () => widget.onNavigateToReport!(
                  DateTime(_selected.year, _selected.month),
                ),
          child: Padding(
            padding: AppSpacing.paddingMd,
            child: Row(
              children: [
                Icon(Icons.bar_chart_outlined, color: cs.primary, size: 20),
                AppSpacing.hGap8,
                Expanded(
                  child: Text(
                    '${data.monthCompletedSessions} buổi đã dạy · $hoursText · ${_selected.month}/${_selected.year}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: cs.onSurface),
                  ),
                ),
                Icon(Icons.chevron_right, color: cs.onSurfaceVariant, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Data class chứa tất cả dữ liệu cần thiết cho ScheduleScreen
class _ScheduleData {
  const _ScheduleData({
    required this.sessions,
    required this.classes,
    required this.monthCompletedSessions,
    required this.monthMinutes,
  });

  const _ScheduleData.empty()
    : this(
        sessions: const [],
        classes: const [],
        monthCompletedSessions: 0,
        monthMinutes: 0,
      );
  final List<TeacherClassData> classes;
  final List<TeacherOccurrence> sessions;
  final int monthCompletedSessions;
  final int monthMinutes;
}

class _PreviewInfoRow extends StatelessWidget {
  const _PreviewInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 18, color: cs.onSurfaceVariant),
          AppSpacing.hGap8,
          Text(
            label,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
