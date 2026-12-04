import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/absence/child_absence_form_cubit.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/presentation/absence/absence_warning_block.dart';
import 'package:study/features/parent/presentation/absence/child_absence_labels.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở form xin phép; gửi xong mở danh sách đơn kèm dòng báo đã gửi.
///
/// Trả về đơn vừa tạo (null nếu huỷ) để màn gọi cập nhật trạng thái.
Future<AbsenceRequest?> openChildAbsenceForm(
  BuildContext context, {
  String? childId,
  ChildAbsenceRepository? repository,
  String? initialSessionId,
  String? initialClassId,
  DateTime? initialDate,
}) async {
  final created = await Navigator.of(context).push<AbsenceRequest>(
    parentScopedRoute<AbsenceRequest>(
      context,
      (_) => ChildAbsenceFormScreen(
        childId: childId,
        repository: repository,
        initialSessionId: initialSessionId,
        initialClassId: initialClassId,
        initialDate: initialDate,
      ),
    ),
  );
  if (created == null || !context.mounted) return created;
  // Có scope → danh sách theo con đang chọn (form có thể đã đổi con)
  final hasScope = context.read<ParentChildScopeCubit?>() != null;
  await Navigator.of(context).push<void>(
    parentScopedRoute<void>(
      context,
      (_) => ChildAbsenceScreen(
        childId: hasScope ? null : childId,
        repository: repository,
        showCreatedNotice: true,
      ),
    ),
  );
  return created;
}

/// Form tạo đơn; pop về [AbsenceRequest] vừa tạo khi thành công.
class ChildAbsenceFormScreen extends StatelessWidget {
  const ChildAbsenceFormScreen({
    super.key,
    this.childId,
    this.repository,
    this.initialSessionId,
    this.initialClassId,
    this.initialDate,
    this.clock,
  });

  /// null = con đang chọn ở [ParentChildBar].
  final String? childId;

  /// Inject cho test; mặc định lấy từ DI.
  final ChildAbsenceRepository? repository;

  /// Buổi chọn sẵn khi mở từ chi tiết buổi học.
  final String? initialSessionId;

  /// Mở từ ô vắng ở Chuyên cần: khớp buổi theo lớp + ngày.
  final String? initialClassId;
  final DateTime? initialDate;
  final DateTime Function()? clock;

  bool _sameChild(String id) => childId == null || childId == id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repo = repository ?? diContainer<ChildAbsenceRepository>();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.parentDrawerAbsence),
        bottom: const ParentChildBar(),
      ),
      body: ParentSingleChildBuilder(
        childId: childId,
        builder: (context, id) => BlocProvider(
          // Đổi con → form mới cho con đó
          key: ValueKey(id),
          create: (_) => ChildAbsenceFormCubit(
            repo,
            childId: id,
            // Buổi chọn sẵn chỉ thuộc con ban đầu
            initialSessionId: _sameChild(id) ? initialSessionId : null,
            initialClassId: _sameChild(id) ? initialClassId : null,
            initialDate: _sameChild(id) ? initialDate : null,
            clock: clock,
          )..loadSessions(),
          child: const _FormView(),
        ),
      ),
    );
  }
}

enum _Reason { sick, family, exam, other }

class _FormView extends StatefulWidget {
  const _FormView();

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  final _formKey = GlobalKey<FormState>();
  final _note = TextEditingController();
  _Reason? _reason;
  bool _showSessionError = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String _reasonLabel(AppLocalizations l10n, _Reason r) => switch (r) {
    _Reason.sick => l10n.parentAbsenceReasonSick,
    _Reason.family => l10n.parentAbsenceReasonFamily,
    _Reason.exam => l10n.parentAbsenceReasonExam,
    _Reason.other => l10n.parentAbsenceReasonOther,
  };

  // Lý do gửi backend: chip (trừ "Khác") + ghi chú
  String _composeReason(AppLocalizations l10n) {
    final r = _reason;
    final chip = r == null || r == _Reason.other ? '' : _reasonLabel(l10n, r);
    final note = _note.text.trim();
    return [chip, note].where((s) => s.isNotEmpty).join(': ');
  }

  void _submit(ChildAbsenceFormCubit cubit) {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState?.validate() ?? false;
    final hasSession = cubit.state.selectedSessionId != null;
    setState(() => _showSessionError = !hasSession);
    if (!formOk || !hasSession) return;
    cubit.submit(_composeReason(AppLocalizations.of(context)!));
  }

  Future<void> _pickSession(ChildAbsenceFormCubit cubit) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => _SessionSheet(cubit: cubit),
    );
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
        final cs = Theme.of(context).colorScheme;
        final tt = Theme.of(context).textTheme;
        final canSubmit =
            state.status == ChildAbsenceFormStatus.ready &&
            state.sessions.isNotEmpty;
        return PopScope(
          // Không cho thoát giữa lúc đang gửi để tránh mất kết quả
          canPop: !state.isSubmitting,
          child: Column(
            children: [
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      _Label(l10n.parentAbsenceFormSessionLabel),
                      AppSpacing.vGap8,
                      _sessionField(context, state, cubit, l10n),
                      if (state.showsWarnings) ...[
                        AppSpacing.vGap16,
                        AbsenceWarningBlock(
                          title: _warningTitle(context, cubit.childId, l10n),
                          stats: state.stats!,
                        ),
                      ],
                      AppSpacing.vGap24,
                      _Label(l10n.parentP2FormReasonLabel),
                      AppSpacing.vGap8,
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final r in _Reason.values)
                            ChoiceChip(
                              key: Key('absence_reason_${r.name}'),
                              label: Text(_reasonLabel(l10n, r)),
                              selected: _reason == r,
                              onSelected: state.isSubmitting
                                  ? null
                                  : (on) =>
                                        setState(() => _reason = on ? r : null),
                            ),
                        ],
                      ),
                      AppSpacing.vGap24,
                      _Label(l10n.parentAbsenceFormNoteLabel),
                      AppSpacing.vGap8,
                      TextFormField(
                        // Giữ FormFieldState khi children đổi index
                        key: const ValueKey('absence-reason'),
                        controller: _note,
                        enabled: !state.isSubmitting,
                        minLines: 3,
                        maxLines: 6,
                        maxLength: kAbsenceReasonMaxLength,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: l10n.parentP2FormReasonHint,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (_) {
                          final text = _composeReason(l10n);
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
                          style: tt.bodyMedium?.copyWith(color: cs.error),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              ChildRecordsFooter(
                child: AppButton(
                  key: const Key('absence_submit'),
                  // Đã hiện cảnh báo → gửi kèm xác nhận
                  label: state.showsWarnings
                      ? l10n.studentAbsenceSubmitAnyway
                      : l10n.parentP2FormSubmit,
                  loading: state.isSubmitting,
                  onPressed: canSubmit ? () => _submit(cubit) : null,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _warningTitle(
    BuildContext context,
    String childId,
    AppLocalizations l10n,
  ) {
    final name = context
        .read<ParentChildScopeCubit?>()
        ?.state
        .childById(childId)
        ?.name;
    return name == null || name.isEmpty
        ? l10n.absenceWarningTitleChildGeneric
        : l10n.absenceWarningTitleChild(name);
  }

  Widget _sessionField(
    BuildContext context,
    ChildAbsenceFormState state,
    ChildAbsenceFormCubit cubit,
    AppLocalizations l10n,
  ) {
    switch (state.status) {
      case ChildAbsenceFormStatus.initial:
      case ChildAbsenceFormStatus.loading:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Center(child: CircularProgressIndicator()),
        );
      case ChildAbsenceFormStatus.failure:
        return ChildRecordsError(
          message: childRecordsFailureText(l10n, state.loadFailure!),
          onRetry: cubit.loadSessions,
        );
      case ChildAbsenceFormStatus.ready:
        if (state.sessions.isEmpty) {
          return ChildRecordsEmpty(
            message: l10n.parentP2FormNoSessions,
            icon: Icons.event_note_outlined,
          );
        }
        final selected = state.sessions
            .where((s) => s.id == state.selectedSessionId)
            .firstOrNull;
        final showError = _showSessionError && selected == null;
        return InkWell(
          key: const Key('absence_session_field'),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: state.isSubmitting ? null : () => _pickSession(cubit),
          child: InputDecorator(
            isEmpty: selected == null,
            decoration: InputDecoration(
              hintText: l10n.parentP2FormSessionLabel,
              border: const OutlineInputBorder(),
              suffixIcon: const Icon(Icons.expand_more_rounded),
              errorText: showError ? l10n.parentP2FormSessionRequired : null,
            ),
            child: selected == null
                ? null
                : Text(absenceSessionTitle(l10n, selected)),
          ),
        );
    }
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Sheet chọn buổi: dòng phẳng; buổi đã huỷ/đã có đơn bị khoá (theo backend).
class _SessionSheet extends StatelessWidget {
  const _SessionSheet({required this.cubit});

  final ChildAbsenceFormCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: BlocBuilder<ChildAbsenceFormCubit, ChildAbsenceFormState>(
          bloc: cubit,
          builder: (context, state) => ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: Text(
                  l10n.parentP2FormSessionLabel,
                  style: tt.titleMedium,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Text(
                  l10n.parentP2FormHelper,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
              AppRowGroup(
                surface: false,
                children: [
                  for (final s in state.sessions)
                    _SessionRow(
                      option: s,
                      selected: s.id == state.selectedSessionId,
                      requested: state.requestedSessionIds.contains(s.id),
                      onTap: () {
                        cubit.selectSession(s.id);
                        Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.option,
    required this.selected,
    required this.requested,
    required this.onTap,
  });

  final AbsenceSessionOption option;
  final bool selected;
  final bool requested;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    // Buổi đã bắt đầu bị lọc ở cubit; còn khoá buổi huỷ + đơn trùng
    final canSelect = !requested && !option.isCancelled;
    final note = option.isCancelled
        ? l10n.parentSessionStatusCancelled
        : requested
        ? l10n.parentP2FormSessionRequested
        : null;
    // Mỗi ý một dòng phụ thay vì nối "·"
    final sub = [
      [
        if (option.sessionNumber > 0)
          l10n.parentP2SessionNumber(option.sessionNumber),
        absenceSessionTimeText(option.date, option.startTime, option.endTime),
      ].where((s) => s.isNotEmpty).join(', '),
      ?option.topic,
      ?note,
    ].where((s) => s.isNotEmpty).join('\n');
    return Semantics(
      selected: selected,
      enabled: canSelect,
      child: Opacity(
        opacity: canSelect ? 1 : 0.55,
        child: AppListRow(
          key: Key('absence_session_${option.id}'),
          title: option.className ?? l10n.parentP2UnknownClass,
          subtitle: sub,
          onTap: canSelect ? onTap : null,
          trailing: selected
              ? Icon(Icons.check_rounded, color: cs.primary)
              : null,
        ),
      ),
    );
  }
}
