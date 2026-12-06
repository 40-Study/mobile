import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/classes/teacher_class_sessions_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_editor.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

// Hôm nay theo giờ VN (khớp BE), không theo múi giờ máy
DateTime _today() => teacherVnToday();

DateTime? _date(Map<String, dynamic> s) {
  final d = DateTime.tryParse('${s['date']}');
  return d == null ? null : DateTime(d.year, d.month, d.day);
}

/// Buổi sắp tới (từ hôm nay, chưa xong), tăng dần — dùng chung cho Tổng quan.
List<Map<String, dynamic>> teacherUpcomingSessions(
  List<Map<String, dynamic>> sessions,
) {
  final today = _today();
  return sessions.where((s) {
    final d = _date(s);
    return d != null && !d.isBefore(today) && s['status'] != 'completed';
  }).toList()..sort((a, b) {
    final c = '${a['date']}'.compareTo('${b['date']}');
    return c != 0 ? c : '${a['start_time']}'.compareTo('${b['start_time']}');
  });
}

/// Một dòng buổi: ngày bên trái, "Buổi N – chủ đề", giờ, trạng thái chữ.
class TeacherClassSessionRow extends StatelessWidget {
  const TeacherClassSessionRow({
    super.key,
    required this.session,
    required this.onTap,
  });
  final Map<String, dynamic> session;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = session;
    // Chủ đề đã có "Buổi N" thì không lặp tiền tố
    final title = teacherSessionTitle(
      l10n,
      number: (s['session_number'] as num?)?.toInt(),
      topic: '${s['topic'] ?? ''}',
      fallback: l10n.teacherClassSessionFallback,
    );
    final date = _date(s);
    final status = '${s['status'] ?? 'scheduled'}';
    final today = date != null && date == _today();
    final (String? label, TeacherTone tone) = switch (status) {
      'cancelled' => (teacherStatus(status, l10n: l10n), TeacherTone.neutral),
      'in_progress' => (teacherStatus(status, l10n: l10n), TeacherTone.primary),
      'completed' => (null, TeacherTone.neutral),
      _ when today => (l10n.teacherClassToday, TeacherTone.primary),
      _ when date != null && date.isBefore(_today()) => (
        l10n.teacherAttendanceNotMarked,
        TeacherTone.warning,
      ),
      _ => (null, TeacherTone.neutral),
    };
    return AppListRow(
      key: Key('teacher_session_${s['id']}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      leading: TeacherDateLead(date),
      title: title,
      subtitle: [
        '${teacherTime(s['start_time'])}–${teacherTime(s['end_time'])}',
        if ('${s['room'] ?? ''}'.isNotEmpty) '${s['room']}',
      ].join(' · '),
      trailing: label == null ? null : TeacherStatus(label, tone: tone),
      showChevron: true,
      onTap: onTap,
    );
  }
}

/// Tab Buổi: sắp tới / đã học, lịch cố định, thêm buổi.
class TeacherClassSessionsPanel extends StatefulWidget {
  const TeacherClassSessionsPanel({
    super.key,
    required this.api,
    required this.detail,
    required this.workplaceLabel,
  });
  final TeacherApi api;
  final TeacherClassData detail;
  final String workplaceLabel;
  @override
  State<TeacherClassSessionsPanel> createState() =>
      _TeacherClassSessionsPanelState();
}

class _TeacherClassSessionsPanelState extends State<TeacherClassSessionsPanel>
    with AutomaticKeepAliveClientMixin {
  late final _cubit = TeacherClassSessionsCubit(
    classes: teacherRepo<TeacherClassRepository>(
      widget.api,
      TeacherClassRepositoryImpl.new,
    ),
    schedule: teacherRepo<TeacherScheduleRepository>(
      widget.api,
      TeacherScheduleRepositoryImpl.new,
    ),
    // Đọc lớp mới nhất mỗi lần tải (màn lớp tải lại thì đổi object)
    detail: () => widget.detail,
  )..load();
  @override
  bool get wantKeepAlive => true;
  String get _id => widget.detail.id;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _push(Widget screen) async {
    await teacherPush<Object?>(context, screen);
    if (mounted) await _cubit.refresh();
  }

  Future<void> _deleteSchedule(String scheduleId) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await teacherConfirmSheet(
      context,
      title: l10n.teacherClassDeleteScheduleTitle,
      message: l10n.teacherClassDeleteScheduleMessage,
      confirmLabel: l10n.teacherClassDeleteSchedule,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (!ok || !mounted) return;
    final failure = await _cubit.deleteSchedule(scheduleId);
    if (failure != null && mounted) {
      teacherClassSnack(context, teacherFailureMessage(failure, l10n: l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<
      TeacherClassSessionsCubit,
      TeacherLoadState<TeacherClassSessionsData>
    >(
      bloc: _cubit,
      builder: (context, state) => TeacherLoadView<TeacherClassSessionsData>(
        state: state,
        onRetry: _cubit.load,
        builder: (context, data) {
          final canManage = widget.detail.canSchedule;
          final upcoming = teacherUpcomingSessions(data.sessions);
          final upcomingIds = {for (final s in upcoming) s['id']};
          final past =
              data.sessions
                  .where((s) => !upcomingIds.contains(s['id']))
                  .toList()
                ..sort((a, b) => '${b['date']}'.compareTo('${a['date']}'));
          Widget row(Map<String, dynamic> s) => TeacherClassSessionRow(
            session: s,
            onTap: () => _push(
              TeacherSessionScreen(
                api: widget.api,
                classId: _id,
                sessionId: '${s['id']}',
                workplaceLabel: widget.workplaceLabel,
              ),
            ),
          );
          return RefreshIndicator(
            onRefresh: _cubit.refresh,
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
              children: [
                if (data.sessions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Text(l10n.teacherClassNoSessions),
                  ),
                if (upcoming.isNotEmpty)
                  TeacherSection(
                    title: l10n.teacherClassUpcoming,
                    children: [for (final s in upcoming) row(s)],
                  ),
                if (past.isNotEmpty)
                  TeacherSection(
                    title: l10n.teacherClassPast,
                    children: [for (final s in past) row(s)],
                  ),
                TeacherSection(
                  title: l10n.teacherClassFixedSchedule,
                  actionLabel: canManage ? l10n.teacherClassAdd : null,
                  onAction: () => _push(
                    TeacherScheduleEditor(
                      api: widget.api,
                      classId: _id,
                      recurring: true,
                    ),
                  ),
                  children: [
                    if (data.schedules.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: Text(l10n.teacherClassNoSchedules),
                      ),
                    for (final s in data.schedules) _scheduleRow(s, canManage),
                  ],
                ),
                if (canManage)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        OutlinedButton(
                          onPressed: () => _push(
                            TeacherScheduleEditor(
                              api: widget.api,
                              classId: _id,
                            ),
                          ),
                          child: Text(l10n.teacherClassAddSession),
                        ),
                        OutlinedButton(
                          onPressed: () => _push(
                            TeacherScheduleEditor(
                              api: widget.api,
                              classId: _id,
                              generate: true,
                            ),
                          ),
                          child: Text(l10n.teacherClassGenerateSessions),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _scheduleRow(Map<String, dynamic> row, bool canManage) {
    final l10n = AppLocalizations.of(context)!;
    final day = row['day_of_week'] == 0
        ? l10n.teacherWeekdaySunday
        : l10n.teacherWeekdayNumber('${(row['day_of_week'] as num? ?? 0) + 1}');
    return AppListRow(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      title:
          '$day · ${teacherTime(row['start_time'])}–${teacherTime(row['end_time'])}',
      subtitle: [
        if ('${row['room'] ?? ''}'.isNotEmpty) '${row['room']}',
        if (row['is_active'] == false) l10n.teacherClassScheduleInactive,
      ].join(' · '),
      trailing: canManage
          ? PopupMenuButton<String>(
              tooltip: l10n.teacherClassScheduleActions,
              onSelected: (action) => action == 'edit'
                  ? _push(
                      TeacherScheduleEditor(
                        api: widget.api,
                        classId: _id,
                        scheduleId: '${row['id']}',
                        recurring: true,
                        initial: row,
                      ),
                    )
                  : _deleteSchedule('${row['id']}'),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(l10n.teacherEdit)),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(l10n.teacherClassDeleteRecurring),
                ),
              ],
            )
          : null,
    );
  }
}
