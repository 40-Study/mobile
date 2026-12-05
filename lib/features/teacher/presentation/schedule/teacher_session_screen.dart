import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_request_form_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_live_session_form_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_editor.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_row.dart';
import 'package:study/features/teacher/presentation/students/teacher_absence_requests_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_room_picker.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class _SessionData {
  _SessionData(this.detail, this.session, this.absences, this.attendance);
  final TeacherClassData detail;
  final Map<String, dynamic> session;
  final List<TeacherAbsenceRequest> absences;
  final Map<String, ({String? id, String status, String note})>? attendance;
}

/// Chi tiết buổi: tiêu đề + trạng thái, cặp nhãn–giá trị, xin vắng, Live + Điểm danh.
class TeacherSessionScreen extends StatefulWidget {
  const TeacherSessionScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.sessionId,
    required this.workplaceLabel,
    this.occurrence,
  });
  final TeacherApi api;
  final String classId;
  final String? sessionId;
  final String workplaceLabel;
  final TeacherOccurrence? occurrence;
  @override
  State<TeacherSessionScreen> createState() => _TeacherSessionScreenState();
}

class _TeacherSessionScreenState extends State<TeacherSessionScreen> {
  late Future<_SessionData> _future;
  late String? _sessionId = widget.sessionId;
  bool _saving = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_SessionData> _load() async {
    final detail = TeacherClassData(
      teacherPayload(await widget.api.get('/classes/${widget.classId}')),
    );
    detail.json['_schedule_write'] = await teacherScheduleWriteAccess(
      widget.api,
      detail,
    );
    final id = _sessionId;
    if (id == null) {
      return _SessionData(detail, widget.occurrence!.json, const [], null);
    }
    final session = teacherPayload(
      await widget.api.get('/classes/${widget.classId}/sessions/$id'),
    );
    // Phần phụ: lỗi không chặn màn chính
    var absences = const <TeacherAbsenceRequest>[];
    Map<String, ({String? id, String status, String note})>? attendance;
    try {
      absences = await teacherSessionAbsences(
        widget.api,
        classId: widget.classId,
        sessionId: id,
      );
    } catch (_) {}
    if (_phase(session) == TeacherSessionPhase.done) {
      try {
        attendance = await teacherSessionAttendances(widget.api, id);
      } catch (_) {}
    }
    return _SessionData(detail, session, absences, attendance);
  }

  void _reload() => setState(() {
    _future = _load();
  });

  DateTime get _fallbackDate => widget.occurrence?.date ?? DateTime.now();

  DateTime _date(Map<String, dynamic> s) =>
      DateTime.tryParse('${s['date']}') ?? _fallbackDate;

  TeacherSessionPhase _phase(Map<String, dynamic> s) => teacherSessionPhase(
    status: '${s['status'] ?? 'scheduled'}',
    projected: _sessionId == null,
    start: teacherAt(_date(s), teacherTime(s['start_time'])),
    end: teacherAt(_date(s), teacherTime(s['end_time'])),
  );

  Future<void> _cancel() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final yes = await teacherConfirmSheet(
      context,
      title: l10n.teacherSchedCancelTitle,
      message: l10n.teacherSchedCancelMessage,
      confirmLabel: l10n.teacherSchedCancelSession,
      cancelLabel: l10n.teacherSchedKeepSession,
      danger: true,
      extra: TextField(
        controller: controller,
        maxLines: 2,
        decoration: InputDecoration(labelText: l10n.teacherSessionCancelReason),
      ),
    );
    final reason = controller.text.trim();
    controller.dispose();
    if (!yes || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.put(
        '/classes/${widget.classId}/sessions/$_sessionId',
        data: {'status': 'cancelled', 'cancel_reason': reason},
      );
      if (mounted) _reload();
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _edit(TeacherClassData detail, Map<String, dynamic> s) async {
    await teacherPush<Object?>(
      context,
      TeacherScheduleEditor(
        api: widget.api,
        classId: detail.id,
        sessionId: _sessionId,
        initial: s,
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _more(TeacherClassData detail, Map<String, dynamic> s) async {
    final l10n = AppLocalizations.of(context)!;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: teacherDivided(sheet, [
            ListTile(
              minTileHeight: 56,
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.teacherSchedEditSession),
              onTap: () => Navigator.pop(sheet, 'edit'),
            ),
            if (detail.canManage)
              ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.event_busy_outlined),
                title: Text(l10n.teacherSchedRequestLeave),
                onTap: () => Navigator.pop(sheet, 'leave'),
              ),
            ListTile(
              minTileHeight: 56,
              leading: Icon(
                Icons.cancel_outlined,
                color: Theme.of(sheet).colorScheme.error,
              ),
              title: Text(
                l10n.teacherSchedCancelSession,
                style: TextStyle(color: Theme.of(sheet).colorScheme.error),
              ),
              onTap: () => Navigator.pop(sheet, 'cancel'),
            ),
          ]),
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'edit':
        await _edit(detail, s);
      case 'leave':
        await teacherPush<Object?>(
          context,
          TeacherLeaveRequestFormScreen(api: widget.api, sessionId: _sessionId),
        );
      case 'cancel':
        await _cancel();
    }
  }

  /// Mở buổi live; quay về thì tải lại vì End live làm BE chuyển buổi sang
  /// completed + cắt end_time.
  Future<void> _openLive(String liveId) async {
    await teacherPush<Object?>(
      context,
      TeacherLiveSessionScreen(api: widget.api, sessionId: liveId),
    );
    if (mounted) _reload();
  }

  Future<void> _live(TeacherClassData detail, Map<String, dynamic> s) async {
    final liveId = s['livestream_session_id']?.toString();
    if (liveId != null) return _openLive(liveId);
    final l10n = AppLocalizations.of(context)!;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: teacherDivided(sheet, [
            ListTile(
              minTileHeight: 56,
              leading: const Icon(Icons.add_rounded),
              title: Text(l10n.teacherSchedCreateLive),
              onTap: () => Navigator.pop(sheet, 'new'),
            ),
            ListTile(
              minTileHeight: 56,
              leading: const Icon(Icons.videocam_outlined),
              title: Text(l10n.teacherSchedClassLives),
              onTap: () => Navigator.pop(sheet, 'list'),
            ),
          ]),
        ),
      ),
    );
    if (!mounted || action == null) return;
    await teacherPush<Object?>(
      context,
      action == 'new'
          ? TeacherLiveSessionFormScreen(
              api: widget.api,
              organizationId: detail.organizationId,
              classId: detail.id,
            )
          : TeacherLiveSessionsScreen(api: widget.api, classId: detail.id),
    );
    // Có thể đã start/end live trong đó → buổi đổi trạng thái/giờ
    if (mounted) _reload();
  }

  void _attendance(TeacherClassData detail, Map<String, dynamic> s) {
    final l10n = AppLocalizations.of(context)!;
    final number = (s['session_number'] as num?)?.toInt();
    teacherPush<Object?>(
      context,
      TeacherAttendanceScreen(
        api: widget.api,
        classId: detail.id,
        sessionId: _sessionId!,
        title: number != null && number > 0
            ? '${detail.name} · ${l10n.teacherSchedSessionNo(number)}'
            : '${detail.name} · ${teacherShortDay(_date(s))}',
      ),
    ).then((_) {
      if (mounted) _reload();
    });
  }

  Future<void> _createForAttendance(
    TeacherClassData detail,
    Map<String, dynamic> s,
  ) async {
    final occurrence = widget.occurrence!;
    final scheduleId = occurrence.json['schedule_id']?.toString();
    // Buổi chiếu từ lịch lặp → tạo đúng buổi của ngày đó (giữ schedule_id)
    if (scheduleId != null && scheduleId.isNotEmpty) {
      setState(() {
        _saving = true;
        _error = null;
      });
      try {
        final id = await teacherCreateSessionFromSchedule(
          widget.api,
          classId: detail.id,
          scheduleId: scheduleId,
          date: occurrence.date,
        );
        if (!mounted) return;
        if (id != null) _sessionId = id;
        _reload();
      } catch (error) {
        if (mounted) setState(() => _error = error);
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      return;
    }
    final result = await teacherPush<Object?>(
      context,
      TeacherScheduleEditor(
        api: widget.api,
        classId: detail.id,
        initialDate: widget.occurrence!.date,
        initial: s,
      ),
    );
    if (mounted) {
      if (result is String) _sessionId = result;
      _reload();
    }
  }

  String _attendanceSummary(
    AppLocalizations l10n,
    Map<String, ({String? id, String status, String note})> rows,
  ) {
    int n(String s) => rows.values.where((r) => r.status == s).length;
    return [
      l10n.teacherAttCountPresent(n('present')),
      if (n('late') > 0) l10n.teacherAttCountLate(n('late')),
      if (n('absent') > 0) l10n.teacherAttCountAbsent(n('absent')),
      if (n('excused') > 0) l10n.teacherAttCountExcused(n('excused')),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<_SessionData>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final session = data?.session ?? const <String, dynamic>{};
        final detail = data?.detail;
        final phase = data == null ? null : _phase(session);
        final canManage = detail?.canSchedule ?? false;
        _attendanceCount = data?.attendance?.length;
        final menu =
            canManage &&
            _sessionId != null &&
            phase != TeacherSessionPhase.cancelled &&
            phase != TeacherSessionPhase.done;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.teacherSchedTitle),
            actions: [
              if (menu)
                IconButton(
                  key: const Key('teacher_session_more'),
                  tooltip: l10n.teacherSchedMore,
                  onPressed: _saving ? null : () => _more(detail!, session),
                  icon: const Icon(Icons.more_horiz_rounded),
                ),
            ],
          ),
          bottomNavigationBar: data == null
              ? null
              : _footer(context, data.detail, session, phase!),
          body: snapshot.hasError
              ? TeacherErrorView(error: snapshot.error!, onRetry: _reload)
              : data == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: () async {
                    _reload();
                    await _future;
                  },
                  child: _body(context, data, phase!),
                ),
        );
      },
    );
  }

  Widget? _footer(
    BuildContext context,
    TeacherClassData detail,
    Map<String, dynamic> s,
    TeacherSessionPhase phase,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (phase == TeacherSessionPhase.cancelled) return null;
    // Tạo buổi / live cần quyền ghi lớp; điểm danh theo quyền của buổi
    final canMark = teacherCanMarkAttendance(s, detail);
    final List<Widget> buttons;
    if (phase == TeacherSessionPhase.projected) {
      if (!detail.canSchedule) return null;
      buttons = [
        Expanded(
          child: FilledButton(
            key: const Key('teacher_session_create'),
            onPressed: _saving ? null : () => _createForAttendance(detail, s),
            child: Text(l10n.teacherSessionCreateForAttendance),
          ),
        ),
      ];
    } else if (!canMark) {
      // Chỉ xem điểm danh (vd. trợ giảng): còn nút Live nếu quản lý được lớp
      if (!detail.canManage || phase == TeacherSessionPhase.done) return null;
      buttons = [
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('teacher_session_live'),
            onPressed: _saving ? null : () => _live(detail, s),
            icon: const Icon(Icons.videocam_outlined),
            label: Text(l10n.teacherSchedLiveBtn),
          ),
        ),
      ];
    } else if (phase == TeacherSessionPhase.done) {
      final has = (_attendanceCount ?? 0) > 0;
      buttons = [
        Expanded(
          child: has
              ? OutlinedButton(
                  key: const Key('teacher_open_attendance'),
                  onPressed: _saving ? null : () => _attendance(detail, s),
                  child: Text(l10n.teacherSchedEditAttendance),
                )
              : FilledButton(
                  key: const Key('teacher_open_attendance'),
                  onPressed: _saving ? null : () => _attendance(detail, s),
                  child: Text(l10n.teacherSessionAttendance),
                ),
        ),
      ];
    } else {
      buttons = [
        OutlinedButton.icon(
          key: const Key('teacher_session_live'),
          onPressed: _saving ? null : () => _live(detail, s),
          icon: const Icon(Icons.videocam_outlined),
          label: Text(l10n.teacherSchedLiveBtn),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: FilledButton(
            key: const Key('teacher_open_attendance'),
            onPressed: _saving ? null : () => _attendance(detail, s),
            child: Text(l10n.teacherSessionAttendance),
          ),
        ),
      ];
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Row(children: buttons),
      ),
    );
  }

  int? _attendanceCount;

  Widget _body(
    BuildContext context,
    _SessionData data,
    TeacherSessionPhase phase,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final s = data.session;
    final detail = data.detail;
    final number = (s['session_number'] as num?)?.toInt();
    final topic = '${s['topic'] ?? ''}'.trim();
    final notes = '${s['notes'] ?? ''}'.trim();
    final room = '${s['room'] ?? ''}'.trim();
    final title = teacherSessionTitle(l10n, number: number, topic: topic);
    final date = _date(s);
    final headcount = s['student_count'];
    final liveId = s['livestream_session_id']?.toString();
    final showAbsences =
        data.absences.isNotEmpty &&
        (phase == TeacherSessionPhase.upcoming ||
            phase == TeacherSessionPhase.inProgress);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        TeacherDetailHeader(
          overline: detail.name,
          title: title.isEmpty ? detail.name : title,
          status: TeacherStatus(phase.label(l10n), tone: phase.tone),
        ),
        TeacherSection(
          children: [
            TeacherKeyValue(
              l10n.teacherSchedTime,
              '${teacherShortDay(date).replaceFirst(' · ', ' ')} · ${teacherTime(s['start_time'])}–${teacherTime(s['end_time'])}',
            ),
            if (detail.organizationId != null &&
                (s['room_id'] ?? detail.json['room_id']) != null)
              TeacherRoomLabel(
                api: widget.api,
                organizationId: detail.organizationId!,
                roomId: '${s['room_id'] ?? detail.json['room_id']}',
              )
            else if (room.isNotEmpty)
              TeacherKeyValue(l10n.teacherSchedRoom, room),
            InkWell(
              onTap: () => teacherPush<Object?>(
                context,
                TeacherClassScreen(
                  api: widget.api,
                  classId: detail.id,
                  workplaceLabel: widget.workplaceLabel,
                ),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: [
                    Text(
                      l10n.teacherSchedClass,
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        detail.name,
                        textAlign: TextAlign.end,
                        style: tt.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (headcount is num)
              TeacherKeyValue(l10n.teacherSchedHeadcount, '$headcount'),
            if (data.attendance != null && data.attendance!.isNotEmpty)
              TeacherKeyValue(
                l10n.teacherSchedAttendance,
                _attendanceSummary(l10n, data.attendance!),
              ),
            if (phase == TeacherSessionPhase.cancelled)
              TeacherKeyValue(
                l10n.teacherSchedReason,
                '${s['cancel_reason'] ?? ''}'.trim().isEmpty
                    ? l10n.teacherSessionNoReason
                    : '${s['cancel_reason']}',
              ),
          ],
        ),
        if (detail.archived) TeacherNote(text: l10n.teacherSessionArchived),
        if (showAbsences)
          TeacherSection(
            title: l10n.teacherSchedAbsence,
            children: [
              for (final r in data.absences)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: 56,
                  title: Text(r.studentName),
                  subtitle: Text(
                    r.reason,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: TeacherStatus(
                    teacherStatus(r.status, l10n: l10n),
                    tone: switch (r.status) {
                      'approved' => TeacherTone.success,
                      'rejected' => TeacherTone.danger,
                      'pending' => TeacherTone.warning,
                      _ => TeacherTone.neutral,
                    },
                  ),
                  onTap: () async {
                    await teacherPush<Object?>(
                      context,
                      TeacherAbsenceRequestDetail(api: widget.api, request: r),
                    );
                    if (mounted) _reload();
                  },
                ),
            ],
          ),
        if (topic.isNotEmpty || notes.isNotEmpty)
          TeacherSection(
            title: l10n.teacherSchedContent,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  [
                    if (topic.isNotEmpty) topic,
                    if (notes.isNotEmpty) notes,
                  ].join('\n'),
                  style: tt.bodyMedium,
                ),
              ),
            ],
          ),
        if (liveId != null && phase != TeacherSessionPhase.cancelled)
          TeacherSection(
            title: l10n.teacherSchedOnline,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 56,
                title: Text(l10n.teacherSchedLiveOfClass),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _openLive(liveId),
              ),
            ],
          ),
        if (_error != null)
          TeacherNote(
            text: l10n.teacherSessionUpdateFailed(
              teacherErrorMessage(_error!, l10n: l10n),
            ),
            tone: TeacherTone.danger,
          ),
      ],
    );
  }
}
