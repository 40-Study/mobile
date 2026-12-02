import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_gradebook_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_members.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Legacy: màn Công cụ lớp cũ, đã gộp vào TeacherClassScreen; giữ cho test quyền.
class TeacherClassToolsScreen extends StatelessWidget {
  const TeacherClassToolsScreen({
    super.key,
    required this.classId,
    required this.canManage,
    this.archived = false,
    this.api,
  });
  final String classId;
  final bool canManage, archived;
  final TeacherApi? api;
  @override
  Widget build(BuildContext context) {
    final service = api ?? TeacherApi();
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherClassToolsTitle)),
      body: TeacherAsyncView<Map<String, dynamic>>(
        load: () async {
          final detail = toolPayload(await service.get('/classes/$classId'));
          detail['_assignment_write'] = false;
          if (!archived &&
              detail['status'] != 'archived' &&
              canManage &&
              detail['can_manage'] == true) {
            detail['_assignment_write'] = await teacherAssignmentWriteAccess(
              service,
              detail,
            );
          }
          return detail;
        },
        builder: (context, detail) {
          final writable = !archived && detail['status'] != 'archived';
          final manage = writable && canManage && detail['can_manage'] == true;
          return ListView(
            children: [
              if (!writable)
                ListTile(title: Text(l10n.teacherClassToolsArchived)),
              ListTile(
                title: Text(
                  '${detail['name'] ?? l10n.teacherClassFallbackName}',
                ),
                subtitle: Text(l10n.teacherClassToolsPermissionNote),
              ),
              for (final teachers in [false, true])
                ListTile(
                  title: Text(
                    teachers ? l10n.teacherClassSummaryTeachers : l10n.students,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherClassPeopleScreen(
                      api: service,
                      classId: classId,
                      teachers: teachers,
                      canWrite: teachers
                          ? writable && detail['can_assign_teachers'] == true
                          : manage,
                    ),
                  ),
                ),
              ListTile(
                title: Text(l10n.teacherAssignmentListTitle),
                subtitle: Text(l10n.teacherClassToolsAssignmentsSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => teacherPush<void>(
                  context,
                  TeacherAssignmentScreen(
                    api: service,
                    classId: classId,
                    canWrite: manage && detail['_assignment_write'] == true,
                  ),
                ),
              ),
              ListTile(
                title: Text(l10n.teacherClassToolsGradebook),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => teacherPush<void>(
                  context,
                  TeacherGradebookScreen(
                    api: service,
                    classId: classId,
                    canWrite: manage,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Danh sách thành viên lớp (học sinh / giáo viên), thêm qua sheet, xoá qua sheet xác nhận.
class TeacherClassPeopleScreen extends StatefulWidget {
  const TeacherClassPeopleScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.teachers,
    required this.canWrite,
  });
  final TeacherApi api;
  final String classId;
  final bool teachers, canWrite;
  @override
  State<TeacherClassPeopleScreen> createState() =>
      _TeacherClassPeopleScreenState();
}

class _TeacherClassPeopleScreenState extends State<TeacherClassPeopleScreen> {
  int revision = 0;
  String get kind => widget.teachers ? 'teachers' : 'students';

  Future<void> add() async {
    if (await teacherAddMemberSheet(
          context,
          api: widget.api,
          classId: widget.classId,
          teachers: widget.teachers,
        ) &&
        mounted) {
      setState(() => revision++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.teachers
              ? l10n.teacherClassTeachersInClass
              : l10n.teacherClassStudentsInClass,
        ),
        actions: [
          if (widget.canWrite)
            IconButton(
              onPressed: add,
              tooltip: l10n.teacherPeopleAddMember,
              icon: const Icon(Icons.person_add_alt_outlined),
            ),
        ],
      ),
      body: TeacherAsyncView<List<Map<String, dynamic>>>(
        refreshToken: revision,
        load: () => toolPages(
          widget.api,
          '/classes/${widget.classId}/$kind',
          keys: [kind],
        ),
        builder: (context, rows) => rows.isEmpty
            ? AppStateView(
                icon: Icons.people_outline,
                title: l10n.teacherPeopleEmpty,
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                children: [
                  TeacherSection(
                    children: [
                      for (final r in rows)
                        Builder(
                          builder: (context) {
                            final person = widget.teachers
                                ? teacherMap(r['teacher'])
                                : r;
                            final name =
                                '${person['full_name'] ?? person['user_name'] ?? l10n.teacherPeopleMemberFallback}';
                            return AppListRow(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.sm,
                              ),
                              leading: TeacherClassAvatar(name),
                              title: name,
                              subtitle: widget.teachers
                                  ? (r['role'] == 'primary'
                                        ? l10n.teacherRolePrimary
                                        : l10n.teacherRoleAssistant)
                                  : '${r['user_name'] ?? ''}',
                              trailing: widget.canWrite
                                  ? TeacherRowMore(
                                      tooltip: l10n.teacherPeopleRemove,
                                      onPressed: () async {
                                        if (await teacherRemoveMember(
                                              context,
                                              api: widget.api,
                                              classId: widget.classId,
                                              teachers: widget.teachers,
                                              memberId:
                                                  '${r[widget.teachers ? 'teacher_id' : 'student_id']}',
                                              name: name,
                                            ) &&
                                            mounted) {
                                          setState(() => revision++);
                                        }
                                      },
                                    )
                                  : null,
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

Future<bool> teacherAssignmentWriteAccess(
  TeacherApi api,
  Map<String, dynamic> detail,
) async {
  if (detail['status'] == 'archived' || detail['can_manage'] != true)
    return false;
  final assigned = teacherList(
    await api.get('/classes/me'),
    keys: const ['classes'],
  );
  if (assigned.any((row) => row['id'] == detail['id'])) return true;
  if (detail['course_id'] == null) return false;
  final user = teacherMap(await api.get('/auth/me'));
  final course = teacherMap(await api.get('/courses/${detail['course_id']}'));
  return user['id'] != null && course['instructor_id'] == user['id'];
}
