import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/absence/child_absence_form_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/presentation/absence/child_absence_labels.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Form tạo đơn; pop về [AbsenceRequest] vừa tạo khi thành công.
class ChildAbsenceFormScreen extends StatelessWidget {
  const ChildAbsenceFormScreen({
    super.key,
    required this.childId,
    required this.repository,
    this.initialSessionId,
    this.clock,
  });

  final String childId;
  final ChildAbsenceRepository repository;

  /// Buổi chọn sẵn khi mở từ chi tiết buổi học.
  final String? initialSessionId;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChildAbsenceFormCubit(
        repository,
        childId: childId,
        initialSessionId: initialSessionId,
        clock: clock,
      )..loadSessions(),
      child: const _FormView(),
    );
  }
}

class _FormView extends StatefulWidget {
  const _FormView();

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();
  bool _showSessionError = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit(ChildAbsenceFormCubit cubit) {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState?.validate() ?? false;
    final hasSession = cubit.state.selectedSessionId != null;
    setState(() => _showSessionError = !hasSession);
    if (!formOk || !hasSession) return;
    cubit.submit(_reason.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ChildAbsenceFormCubit, ChildAbsenceFormState>(
      listenWhen: (prev, next) =>
          prev.submitStatus != next.submitStatus &&
          next.submitStatus == ChildAbsenceSubmitStatus.success,
      listener: (context, state) => Navigator.of(context).pop(state.created),
      builder: (context, state) {
        final cubit = context.read<ChildAbsenceFormCubit>();
        return PopScope(
          // Không cho thoát giữa lúc đang gửi để tránh mất kết quả
          canPop: !state.isSubmitting,
          child: Scaffold(
            appBar: AppBar(title: Text(l10n.parentP2FormTitle)),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    Text(
                      l10n.parentP2FormHelper,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.vGap16,
                    _SectionLabel(l10n.parentP2FormSessionLabel),
                    AppSpacing.vGap8,
                    ..._sessions(context, state, cubit, l10n),
                    if (_showSessionError && state.selectedSessionId == null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Text(
                          l10n.parentP2FormSessionRequired,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    AppSpacing.vGap24,
                    _SectionLabel(l10n.parentP2FormReasonLabel),
                    AppSpacing.vGap8,
                    TextFormField(
                      // Giữ FormFieldState khi children đổi index
                      key: const ValueKey('absence-reason'),
                      controller: _reason,
                      enabled: !state.isSubmitting,
                      minLines: 3,
                      maxLines: 6,
                      maxLength: kAbsenceReasonMaxLength,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: l10n.parentP2FormReasonHint,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) {
                          return l10n.parentP2FormReasonRequired;
                        }
                        if (text.length > kAbsenceReasonMaxLength) {
                          return l10n.parentP2FormReasonTooLong(
                            kAbsenceReasonMaxLength,
                          );
                        }
                        return null;
                      },
                    ),
                    if (state.submitFailure != null) ...[
                      AppSpacing.vGap8,
                      Text(
                        childRecordsFailureText(
                          l10n,
                          state.submitFailure!,
                          action: ChildRecordsAction.submit,
                        ),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    AppSpacing.vGap16,
                    FilledButton.icon(
                      key: const Key('absence_submit'),
                      onPressed:
                          state.isSubmitting ||
                              state.status != ChildAbsenceFormStatus.ready ||
                              state.sessions.isEmpty
                          ? null
                          : () => _submit(cubit),
                      icon: state.isSubmitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_outlined),
                      label: Text(l10n.parentP2FormSubmit),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _sessions(
    BuildContext context,
    ChildAbsenceFormState state,
    ChildAbsenceFormCubit cubit,
    AppLocalizations l10n,
  ) {
    switch (state.status) {
      case ChildAbsenceFormStatus.initial:
      case ChildAbsenceFormStatus.loading:
        return const [
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          ),
        ];
      case ChildAbsenceFormStatus.failure:
        return [
          ChildRecordsError(
            message: childRecordsFailureText(l10n, state.loadFailure!),
            onRetry: cubit.loadSessions,
          ),
        ];
      case ChildAbsenceFormStatus.ready:
        if (state.sessions.isEmpty) {
          return [
            ChildRecordsEmpty(
              message: l10n.parentP2FormNoSessions,
              icon: Icons.event_note_outlined,
            ),
          ];
        }
        return [
          for (final session in state.sessions) ...[
            _SessionOptionTile(
              key: Key('absence_session_${session.id}'),
              option: session,
              selected: session.id == state.selectedSessionId,
              requested: state.requestedSessionIds.contains(session.id),
              enabled: !state.isSubmitting,
              onTap: () => cubit.selectSession(session.id),
            ),
            AppSpacing.vGap8,
          ],
        ];
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _SessionOptionTile extends StatelessWidget {
  const _SessionOptionTile({
    super.key,
    required this.option,
    required this.selected,
    required this.requested,
    required this.enabled,
    required this.onTap,
  });

  final AbsenceSessionOption option;
  final bool selected;
  final bool requested;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final canSelect = enabled && !requested;
    final title = [
      option.className ?? l10n.parentP2UnknownClass,
      if (option.sessionNumber > 0)
        l10n.parentP2SessionNumber(option.sessionNumber),
    ].join(' · ');
    final muted = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    return Semantics(
      selected: selected,
      button: true,
      enabled: canSelect,
      child: Material(
        color: selected
            ? cs.primaryContainer.withValues(alpha: 0.4)
            : cs.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.borderLg,
          side: BorderSide(
            color: selected
                ? cs.primary
                : cs.outlineVariant.withValues(alpha: 0.5),
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: canSelect ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: canSelect ? cs.primary : cs.outline,
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: canSelect ? null : cs.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        absenceSessionTimeText(
                          option.date,
                          option.startTime,
                          option.endTime,
                        ),
                        style: muted,
                      ),
                      if (option.topic != null)
                        Text(option.topic!, style: muted),
                      if (option.isPast)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: ChildRecordsChip(
                            label: l10n.parentP2SessionPast,
                            tone: ChildRecordsTone.warning,
                          ),
                        ),
                      if (requested)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: ChildRecordsChip(
                            label: l10n.parentP2FormSessionRequested,
                            tone: ChildRecordsTone.neutral,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
