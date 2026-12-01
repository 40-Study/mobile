import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/data/teacher_session_phase.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_complete_session_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_needs_info_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_editor.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_row.dart';
import 'package:study/features/teacher/presentation/widgets/session_card.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_surface.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_visual_elements.dart';
import 'package:study/theme/theme.dart';

class TeacherSessionScreen extends StatefulWidget {
  const TeacherSessionScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.sessionId,
    required this.workplaceLabel,
    this.occurrence,
    this.now = DateTime.now,
  });
  final TeacherApi api;
  final String classId;
  final String? sessionId;
  final String workplaceLabel;
  final TeacherOccurrence? occurrence;
  final DateTime Function() now;
  @override
  State<TeacherSessionScreen> createState() => _TeacherSessionScreenState();
}

class _TeacherSessionScreenState extends State<TeacherSessionScreen> {
  late Future<(TeacherClassData, Map<String, dynamic>)> _future;
  bool _changed = false;
  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<(TeacherClassData, Map<String, dynamic>)> _load() async {
    final detail = TeacherClassData(
      teacherPayload(await widget.api.get('/classes/${widget.classId}')),
    );
    final session = widget.sessionId == null
        ? widget.occurrence!.json
        : teacherPayload(
            await widget.api.get(
              '/classes/${widget.classId}/sessions/${widget.sessionId}',
            ),
          );
    return (detail, session);
  }

  void _reload() => setState(() {
    _future = _load();
  });

  Future<void> _cancel(String className, String schedule) async {
    final cancelled = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _CancelSessionDialog(
        summary: [
          className,
          schedule,
        ].where((line) => line.isNotEmpty).join('\n'),
        onCancel: (reason) => widget.api.delete(
          '/classes/${widget.classId}/sessions/${widget.sessionId}',
          data: {'cancel_reason': reason},
        ),
      ),
    );
    if (cancelled != true || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã hủy buổi dạy.')));
    _markChanged();
  }

  void _markChanged() {
    _changed = true;
    _reload();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_changed,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) Navigator.of(context).pop(true);
    },
    child: Scaffold(
      appBar: AppBar(title: Text(context.l10n.teacherSessionDetailTitle)),
      body: FutureBuilder<(TeacherClassData, Map<String, dynamic>)>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return TeacherErrorView(error: snapshot.error!, onRetry: _reload);
          }
          if (snapshot.connectionState != ConnectionState.done ||
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (detail, session) = snapshot.data!;
          final canManage =
              detail.canManage && widget.api is! TeacherPreviewApi;
          final sessionId = widget.sessionId;
          final projected = sessionId == null;
          final rawDate = widget.occurrence != null && projected
              ? teacherDate(widget.occurrence!.date)
              : session['date']?.toString() ?? '';
          final sessionDate = DateTime.tryParse(rawDate.split('T').first);
          final date = sessionDate == null ? rawDate : teacherDate(sessionDate);
          final displayDate = sessionDate == null
              ? date
              : DateFormat('dd/MM/yyyy').format(sessionDate);
          final start = teacherTime(session['start_time']);
          final end = teacherTime(session['end_time']);
          final schedule = [
            displayDate,
            if (start.isNotEmpty && end.isNotEmpty) '$start–$end',
          ].where((value) => value.isNotEmpty).join(' · ');
          final status = session['status']?.toString() ?? 'scheduled';
          final cancelled = status == 'cancelled';
          final phase = teacherSessionPhase(
            status: status,
            date: date,
            startTime: session['start_time'],
            endTime: session['end_time'],
            now: widget.now(),
            projected: projected,
          );
          final role =
              (session['teacher_role'] ??
                      widget.occurrence?.json['teacher_role'])
                  ?.toString();
          final isAssistant = role == 'assistant';
          final confirmStatus =
              (session['hour_confirmation_status'] ??
                      widget.occurrence?.json['hour_confirmation_status'])
                  ?.toString();
          final needsInfo = confirmStatus == 'needs_info';
          final rejectionReason =
              (session['rejection_reason'] ??
                      widget.occurrence?.json['rejection_reason'])
                  ?.toString()
                  .trim() ??
              '';
          final roomLink =
              (session['room_link'] ?? widget.occurrence?.json['room_link'])
                  ?.toString()
                  .trim() ??
              '';
          final livestreamId =
              (session['livestream_session_id'] ??
                      widget.occurrence?.json['livestream_session_id'])
                  ?.toString()
                  .trim() ??
              '';
          final canJoin =
              !cancelled && (livestreamId.isNotEmpty || roomLink.isNotEmpty);
          final canEdit =
              canManage && !cancelled && !isAssistant && sessionId != null;
          final canAttend = canEdit && phase.started;
          // Buổi đã bắt đầu: server không cho hủy, giờ dạy không sửa trên app
          final canReschedule =
              canEdit && !phase.started && status == 'scheduled';
          final canOpenRecurring = projected && canManage && !isAssistant;
          final cs = Theme.of(context).colorScheme;
          final tt = Theme.of(context).textTheme;
          final topic = session['topic']?.toString().trim() ?? '';
          final notes = session['notes']?.toString().trim() ?? '';
          final room = session['room']?.toString().trim() ?? '';
          final cancelReason =
              session['cancel_reason']?.toString().trim() ?? '';
          Future<void> openEditor() async {
            final result = await teacherPush<bool>(
              context,
              TeacherScheduleEditor(
                api: widget.api,
                classId: detail.id,
                sessionId: sessionId,
                initial: session,
              ),
            );
            if (mounted && result == true) _markChanged();
          }

          final actions = <(IconData, String, VoidCallback)>[
            if (needsInfo && sessionId != null)
              (
                Icons.info_outline,
                'Xem yêu cầu bổ sung',
                () => teacherPush<void>(
                  context,
                  TeacherNeedsInfoScreen(
                    api: widget.api,
                    classId: detail.id,
                    sessionId: sessionId,
                    className: detail.name,
                    date: date,
                    isAssistant: isAssistant,
                    initial: {...?widget.occurrence?.json, ...session},
                  ),
                ),
              ),
            if (canAttend)
              (
                Icons.fact_check_outlined,
                context.l10n.teacherSessionAttendance,
                () => teacherPush<Object?>(
                  context,
                  TeacherAttendanceScreen(
                    onSaved: _markChanged,
                    api: widget.api,
                    classId: detail.id,
                    sessionId: sessionId,
                    title: detail.name,
                    sessionDate: date,
                    startTime: start,
                    endTime: end,
                    now: widget.now,
                  ),
                ),
              ),
            if (canJoin)
              (
                Icons.videocam_outlined,
                context.l10n.teacherLiveJoin,
                () {
                  if (livestreamId.isNotEmpty) {
                    teacherPush<void>(
                      context,
                      TeacherLiveSessionScreen(
                        api: widget.api,
                        sessionId: livestreamId,
                      ),
                    );
                  } else {
                    launchTeacherUrl(context, roomLink);
                  }
                },
              ),
            if (canOpenRecurring)
              (
                Icons.calendar_month_outlined,
                'Mở lịch định kỳ',
                () => teacherPush<void>(
                  context,
                  TeacherClassScreen(
                    api: widget.api,
                    classId: detail.id,
                    workplaceLabel: widget.workplaceLabel,
                    openRecurringSchedules: true,
                    onChanged: _markChanged,
                  ),
                ),
              ),
            if (canAttend)
              (
                Icons.notes_outlined,
                'Nội dung đã dạy',
                () async {
                  final saved = await teacherPush<bool>(
                    context,
                    TeacherSessionNotesScreen(
                      onAttendanceSaved: _markChanged,
                      api: widget.api,
                      classId: detail.id,
                      sessionId: sessionId,
                      className: detail.name,
                      date: date,
                      now: widget.now,
                    ),
                  );
                  if (saved == true && mounted) _markChanged();
                },
              ),
          ];
          final primary = actions.firstOrNull;

          final showsConfirmation =
              needsInfo ||
              confirmStatus == 'confirmed' ||
              confirmStatus == 'pending';
          final hasContent =
              topic.isNotEmpty || notes.isNotEmpty || room.isNotEmpty;
          final notices = [
            if (cancelled && cancelReason.isNotEmpty)
              context.l10n.teacherSessionCancelledReason('$cancelReason'),
            if (detail.archived) context.l10n.teacherClassToolsArchived,
            if (canEdit && phase == TeacherSessionPhase.soon)
              'Điểm danh mở lúc $start.',
            if (role == 'substitute')
              'Người dạy thay chỉ xem được buổi được giao.',
          ];
          final related = <(IconData, String, VoidCallback)>[
            ...actions.skip(1),
            if (role != 'substitute')
              (
                Icons.school_outlined,
                'Lớp và học viên',
                () => teacherPush<Object?>(
                  context,
                  TeacherClassScreen(
                    api: widget.api,
                    classId: detail.id,
                    workplaceLabel: widget.workplaceLabel,
                    onChanged: _markChanged,
                  ),
                ),
              ),
            (
              Icons.video_camera_front_outlined,
              'Phiên trực tuyến của lớp',
              () => teacherPush<Object?>(
                context,
                TeacherLiveSessionsScreen(api: widget.api, classId: detail.id),
              ),
            ),
          ];

          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              try {
                await _future;
              } catch (_) {
                // FutureBuilder đã hiện lỗi
              }
            },
            child: SafeArea(
              top: false,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: AppSpacing.paddingLg,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: AppRadius.borderLg,
                    ),
                    child: Padding(
                      padding: AppSpacing.paddingLg,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  detail.name,
                                  style: tt.titleLarge?.copyWith(
                                    color: cs.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (canReschedule)
                                PopupMenuButton<bool>(
                                  tooltip: context.l10n.teacherSessionManage,
                                  iconColor: cs.onPrimaryContainer,
                                  onSelected: (cancel) {
                                    if (cancel) {
                                      _cancel(detail.name, schedule);
                                    } else {
                                      openEditor();
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                      value: false,
                                      child: Text(
                                        context.l10n.teacherSessionEdit,
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: true,
                                      child: Text(
                                        context.l10n.teacherSessionCancel,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          AppSpacing.vGap8,
                          Wrap(
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.sm,
                            children: [
                              if (displayDate.isNotEmpty)
                                _SessionMeta(
                                  icon: Icons.calendar_today_outlined,
                                  text: displayDate,
                                ),
                              if (start.isNotEmpty && end.isNotEmpty)
                                _SessionMeta(
                                  icon: Icons.schedule,
                                  text: '$start–$end',
                                ),
                              if (widget.workplaceLabel.trim().isNotEmpty)
                                _SessionMeta(
                                  icon: Icons.place_outlined,
                                  text: widget.workplaceLabel,
                                ),
                            ],
                          ),
                          AppSpacing.vGap12,
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: [
                              TeacherSessionStatusLabel(
                                label: phase.label,
                                status: phase.name,
                              ),
                              if (role == 'main' ||
                                  role == 'substitute' ||
                                  role == 'assistant')
                                TeacherRoleBadge(role: role!),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (hasContent ||
                      showsConfirmation ||
                      notices.isNotEmpty) ...[
                    AppSpacing.vGap12,
                    TeacherSurface(
                      showShadow: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (notices.isNotEmpty) ...[
                            for (final notice in notices)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.xs,
                                ),
                                child: Text(
                                  notice,
                                  style: tt.bodyMedium?.copyWith(
                                    color: cancelled
                                        ? cs.error
                                        : cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                          ],
                          if (hasContent) ...[
                            if (notices.isNotEmpty) AppSpacing.vGap8,
                            Text(
                              topic.isEmpty && notes.isNotEmpty
                                  ? 'Nội dung đã dạy'
                                  : context.l10n.teacherSessionContent,
                              style: tt.titleSmall,
                            ),
                            if (topic.isNotEmpty) ...[
                              AppSpacing.vGap4,
                              Text(topic, style: tt.bodyLarge),
                            ],
                            if (notes.isNotEmpty) ...[
                              AppSpacing.vGap4,
                              Text(
                                notes,
                                style: tt.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                            if (room.isNotEmpty) ...[
                              AppSpacing.vGap8,
                              Text(
                                context.l10n.teacherSessionRoom('$room'),
                                style: tt.bodyMedium,
                              ),
                            ],
                          ],
                          if (showsConfirmation) ...[
                            if (hasContent || notices.isNotEmpty)
                              const Divider(height: AppSpacing.xl),
                            Text('Xác nhận giờ dạy', style: tt.titleSmall),
                            AppSpacing.vGap4,
                            Text(
                              switch (confirmStatus) {
                                'needs_info' => 'Cần bổ sung',
                                'confirmed' => 'Đã xác nhận',
                                'pending' => 'Chờ xác nhận',
                                _ => 'Chưa có thông tin xác nhận',
                              },
                              style: tt.bodyMedium?.copyWith(
                                color: needsInfo
                                    ? cs.error
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                            if (needsInfo && rejectionReason.isNotEmpty) ...[
                              AppSpacing.vGap4,
                              Text(rejectionReason, style: tt.bodyMedium),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (primary != null) ...[
                    AppSpacing.vGap16,
                    FilledButton.icon(
                      onPressed: primary.$3,
                      icon: Icon(primary.$1),
                      label: Text(primary.$2),
                    ),
                  ],
                  AppSpacing.vGap12,
                  TeacherSurface(
                    showShadow: false,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < related.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 1, indent: AppSpacing.lg),
                          ListTile(
                            leading: Icon(related[i].$1, color: cs.primary),
                            title: Text(related[i].$2),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: related[i].$3,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _CancelSessionDialog extends StatefulWidget {
  const _CancelSessionDialog({required this.summary, required this.onCancel});
  final String summary;
  final Future<dynamic> Function(String reason) onCancel;

  @override
  State<_CancelSessionDialog> createState() => _CancelSessionDialogState();
}

class _CancelSessionDialogState extends State<_CancelSessionDialog> {
  String _reason = '';
  bool _busy = false;
  Object? _error;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onCancel(_reason.trim());
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: const Text('Hủy buổi dạy?'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.summary),
            AppSpacing.vGap12,
            TextField(
              maxLines: 3,
              readOnly: _busy,
              decoration: InputDecoration(
                labelText: context.l10n.teacherSessionCancelReason,
              ),
              onChanged: (value) => setState(() => _reason = value),
            ),
            if (_error case final error?) ...[
              AppSpacing.vGap12,
              Semantics(
                liveRegion: true,
                child: Text(
                  'Chưa hủy được buổi dạy. ${teacherErrorMessage(error)}',
                  style: TextStyle(color: cs.error),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context, false),
            child: const Text('Giữ buổi'),
          ),
          FilledButton(
            onPressed: _busy || _reason.trim().isEmpty ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: cs.error,
              foregroundColor: cs.onError,
            ),
            child: Text(_busy ? 'Đang hủy…' : 'Hủy buổi dạy'),
          ),
        ],
      ),
    );
  }
}

class _SessionMeta extends StatelessWidget {
  const _SessionMeta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppIconSize.sm, color: color),
        AppSpacing.hGap4,
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
