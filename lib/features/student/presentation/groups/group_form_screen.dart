import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/groups/group_form_cubit.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/features/student/presentation/groups/group_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// G4: form tạo nhóm ([editing] == null) / sửa nhóm. Pop trả [StudyGroup].
class GroupFormScreen extends StatelessWidget {
  const GroupFormScreen({super.key, required this.repository, this.editing});

  final GroupsRepository repository;
  final StudyGroup? editing;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GroupFormCubit(repository, editing: editing),
      child: _GroupForm(editing: editing),
    );
  }
}

class _GroupForm extends StatefulWidget {
  const _GroupForm({this.editing});

  final StudyGroup? editing;

  @override
  State<_GroupForm> createState() => _GroupFormState();
}

class _GroupFormState extends State<_GroupForm> {
  late final _name = TextEditingController(text: widget.editing?.name ?? '');
  late final _description = TextEditingController(
    text: widget.editing?.description ?? '',
  );
  late final _maxMembers = TextEditingController(
    text: '${widget.editing?.maxMembers ?? groupMaxMembersDefault}',
  );
  late var _privacy = widget.editing?.privacy ?? GroupPrivacy.public;
  late var _type = widget.editing?.type ?? GroupType.study;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _maxMembers.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<GroupFormCubit>().submit(
      GroupDraft(
        name: _name.text,
        description: _description.text,
        privacy: _privacy,
        type: _type,
        // Số không hợp lệ → -1 để validate báo lỗi
        maxMembers: int.tryParse(_maxMembers.text.trim()) ?? -1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final editing = widget.editing;
    return BlocConsumer<GroupFormCubit, GroupFormState>(
      listenWhen: (a, b) =>
          a.failureSeq != b.failureSeq ||
          (a.status != b.status && b.status == GroupFormStatus.success),
      listener: (context, state) {
        if (state.status == GroupFormStatus.success) {
          showGroupSnack(
            context,
            editing == null
                ? l10n.studentGroupCreatedToast
                : l10n.studentGroupUpdatedToast,
          );
          Navigator.of(context).pop(state.result);
        } else if (state.failure != null) {
          showGroupFailure(context, state.failure!);
        }
      },
      builder: (context, state) {
        final errors = state.errors;
        final busy = state.isSubmitting;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              editing == null
                  ? l10n.studentGroupCreateTitle
                  : l10n.studentGroupEditTitle,
            ),
          ),
          // Form ngắn: build hết field (không lazy) để focus/cuộn ổn định
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const ValueKey('group-form-name'),
                  controller: _name,
                  enabled: !busy,
                  maxLength: groupNameMax,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: '${l10n.studentGroupFieldName} *',
                    errorText: errors.contains(GroupFormError.nameLength)
                        ? l10n.studentGroupNameError(groupNameMin, groupNameMax)
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  key: const ValueKey('group-form-description'),
                  controller: _description,
                  enabled: !busy,
                  minLines: 3,
                  maxLines: 6,
                  decoration: InputDecoration(
                    labelText: l10n.studentGroupFieldDescription,
                  ),
                ),
                // Quyền riêng tư: 3 dòng có gợi ý thay dropdown
                CommunitySectionTitle(l10n.studentGroupFieldPrivacy),
                Column(
                  key: const ValueKey('group-form-privacy'),
                  children: [
                    for (final (i, p) in GroupPrivacy.values.indexed) ...[
                      if (i > 0) const CommunityRowDivider(indent: 68),
                      Semantics(
                        selected: p == _privacy,
                        inMutuallyExclusiveGroup: true,
                        child: AppListRow(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          leading: AppIconBadge(
                            groupPrivacyIcon(p),
                            color: p == _privacy ? null : cs.onSurfaceVariant,
                            background: p == _privacy
                                ? null
                                : cs.surfaceContainerHigh,
                          ),
                          title: groupPrivacyLabel(l10n, p),
                          subtitle: groupPrivacyHint(l10n, p),
                          trailing: p == _privacy
                              ? Icon(Icons.check_rounded, color: cs.primary)
                              : const SizedBox(width: 24),
                          onTap: busy
                              ? null
                              : () => setState(() => _privacy = p),
                        ),
                      ),
                    ],
                  ],
                ),
                // Backend không cho đổi loại khi sửa
                if (editing == null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  DropdownButtonFormField<GroupType>(
                    key: const ValueKey('group-form-type'),
                    initialValue: _type,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.studentGroupFieldType,
                    ),
                    items: [
                      for (final t in GroupType.values)
                        DropdownMenuItem(
                          value: t,
                          child: Text(
                            groupTypeLabel(l10n, t),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: busy
                        ? null
                        : (t) => setState(() => _type = t ?? _type),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  key: const ValueKey('group-form-max'),
                  controller: _maxMembers,
                  enabled: !busy,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.studentGroupFieldMaxMembers,
                    errorMaxLines: 3,
                    errorText: errors.contains(GroupFormError.maxMembersRange)
                        ? l10n.studentGroupMaxMembersError(
                            groupMaxMembersMin,
                            groupMaxMembersMax,
                          )
                        : errors.contains(GroupFormError.maxMembersBelowCount)
                        ? l10n.studentGroupMaxMembersBelowCount(
                            editing?.memberCount ?? 0,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: CommunityFootBar(
            children: [
              AppButton(
                key: const ValueKey('group-form-submit'),
                label: editing == null
                    ? l10n.studentGroupCreate
                    : l10n.studentGroupSave,
                loading: busy,
                onPressed: busy ? null : _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
