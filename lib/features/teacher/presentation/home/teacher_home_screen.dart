import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_todo_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_row.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_absence_requests_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/ui/components/components.dart';

class TeacherHomeScreen extends StatefulWidget {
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
  State<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  int _revision = 0;

  /// Số mới từ màn Việc bài tập (/todo không cache), ưu tiên hơn /todo/count
  /// (cache 30 giây) tới lần tải lại kế tiếp.
  TeacherTodoCount? _todoFresh;
  void _reload() => setState(() {
    _todoFresh = null;
    _revision++;
  });

  Future<void> _todo() async {
    await teacherPush<void>(
      context,
      TeacherAssignmentTodoScreen(
        api: widget.api,
        organizationId: widget.organizationId,
        onCounts: (counts) {
          if (mounted) setState(() => _todoFresh = counts);
          widget.onTodoCounts?.call(counts);
        },
      ),
    );
  }

  Future<void> _session(TeacherOccurrence session) async {
    if (teacherSessionLockedTap(context, session)) return;
    await teacherPush<Object?>(
      context,
      TeacherSessionScreen(
        api: widget.api,
        classId: session.classId,
        sessionId: session.sessionId,
        occurrence: session,
        workplaceLabel: widget.workplaceLabel,
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _attendance(TeacherOccurrence session) async {
    // Buổi chưa sinh session_id → mở chi tiết buổi để tạo trước
    if (session.sessionId == null) return _session(session);
    if (teacherSessionLockedTap(context, session)) return;
    await teacherPush<Object?>(
      context,
      TeacherAttendanceScreen(
        api: widget.api,
        classId: session.classId,
        sessionId: session.sessionId!,
        title: session.classData.name,
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _live(String id) async {
    await teacherPush<Object?>(
      context,
      TeacherLiveSessionScreen(api: widget.api, sessionId: id),
    );
    if (mounted) _reload();
  }

  Future<void> _absence() async {
    await teacherPush<void>(
      context,
      TeacherAbsenceRequestsScreen(api: widget.api),
    );
    if (mounted) _reload();
  }

  Future<_HomeData> _load(DateTime today) async {
    final (classes, rows) = await teacherScheduleLoad(
      widget.api,
      widget.organizationId,
      today,
      today,
    );
    final sessions = rows.where((s) => s.status != 'cancelled').toList();
    // Đơn chờ duyệt là phụ: lỗi thì vẫn hiện lịch
    List<TeacherAbsenceRequest> pending = const [];
    try {
      // Đếm mọi đơn chờ của lớp trong workplace, không chỉ lớp hôm nay
      final scope = {for (final c in classes) c.id};
      pending = (await teacherAbsenceRequests(widget.api, status: 'pending'))
          .where(
            (r) => widget.organizationId == null || scope.contains(r.classId),
          )
          .toList();
    } catch (_) {}
    // Live đang phát có thể không thuộc lịch hôm nay (phòng mở tay) → lấy riêng
    List<Map<String, dynamic>> lives = const [];
    try {
      final scope = {for (final c in classes) c.id};
      lives =
          (await teacherAllPages(
            widget.api,
            '/livestream',
            'data',
            query: {'status': 'live'},
          )).where((e) {
            final classId = e['class_id']?.toString();
            return classId == null || classId.isEmpty
                ? widget.organizationId == null
                : scope.contains(classId);
          }).toList();
    } catch (_) {}
    // Việc bài tập là phụ: lỗi thì ẩn dòng
    TeacherTodoCount? todo;
    try {
      todo = await teacherAssignmentTodoCount(widget.api);
    } catch (_) {}
    return _HomeData(sessions, pending, lives, todo);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Ngày/giờ theo giờ VN (khớp BE), không theo múi giờ máy
    final now = DateTime.now();
    final today = teacherVnToday(now);
    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: TeacherAsyncView<_HomeData>(
        refreshToken: _revision,
        load: () => _load(today),
        builder: (context, data) {
          final sessions = data.sessions;
          final todoCounts = _todoFresh ?? data.todo;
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
                  onAction: widget.onSchedule,
                ),
              ],
            );
          }
          final active = sessions
              .where((s) => s.status != 'cancelled')
              .toList();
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
          final next = upcoming.isEmpty ? null : upcoming.first;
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
          final done = active.where((s) => s.status == 'completed').length;
          final todo = <Widget>[
            if (todoBadge > 0)
              AppListRow(
                key: const Key('teacher_home_assignment_todo'),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                title: l10n.teacherTodoTitle,
                subtitle: teacherTodoSummary(l10n, todoCounts!),
                trailing: TeacherStatus(
                  '$todoBadge',
                  tone: TeacherTone.warning,
                ),
                showChevron: true,
                onTap: _todo,
              ),
            if (data.pending.isNotEmpty)
              AppListRow(
                key: const Key('teacher_home_absence'),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                title: l10n.teacherHomeAbsenceCount(data.pending.length),
                subtitle: {
                  for (final r in data.pending) r.className,
                }.join(', '),
                trailing: TeacherStatus(
                  l10n.teacherRequestPending,
                  tone: TeacherTone.warning,
                ),
                showChevron: true,
                onTap: _absence,
              ),
            for (final s in unmarked)
              AppListRow(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                title: l10n.teacherHomeAttendanceFor(s.classData.name),
                subtitle: l10n.teacherHomeSessionEnded(s.start),
                trailing: TeacherStatus(
                  l10n.teacherHomeUnmarked,
                  tone: TeacherTone.danger,
                ),
                showChevron: true,
                onTap: () => _attendance(s),
              ),
          ];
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
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        leading: Icon(
                          Icons.videocam_rounded,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        title: '${e['title'] ?? ''}',
                        subtitle: e['class_name'] as String?,
                        showChevron: true,
                        onTap: () => _live('${e['id']}'),
                      ),
                  ],
                ),
              if (todo.isNotEmpty)
                TeacherSection(title: l10n.teacherHomeTodo, children: todo),
              if (next != null)
                _NextSession(
                  session: next,
                  live: next.status == 'in_progress',
                  onOpen: () => _session(next),
                  onAttendance: () => _attendance(next),
                ),
              TeacherSection(
                title: l10n.teacherHomeTodaySchedule,
                actionLabel: l10n.teacherHomeViewSchedule,
                onAction: widget.onSchedule,
                children: [
                  if (active.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(l10n.teacherHomeNoSessionToday),
                    )
                  else ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: TeacherInlineStats(
                        items: [
                          ('${active.length}', l10n.teacherHomeSessionsWord),
                          ('$done', l10n.teacherHomeDoneWord),
                        ],
                      ),
                    ),
                    for (final s in active)
                      AppListRow(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        leading: _TimeBlock(start: s.start, end: s.end),
                        title: s.classData.name,
                        subtitle: s.topic.isEmpty ? null : s.topic,
                        trailing: overlap.contains(s)
                            ? TeacherStatus(
                                l10n.teacherHomeOverlap,
                                tone: TeacherTone.warning,
                              )
                            : TeacherStatus(
                                teacherStatus(s.status, l10n: l10n),
                                tone: switch (s.status) {
                                  'completed' => TeacherTone.success,
                                  'in_progress' => TeacherTone.primary,
                                  _ => TeacherTone.neutral,
                                },
                              ),
                        onTap: () => _session(s),
                      ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HomeData {
  const _HomeData(this.sessions, this.pending, this.lives, this.todo);
  final List<TeacherOccurrence> sessions;
  final List<TeacherAbsenceRequest> pending;
  final List<Map<String, dynamic>> lives;

  /// null = không tải được số việc bài tập.
  final TeacherTodoCount? todo;
}

/// Giờ bắt đầu đậm + giờ kết thúc nhỏ bên dưới.
class _TimeBlock extends StatelessWidget {
  const _TimeBlock({required this.start, required this.end});
  final String start;
  final String end;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return SizedBox(
      width: 48,
      child: Column(
        children: [
          Text(
            start,
            style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          Text(
            end,
            style: tt.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Tiếp theo" / "Đang dạy": tên lớp làm tiêu đề, nút chiếm cả dòng riêng.
class _NextSession extends StatelessWidget {
  const _NextSession({
    required this.session,
    required this.live,
    required this.onOpen,
    required this.onAttendance,
  });
  final TeacherOccurrence session;
  final bool live;
  final VoidCallback onOpen;
  final VoidCallback onAttendance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TeacherSection(
      title: live ? l10n.teacherHomeTeachingNow : l10n.teacherHomeNextSession,
      children: [
        AppListRow(
          key: const Key('teacher_home_next'),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          leading: _TimeBlock(start: session.start, end: session.end),
          title: session.classData.name,
          subtitle: session.topic.isEmpty ? null : session.topic,
          showChevron: true,
          onTap: onOpen,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 2),
          child: OutlinedButton.icon(
            key: const Key('teacher_home_next_attendance'),
            onPressed: onAttendance,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
            ),
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.teacherHomeTakeAttendance),
          ),
        ),
      ],
    );
  }
}
