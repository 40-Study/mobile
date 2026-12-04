import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_cubit.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_state.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/children/parent_link_messages.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/parent/repository/parent_link_repository_impl.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/presentation/family/family_link_failure_message.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Form liên kết con bằng email học sinh; gửi xong → pop(true).
class AddChildScreen extends StatelessWidget {
  const AddChildScreen({super.key, this.repository});

  /// Inject cho test; mặc định build từ [ParentHomeApiClient] trong DI.
  final ParentLinkRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ParentLinkCubit(
        repository ??
            ParentLinkRepositoryImpl(
              apiClient: diContainer.isRegistered<ParentHomeApiClient>()
                  ? diContainer<ParentHomeApiClient>()
                  : null,
            ),
      ),
      child: const _LinkChildForm(),
    );
  }
}

class _LinkChildForm extends StatefulWidget {
  const _LinkChildForm();

  @override
  State<_LinkChildForm> createState() => _LinkChildFormState();
}

class _LinkChildFormState extends State<_LinkChildForm> {
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  final _dobController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _relationship = kFamilyLinkRelationships.first;
  DateTime? _dob;

  @override
  void dispose() {
    _emailController.dispose();
    _messageController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 12, now.month, now.day),
      firstDate: DateTime(now.year - 30),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dob = picked;
      _dobController.text = _formatDisplay(picked);
    });
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
  static String _formatDisplay(DateTime d) =>
      '${_two(d.day)}/${_two(d.month)}/${d.year}';
  static String _formatApi(DateTime d) =>
      '${d.year}-${_two(d.month)}-${_two(d.day)}';

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final dob = _dob;
    context.read<ParentLinkCubit>().submit(
      studentEmail: _emailController.text,
      relationship: _relationship,
      studentDateOfBirth: dob == null ? null : _formatApi(dob),
      message: _messageController.text,
      // Màn trước tự reload list khi quay lại
      reloadSentRequests: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<ParentLinkCubit, ParentLinkState>(
      // Server nhận yêu cầu → báo + về màn trước
      listenWhen: (prev, curr) =>
          prev.submitStatus != curr.submitStatus &&
          curr.submitStatus == ParentLinkSubmitStatus.success,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.parentLinkRequestSent)));
        Navigator.of(context).pop(true);
      },
      buildWhen: (prev, curr) =>
          prev.submitStatus != curr.submitStatus ||
          prev.submitValidationError != curr.submitValidationError ||
          prev.submitFailure != curr.submitFailure ||
          prev.isBusy != curr.isBusy,
      builder: (context, state) {
        final submitError = l10n.parentLinkSubmitErrorMessage(state);
        final locked = state.isSubmitting;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.parentLinkChild)),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                if (submitError != null) ...[
                  Row(
                    key: const Key('link_child_error'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: cs.error,
                        size: AppIconSize.md,
                      ),
                      AppSpacing.hGap8,
                      Expanded(
                        child: Text(
                          submitError,
                          style: tt.bodyMedium?.copyWith(color: cs.error),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vGap16,
                ],
                TextFormField(
                  key: const Key('link_child_email'),
                  controller: _emailController,
                  enabled: !locked,
                  decoration: InputDecoration(
                    labelText: l10n.parentLinkEmailLabel,
                    hintText: l10n.parentLinkEmailHint,
                    helperText: l10n.parentLinkEmailHelper,
                  ),
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.parentLinkEmailRequired;
                    }
                    if (!isValidFamilyLinkEmail(value)) {
                      return l10n.parentLinkEmailInvalid;
                    }
                    return null;
                  },
                ),
                AppSpacing.vGap24,
                Text(
                  l10n.parentLinkRelationshipLabel,
                  style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
                ),
                AppSpacing.vGap8,
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final r in kFamilyLinkRelationships)
                      ChoiceChip(
                        key: Key('link_child_relationship_$r'),
                        label: Text(familyLinkRelationshipText(l10n, r)),
                        selected: _relationship == r,
                        onSelected: locked
                            ? null
                            : (_) => setState(() => _relationship = r),
                      ),
                  ],
                ),
                AppSpacing.vGap24,
                TextFormField(
                  key: const Key('link_child_dob'),
                  controller: _dobController,
                  enabled: !locked,
                  readOnly: true,
                  onTap: _pickDob,
                  decoration: InputDecoration(
                    labelText: l10n.parentLinkDobLabel,
                    hintText: l10n.parentLinkDobHint,
                    helperText: l10n.parentLinkDobHelper,
                    helperMaxLines: 3,
                    suffixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  validator: (_) =>
                      _dob == null ? l10n.parentLinkDobRequired : null,
                ),
                AppSpacing.vGap24,
                TextFormField(
                  key: const Key('link_child_message'),
                  controller: _messageController,
                  enabled: !locked,
                  decoration: InputDecoration(
                    labelText: l10n.parentLinkMessageLabel,
                  ),
                  maxLines: 3,
                  maxLength: kFamilyLinkMessageMaxLength,
                  validator: (value) =>
                      (value?.trim().length ?? 0) > kFamilyLinkMessageMaxLength
                      ? l10n.parentLinkMessageTooLong(
                          kFamilyLinkMessageMaxLength,
                        )
                      : null,
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: AppButton(
                key: const Key('link_child_submit'),
                label: l10n.parentLinkSendTitle,
                loading: locked,
                // Khóa nút khi đang gửi để chống bấm lặp
                onPressed: state.isBusy ? null : _submit,
              ),
            ),
          ),
        );
      },
    );
  }
}
