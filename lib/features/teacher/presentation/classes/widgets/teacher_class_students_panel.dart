import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_members.dart';
import 'package:study/features/teacher/presentation/students/teacher_students_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tab Học sinh: chạm mở Chi tiết học sinh, ⋯ xoá khỏi lớp (chỉ khi được quản lý).
class TeacherClassStudentsPanel extends StatefulWidget {
  const TeacherClassStudentsPanel({
    super.key,
    required this.api,
    required this.detail,
    required this.onChanged,
  });
  final TeacherApi api;
  final TeacherClassData detail;

  /// Sĩ số đổi → màn lớp tải lại đầu màn.
  final VoidCallback onChanged;
  @override
  State<TeacherClassStudentsPanel> createState() =>
      _TeacherClassStudentsPanelState();
}

class _TeacherClassStudentsPanelState extends State<TeacherClassStudentsPanel>
    with AutomaticKeepAliveClientMixin {
  int _revision = 0;
  @override
  bool get wantKeepAlive => true;

  void _changed() {
    setState(() => _revision++);
    widget.onChanged();
  }

  String _name(Map<String, dynamic> s, AppLocalizations l10n) =>
      '${s['full_name'] ?? s['user_name'] ?? l10n.teacherStudentFallbackName}';

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final canManage = widget.detail.canManage;
    return TeacherAsyncView<List<Map<String, dynamic>>>(
      refreshToken: _revision,
      load: () => teacherAllPages(
        widget.api,
        '/classes/${widget.detail.id}/students',
        'students',
      ),
      builder: (context, students) => RefreshIndicator(
        onRefresh: () async => setState(() => _revision++),
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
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
                    child: TeacherInlineStats(
                      items: [
                        ('${students.length}', l10n.teacherClassStatStudents),
                      ],
                    ),
                  ),
                  if (canManage)
                    TextButton.icon(
                      onPressed: () async {
                        if (await teacherAddMemberSheet(
                              context,
                              api: widget.api,
                              classId: widget.detail.id,
                              teachers: false,
                            ) &&
                            mounted) {
                          _changed();
                        }
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l10n.teacherClassAdd),
                    ),
                ],
              ),
            ),
            if (students.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(l10n.teacherClassNoStudents),
              )
            else
              TeacherSection(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xs,
                  AppSpacing.lg,
                  0,
                ),
                children: [
                  for (final s in students)
                    AppListRow(
                      key: Key('teacher_class_student_${s['student_id']}'),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      leading: TeacherClassAvatar(_name(s, l10n)),
                      title: _name(s, l10n),
                      subtitle: [
                        if ('${s['user_name'] ?? ''}'.isNotEmpty)
                          '${s['user_name']}',
                        if (s['enrolled_at'] != null)
                          l10n.teacherClassJoinedOn(
                            teacherClassShortDate(s['enrolled_at']),
                          ),
                      ].join(' · '),
                      trailing: canManage
                          ? TeacherRowMore(
                              tooltip: l10n.teacherClassMoreActions,
                              onPressed: () async {
                                if (await teacherRemoveMember(
                                      context,
                                      api: widget.api,
                                      classId: widget.detail.id,
                                      teachers: false,
                                      memberId: '${s['student_id']}',
                                      name: _name(s, l10n),
                                    ) &&
                                    mounted) {
                                  _changed();
                                }
                              },
                            )
                          : null,
                      onTap: () => teacherPush<Object?>(
                        context,
                        TeacherStudentDetailScreen(
                          api: widget.api,
                          student: TeacherStudent([
                            {
                              'id': s['student_id'],
                              'name': _name(s, l10n),
                              'student_id': s['user_name'],
                              'avatar': s['avatar_url'],
                              'class_name': widget.detail.name,
                              'status': s['status'],
                              'enrolled_at': s['enrolled_at'],
                            },
                          ]),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
