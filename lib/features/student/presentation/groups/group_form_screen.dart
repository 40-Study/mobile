import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/groups/group_form_cubit.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';
import 'package:study/features/student/presentation/groups/group_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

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
          body: ListView(
            padding: const EdgeInsets.all(16),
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
              const SizedBox(height: 8),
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
              const SizedBox(height: 16),
              DropdownButtonFormField<GroupPrivacy>(
                key: const ValueKey('group-form-privacy'),
                initialValue: _privacy,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.studentGroupFieldPrivacy,
                  helperText: groupPrivacyHint(l10n, _privacy),
                  helperMaxLines: 3,
                ),
                items: [
                  for (final p in GroupPrivacy.values)
                    DropdownMenuItem(
                      value: p,
                      child: Text(
                        groupPrivacyLabel(l10n, p),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: busy
                    ? null
                    : (p) => setState(() => _privacy = p ?? _privacy),
              ),
              // Backend không cho đổi loại khi sửa
              if (editing == null) ...[
                const SizedBox(height: 16),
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
              const SizedBox(height: 16),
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
              const SizedBox(height: 24),
              FilledButton(
                key: const ValueKey('group-form-submit'),
                onPressed: busy ? null : _submit,
                child: busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        editing == null
                            ? l10n.studentGroupCreate
                            : l10n.studentGroupSave,
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
