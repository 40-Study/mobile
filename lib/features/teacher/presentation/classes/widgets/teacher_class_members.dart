import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/classes/teacher_class_members_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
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
    builder: (_) => BlocProvider(
      create: (_) => TeacherClassMembersCubit(
        classes: _classRepo(api),
        classId: classId,
        teachers: teachers,
      ),
      child: const _AddMemberSheet(),
    ),
  );
  return added ?? false;
}

TeacherClassRepository _classRepo(TeacherApi api) =>
    teacherRepo<TeacherClassRepository>(api, TeacherClassRepositoryImpl.new);

class _AddMemberSheet extends StatefulWidget {
  const _AddMemberSheet();
  @override
  State<_AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<_AddMemberSheet> {
  final _keyword = TextEditingController();
  String _role = 'assistant';
  TeacherClassMembersCubit get _cubit =>
      context.read<TeacherClassMembersCubit>();

  @override
  void dispose() {
    _keyword.dispose();
    super.dispose();
  }

  void _search() => _cubit.search(_keyword.text);

  void _add(Map<String, dynamic> person) =>
      _cubit.add(person, role: _cubit.teachers ? _role : null);

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<TeacherClassMembersCubit, TeacherClassMembersState>(
        listenWhen: (a, b) => !a.added && b.added,
        listener: (context, _) => Navigator.pop(context, true),
        builder: _content,
      );

  Widget _content(BuildContext context, TeacherClassMembersState state) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final rows = state.rows;
    final busy = state.busy;
    final failure = state.failure;
    final teachers = _cubit.teachers;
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
                teachers
                    ? l10n.teacherClassAddTeacher
                    : l10n.teacherClassAddStudent,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _keyword,
                autofocus: true,
                enabled: !busy,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                decoration: InputDecoration(
                  hintText: l10n.teacherClassSearchPeople,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    tooltip: l10n.teacherClassSearchPeople,
                    onPressed: busy ? null : _search,
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ),
              ),
              if (teachers) ...[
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
                        onSelected: busy
                            ? null
                            : (_) => setState(() => _role = role),
                      ),
                  ],
                ),
              ],
              if (busy) const LinearProgressIndicator(),
              if (failure != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    teacherFailureMessage(failure, l10n: l10n),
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
                                  onPressed: busy ? null : () => _add(r),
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
  final failure = (await _classRepo(
    api,
  ).removeMember(classId, teachers: teachers, memberId: memberId)).errorOrNull;
  if (!context.mounted) return failure == null;
  teacherClassSnack(
    context,
    failure == null
        ? l10n.teacherClassRemoved
        : teacherFailureMessage(failure, l10n: l10n),
  );
  return failure == null;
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
  final failure = (await _classRepo(
    api,
  ).makePrimary(classId, memberId)).errorOrNull;
  if (failure == null) {
    if (context.mounted) teacherClassSnack(context, l10n.teacherRolePromoted);
    return true;
  }
  if (!context.mounted) return false;
  switch (failure.code) {
    case 'PRIMARY_TEACHER_FORBIDDEN':
      onDenied(l10n.teacherRoleForbidden);
    case 'PERSONAL_CLASS_ASSISTANT_ONLY':
      onDenied(l10n.teacherRolePersonalOnly);
    default:
      teacherClassSnack(context, teacherFailureMessage(failure, l10n: l10n));
  }
  return false;
}
