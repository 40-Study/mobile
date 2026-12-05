import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_attendance_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_gradebook_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_members.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_sessions_panel.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_absence_requests_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_room_picker.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class _Overview {
  List<Map<String, dynamic>>? sessions;
  List<Map<String, dynamic>>? teachers;
  int? assignments;
  int? columns;
  int pending = 0;
}

/// Tab Tổng quan: số liệu chữ, Cần làm, Buổi tới, Theo dõi, Giáo viên.
class TeacherClassOverview extends StatefulWidget {
  const TeacherClassOverview({
    super.key,
    required this.api,
    required this.detail,
    required this.workplaceLabel,
  });
  final TeacherApi api;
  final TeacherClassData detail;
  final String workplaceLabel;
  @override
  State<TeacherClassOverview> createState() => _TeacherClassOverviewState();
}

class _TeacherClassOverviewState extends State<TeacherClassOverview>
    with AutomaticKeepAliveClientMixin {
  int _revision = 0;

  // Lỗi đổi giáo viên chính (không có quyền) hiện ngay dưới danh sách GV
  String? _roleError;
  @override
  bool get wantKeepAlive => true;
  String get _id => widget.detail.id;

  // Mỗi nguồn lỗi riêng thì hiện "–", không chặn cả tab
  Future<T?> _safe<T>(Future<T> Function() load) async {
    try {
      return await load();
    } catch (_) {
      return null;
    }
  }

  Future<_Overview> _load() async {
    final api = widget.api;
    final o = _Overview();
    final (sessions, teachers, assignments, columns, pending) = await (
      _safe(() => teacherAllPages(api, '/classes/$_id/sessions', 'data')),
      _safe(() => teacherAllPages(api, '/classes/$_id/teachers', 'teachers')),
      _safe(() => toolPages(api, '/classes/$_id/assignments')),
      // Đếm cả cột ảo (điểm chưa gắn cột) cho khớp màn Sổ điểm
      _safe(() async => (await teacherLoadGradebook(api, _id)).columns),
      _safe(() => teacherAbsenceRequests(api, status: 'pending', classId: _id)),
    ).wait;
    o.sessions = sessions;
    o.teachers = teachers;
    o.assignments = assignments?.length;
    o.columns = columns?.length;
    o.pending = pending?.length ?? 0;
    return o;
  }

  Future<void> _push(Widget screen) async {
    await teacherPush<Object?>(context, screen);
    if (mounted) setState(() => _revision++);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final detail = widget.detail;
    return TeacherAsyncView<_Overview>(
      refreshToken: _revision,
      load: _load,
      builder: (context, o) {
        final sessions = o.sessions ?? const [];
        final live = sessions.where((s) => s['status'] != 'cancelled');
        final taught = live.where((s) => s['status'] == 'completed').length;
        final next = teacherUpcomingSessions(sessions).firstOrNull;
        return RefreshIndicator(
          onRefresh: () async => setState(() => _revision++),
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: [
              if (detail.organizationId != null &&
                  detail.json['room_id'] != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: TeacherRoomLabel(
                    api: widget.api,
                    organizationId: detail.organizationId!,
                    roomId: '${detail.json['room_id']}',
                  ),
                ),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  0,
                ),
                child: TeacherInlineStats(
                  items: [
                    (
                      '${detail.json['student_count'] ?? '–'}',
                      l10n.teacherClassStatStudents,
                    ),
                    (
                      o.sessions == null ? '–' : '$taught/${live.length}',
                      l10n.teacherClassStatTaught,
                    ),
                    (
                      '${o.assignments ?? '–'}',
                      l10n.teacherClassStatAssignments,
                    ),
                  ],
                ),
              ),
              if (o.pending > 0)
                TeacherSection(
                  title: l10n.teacherClassTodo,
                  children: [
                    AppListRow(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      title: l10n.teacherAbsenceTitle,
                      subtitle: l10n.teacherClassAbsencePending(o.pending),
                      trailing: TeacherStatus(
                        l10n.teacherClassNew,
                        tone: TeacherTone.warning,
                      ),
                      showChevron: true,
                      onTap: () => _push(
                        TeacherAbsenceRequestsScreen(
                          api: widget.api,
                          classId: _id,
                        ),
                      ),
                    ),
                  ],
                ),
              if (next != null)
                TeacherSection(
                  title: l10n.teacherClassNextSession,
                  actionLabel: l10n.all,
                  onAction: () => DefaultTabController.of(context).animateTo(1),
                  children: [
                    TeacherClassSessionRow(
                      session: next,
                      onTap: () => _push(
                        TeacherSessionScreen(
                          api: widget.api,
                          classId: _id,
                          sessionId: '${next['id']}',
                          workplaceLabel: widget.workplaceLabel,
                        ),
                      ),
                    ),
                  ],
                ),
              TeacherSection(
                title: l10n.teacherClassTrack,
                children: [
                  AppListRow(
                    key: const Key('teacher_class_gradebook'),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    title: l10n.teacherClassGradebookRow,
                    subtitle: o.columns == null
                        ? null
                        : l10n.teacherClassGradebookSub(o.columns!),
                    showChevron: true,
                    onTap: () => _push(
                      TeacherGradebookScreen(
                        api: widget.api,
                        classId: _id,
                        canWrite: detail.canManage,
                        className: detail.name,
                      ),
                    ),
                  ),
                  AppListRow(
                    key: const Key('teacher_class_attendance'),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    title: l10n.teacherClassAttendanceRow,
                    showChevron: true,
                    onTap: () => _push(
                      TeacherClassAttendanceScreen(
                        api: widget.api,
                        classId: _id,
                        className: detail.name,
                      ),
                    ),
                  ),
                ],
              ),
              TeacherSection(
                title: l10n.teacherClassSummaryTeachers,
                children: [
                  if (o.teachers == null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      child: Text(l10n.teacherErrorGeneric),
                    )
                  else if (o.teachers!.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      child: Text(l10n.teacherClassNoTeachers),
                    ),
                  for (final row
                      in o.teachers ?? const <Map<String, dynamic>>[])
                    _teacherRow(context, row, o.teachers!),
                  if (_roleError != null)
                    TeacherNote(
                      key: const Key('teacher_role_error'),
                      text: _roleError!,
                      tone: TeacherTone.danger,
                      icon: Icons.lock_outline_rounded,
                    ),
                  if (detail.canAssignTeachers)
                    TeacherAddRow(
                      label: l10n.teacherClassAddTeacher,
                      onTap: () async {
                        if (await teacherAddMemberSheet(
                              context,
                              api: widget.api,
                              classId: _id,
                              teachers: true,
                            ) &&
                            mounted) {
                          setState(() => _revision++);
                        }
                      },
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  String _teacherName(Map<String, dynamic> row, AppLocalizations l10n) {
    final teacher = teacherMap(row['teacher']);
    return '${teacher['full_name'] ?? teacher['user_name'] ?? teacher['username'] ?? l10n.teacherTeacherFallbackName}';
  }

  Future<void> _remove(String memberId, String name) async {
    if (await teacherRemoveMember(
          context,
          api: widget.api,
          classId: _id,
          teachers: true,
          memberId: memberId,
          name: name,
        ) &&
        mounted) {
      setState(() => _revision++);
    }
  }

  /// Lớp tổ chức: menu đặt GV chính + gỡ; lớp cá nhân chỉ gỡ được (BE 409).
  Future<void> _more(
    String memberId,
    String name,
    List<Map<String, dynamic>> all,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    if (widget.detail.organizationId == null) {
      await _remove(memberId, name);
      return;
    }
    final current = all.where((r) => r['role'] == 'primary').firstOrNull;
    final primaryName = current == null ? null : _teacherName(current, l10n);
    final action = await teacherMemberMenu(
      context,
      name: name,
      primaryName: primaryName,
    );
    if (!mounted || action == null) return;
    if (action == TeacherMemberAction.remove) {
      await _remove(memberId, name);
      return;
    }
    final done = await teacherMakePrimary(
      context,
      api: widget.api,
      classId: _id,
      className: widget.detail.name,
      memberId: memberId,
      name: name,
      primaryName: primaryName,
      onDenied: (message) {
        if (mounted) setState(() => _roleError = message);
      },
    );
    if (done && mounted) {
      setState(() {
        _roleError = null;
        _revision++;
      });
    }
  }

  Widget _teacherRow(
    BuildContext context,
    Map<String, dynamic> row,
    List<Map<String, dynamic>> all,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final teacher = teacherMap(row['teacher']);
    final name = _teacherName(row, l10n);
    final primary = row['role'] == 'primary';
    // Chỉ chủ lớp (can_assign_teachers) mới xoá được trợ giảng
    final removable = widget.detail.canAssignTeachers && !primary;
    return AppListRow(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      leading: TeacherClassAvatar(name),
      title: name,
      subtitle: primary ? l10n.teacherRolePrimary : l10n.teacherRoleAssistant,
      trailing: removable
          ? TeacherRowMore(
              tooltip: l10n.teacherClassMoreActions,
              onPressed: () =>
                  _more('${row['teacher_id'] ?? teacher['id']}', name, all),
            )
          : null,
    );
  }
}
