import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/presentation/absence/absence_warning_block.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/student/bloc/absence/student_absence_form_cubit.dart';
import 'package:study/features/student/presentation/absence/student_absence_widgets.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Buổi xin phép, điền sẵn từ chi tiết buổi học.
class StudentAbsenceSessionInfo {
  const StudentAbsenceSessionInfo({
    required this.sessionId,
    this.className,
    this.sessionNumber = 0,
    this.date,
    this.startTime = '',
    this.endTime = '',
  });

  final String sessionId;
  final String? className;
  final int sessionNumber;

  /// Ngày học (giờ VN, không giờ).
  final DateTime? date;

  /// `HH:mm` giờ VN.
  final String startTime;
  final String endTime;
}

/// Mở form; trả về đơn vừa tạo (null nếu thoát).
Future<AbsenceRequest?> openStudentAbsenceForm(
  BuildContext context, {
  required StudentAbsenceSessionInfo session,
  required StudentAbsenceRepository repository,
}) => Navigator.of(context).push<AbsenceRequest>(
  MaterialPageRoute<AbsenceRequest>(
    builder: (_) =>
        StudentAbsenceFormScreen(session: session, repository: repository),
  ),
);

/// Học viên tự xin phép một buổi: cảnh báo vắng nhiều (preview) + lý do.
class StudentAbsenceFormScreen extends StatelessWidget {
  const StudentAbsenceFormScreen({
    super.key,
    required this.session,
    required this.repository,
  });

  final StudentAbsenceSessionInfo session;
  final StudentAbsenceRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          StudentAbsenceFormCubit(repository, sessionId: session.sessionId)
            ..loadPreview(),
      child: _FormView(session: session),
    );
  }
}

class _FormView extends StatefulWidget {
  const _FormView({required this.session});

  final StudentAbsenceSessionInfo session;

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit(StudentAbsenceFormCubit cubit) {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    cubit.submit(_reason.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return BlocConsumer<StudentAbsenceFormCubit, StudentAbsenceFormState>(
      listenWhen: (prev, next) =>
          prev.submitStatus != next.submitStatus &&
          next.submitStatus == StudentAbsenceSubmitStatus.success,
      listener: (context, state) => Navigator.of(context).pop(state.created),
      builder: (context, state) {
        final cubit = context.read<StudentAbsenceFormCubit>();
        final s = widget.session;
        final preview = state.preview;
        // Preview có thông tin buổi chuẩn từ server thì ưu tiên
        final title = studentAbsenceSessionTitle(
          l10n,
          className: preview?.className ?? s.className,
          sessionNumber: preview?.sessionNumber ?? s.sessionNumber,
        );
        final time = studentAbsenceTimeText(
          l10n,
          preview?.sessionDate ?? s.date,
          preview?.startTime.isNotEmpty ?? false
              ? preview!.startTime
              : s.startTime,
          preview?.endTime.isNotEmpty ?? false ? preview!.endTime : s.endTime,
        );
        final blocked =
            state.previewStatus == StudentAbsencePreviewStatus.blocked;
        final error = state.blockFailure ?? state.submitFailure;
        return PopScope(
          // Không thoát giữa lúc gửi để không mất kết quả
          canPop: !state.isSubmitting,
          child: Scaffold(
            backgroundColor: cs.surface,
            appBar: AppBar(
              title: Text(l10n.studentAbsenceRequestAction),
              centerTitle: false,
              backgroundColor: cs.surface,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
            ),
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                children: [
                  AppRowGroup(
                    surface: false,
                    children: [
                      StudentAbsenceKvRow(
                        label: l10n.studentAbsenceSessionLabel,
                        value: title,
                      ),
                      if (time.isNotEmpty)
                        StudentAbsenceKvRow(
                          label: l10n.studentAbsenceTimeLabel,
                          value: time,
                        ),
                    ],
                  ),
                  if (state.previewStatus ==
                      StudentAbsencePreviewStatus.loading)
                    const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Center(
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                  if (state.showsWarnings && !blocked)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.xs,
                      ),
                      child: AbsenceWarningBlock(
                        title: l10n.absenceWarningTitleSelf,
                        stats: state.stats!,
                      ),
                    ),
                  if (!blocked)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        0,
                      ),
                      child: TextFormField(
                        key: const Key('student_absence_reason'),
                        controller: _reason,
                        enabled: !state.isSubmitting,
                        minLines: 3,
                        maxLines: 6,
                        maxLength: kAbsenceReasonMaxLength,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          labelText: l10n.studentAbsenceReasonLabel,
                          hintText: l10n.studentAbsenceReasonHint,
                          alignLabelWithHint: true,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) {
                            return l10n.studentAbsenceReasonRequired;
                          }
                          if (text.length > kAbsenceReasonMaxLength) {
                            return l10n.studentAbsenceReasonTooLong(
                              kAbsenceReasonMaxLength,
                            );
                          }
                          return null;
                        },
                      ),
                    ),
                  if (!blocked)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: Text(
                        l10n.studentAbsenceParentNotified,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        0,
                      ),
                      child: Text(
                        studentAbsenceFailureText(
                          l10n,
                          error,
                          action: ChildRecordsAction.submit,
                        ),
                        key: const Key('student_absence_error'),
                        style: tt.bodyMedium?.copyWith(color: cs.error),
                      ),
                    ),
                ],
              ),
            ),
            bottomNavigationBar: blocked
                ? null
                : ChildRecordsFooter(
                    child: AppButton(
                      key: const Key('student_absence_submit'),
                      label: state.showsWarnings
                          ? l10n.studentAbsenceSubmitAnyway
                          : l10n.studentAbsenceSubmit,
                      loading: state.isSubmitting,
                      onPressed: state.canSubmit ? () => _submit(cubit) : null,
                    ),
                  ),
          ),
        );
      },
    );
  }
}
