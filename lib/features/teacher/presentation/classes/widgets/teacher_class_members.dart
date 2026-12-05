import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Sheet tìm + thêm học sinh/giáo viên vào lớp; true khi đã thêm.
Future<bool> teacherAddMemberSheet(
  BuildContext context, {
  required TeacherApi api,
  required String classId,
  required bool teachers,
}) async {
  final added = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) =>
        _AddMemberSheet(api: api, classId: classId, teachers: teachers),
  );
  return added ?? false;
}

class _AddMemberSheet extends StatefulWidget {
  const _AddMemberSheet({
    required this.api,
    required this.classId,
    required this.teachers,
  });
  final TeacherApi api;
  final String classId;
  final bool teachers;
  @override
  State<_AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<_AddMemberSheet> {
  final _keyword = TextEditingController();
  String _role = 'assistant';
  List<Map<String, dynamic>>? _rows;
  bool _busy = false;
  String? _error;
  String get _kind => widget.teachers ? 'teachers' : 'students';

  @override
  void dispose() {
    _keyword.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final keyword = _keyword.text.trim();
    if (keyword.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final rows = await toolPages(
        widget.api,
        '/classes/${widget.classId}/${widget.teachers ? 'assignable-teachers' : 'enrollable-students'}',
        keys: [_kind],
        query: {'keyword': keyword},
      );
      if (mounted) setState(() => _rows = rows);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = teacherErrorMessage(
            e,
            l10n: AppLocalizations.of(context),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // Chống bấm 2 lần khi đang ghi
  Future<void> _add(Map<String, dynamic> person) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.post(
        '/classes/${widget.classId}/$_kind',
        data: {
          widget.teachers ? 'teacher_id' : 'student_id': person['id'],
          if (widget.teachers) 'role': _role,
        },
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = teacherErrorMessage(e, l10n: AppLocalizations.of(context));
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final rows = _rows;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .75,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.teachers
                    ? l10n.teacherClassAddTeacher
                    : l10n.teacherClassAddStudent,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _keyword,
                autofocus: true,
                enabled: !_busy,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                decoration: InputDecoration(
                  hintText: l10n.teacherClassSearchPeople,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    tooltip: l10n.teacherClassSearchPeople,
                    onPressed: _busy ? null : _search,
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ),
              ),
              if (widget.teachers) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final role in ['assistant', 'primary'])
                      ChoiceChip(
                        label: Text(
                          role == 'primary'
                              ? l10n.teacherRolePrimary
                              : l10n.teacherRoleAssistant,
                        ),
                        selected: _role == role,
                        onSelected: _busy
                            ? null
                            : (_) => setState(() => _role = role),
                      ),
                  ],
                ),
              ],
              if (_busy) const LinearProgressIndicator(),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    _error!,
                    style: tt.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (rows != null)
                Flexible(
                  child: rows.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Text(
                            l10n.teacherPeopleNoMatch,
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView(
                          shrinkWrap: true,
                          children: teacherDivided(context, [
                            for (final r in rows)
                              AppListRow(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.sm,
                                ),
                                leading: TeacherClassAvatar(_name(r, l10n)),
                                title: _name(r, l10n),
                                subtitle: '${r['user_name'] ?? ''}',
                                trailing: TextButton(
                                  onPressed: _busy ? null : () => _add(r),
                                  child: Text(l10n.teacherClassAdd),
                                ),
                              ),
                          ]),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _name(Map<String, dynamic> r, AppLocalizations l10n) =>
      '${r['full_name'] ?? r['user_name'] ?? l10n.teacherPeopleMemberFallback}';
}

/// Xác nhận rồi xoá thành viên khỏi lớp; true khi đã xoá.
Future<bool> teacherRemoveMember(
  BuildContext context, {
  required TeacherApi api,
  required String classId,
  required bool teachers,
  required String memberId,
  required String name,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await teacherConfirmSheet(
    context,
    title: l10n.teacherClassRemoveTitle(name),
    message: l10n.teacherClassRemoveMessage,
    confirmLabel: l10n.teacherPeopleRemove,
    cancelLabel: l10n.cancel,
    danger: true,
  );
  if (!ok || !context.mounted) return false;
  try {
    await api.delete(
      '/classes/$classId/${teachers ? 'teachers' : 'students'}/$memberId',
    );
    if (context.mounted) teacherClassSnack(context, l10n.teacherClassRemoved);
    return true;
  } catch (e) {
    if (context.mounted) {
      teacherClassSnack(context, teacherErrorMessage(e, l10n: l10n));
    }
    return false;
  }
}

/// Thao tác trong menu ⋮ của một giáo viên trong lớp.
enum TeacherMemberAction { makePrimary, remove }

/// Menu ⋮ của trợ giảng: đặt làm GV chính (chỉ lớp tổ chức) + gỡ khỏi lớp.
Future<TeacherMemberAction?> teacherMemberMenu(
  BuildContext context, {
  required String name,
  String? primaryName,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showModalBottomSheet<TeacherMemberAction>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final cs = Theme.of(context).colorScheme;
      final tt = Theme.of(context).textTheme;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                name,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            ListTile(
              key: const Key('teacher_member_make_primary'),
              leading: const Icon(Icons.star_outline_rounded),
              title: Text(l10n.teacherRoleMakePrimary),
              subtitle: (primaryName ?? '').isEmpty
                  ? null
                  : Text(l10n.teacherRoleMakePrimaryHint(primaryName!)),
              onTap: () =>
                  Navigator.pop(context, TeacherMemberAction.makePrimary),
            ),
            const Divider(height: 1),
            ListTile(
              key: const Key('teacher_member_remove'),
              leading: Icon(Icons.logout_rounded, color: cs.error),
              title: Text(
                l10n.teacherRoleRemove,
                style: TextStyle(color: cs.error),
              ),
              onTap: () => Navigator.pop(context, TeacherMemberAction.remove),
            ),
          ],
        ),
      );
    },
  );
}

/// Hỏi lại rồi đặt GV làm giáo viên chính — PUT /classes/:id/teachers/:tid
/// {role: primary}; BE đổi GV chính cũ thành trợ giảng. true khi đã đổi.
/// Lỗi quyền/lớp cá nhân trả qua [onDenied] để màn hiện ghi chú tại chỗ.
Future<bool> teacherMakePrimary(
  BuildContext context, {
  required TeacherApi api,
  required String classId,
  required String className,
  required String memberId,
  required String name,
  String? primaryName,
  required ValueChanged<String> onDenied,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await teacherConfirmSheet(
    context,
    title: l10n.teacherRoleConfirmTitle(name),
    message: (primaryName ?? '').isEmpty
        ? l10n.teacherRoleConfirmNoPrimary(className)
        : l10n.teacherRoleConfirmMessage(primaryName!, className),
    confirmLabel: l10n.teacherRoleConfirm,
    cancelLabel: l10n.cancel,
  );
  if (!ok || !context.mounted) return false;
  try {
    await api.put(
      '/classes/$classId/teachers/$memberId',
      data: {'role': 'primary'},
    );
    if (context.mounted) teacherClassSnack(context, l10n.teacherRolePromoted);
    return true;
  } catch (e) {
    if (!context.mounted) return false;
    switch (teacherErrorCode(e)) {
      case 'PRIMARY_TEACHER_FORBIDDEN':
        onDenied(l10n.teacherRoleForbidden);
      case 'PERSONAL_CLASS_ASSISTANT_ONLY':
        onDenied(l10n.teacherRolePersonalOnly);
      default:
        teacherClassSnack(context, teacherErrorMessage(e, l10n: l10n));
    }
    return false;
  }
}
