import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/assignment_extension/assignment_extension_repository.dart';
import 'package:study/features/student/presentation/assignments/assignment_text.dart';
import 'package:study/features/student/presentation/assignments/student_extension_cubit.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Còn xin được không: hạn mới phải ≤ [due] + 30 ngày và sau [now].
bool extensionWindowOpen(DateTime due, DateTime now) =>
    due.add(kExtensionMaxAfterDue).isAfter(now);

/// Mốc gợi ý: sau max(hạn, bây giờ) một ngày, kẹp trong giới hạn 30 ngày.
DateTime defaultExtensionUntil(DateTime due, DateTime now) {
  final localDue = due.toLocal();
  final from = localDue.isAfter(now) ? localDue : now;
  final candidate = from.add(const Duration(days: 1));
  final max = localDue.add(kExtensionMaxAfterDue);
  return candidate.isAfter(max) ? max : candidate;
}

/// Kiểm như server: sau hạn và sau bây giờ, tối đa 30 ngày sau hạn.
String? validateExtensionUntil(
  AppLocalizations l10n,
  DateTime until,
  DateTime due,
  DateTime now,
) {
  if (!until.isAfter(due) || !until.isAfter(now)) {
    return l10n.studentExtensionErrorUntil;
  }
  if (until.difference(due) > kExtensionMaxAfterDue) {
    return l10n.studentExtensionErrorTooLong;
  }
  return null;
}

/// Câu lỗi theo mã backend; mã lạ dùng message server, lỗi mạng dùng câu chung.
String studentExtensionFailureText(AppLocalizations l10n, Failure failure) {
  return switch (failure.code) {
    ExtensionErrorCode.tooLong => l10n.studentExtensionErrorTooLong,
    ExtensionErrorCode.untilInvalid ||
    ExtensionErrorCode.invalidTime => l10n.studentExtensionErrorUntil,
    ExtensionErrorCode.exists => l10n.studentExtensionErrorExists,
    ExtensionErrorCode.noDeadline => l10n.studentExtensionErrorNoDeadline,
    ExtensionErrorCode.classArchived => l10n.studentExtensionErrorArchived,
    ExtensionErrorCode.forbidden => l10n.studentExtensionErrorForbidden,
    _ when failure is ServerFailure && failure.message != null =>
      failure.message!,
    _ => l10n.studentExtensionErrorGeneric,
  };
}

/// Sheet xin gia hạn; trả true khi đã gửi thành công.
Future<bool?> showStudentExtensionSheet(
  BuildContext context, {
  required StudentExtensionCubit cubit,
  required DateTime due,
  DateTime? now,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ExtensionSheet(cubit: cubit, due: due, now: now),
  );
}

class _ExtensionSheet extends StatefulWidget {
  const _ExtensionSheet({required this.cubit, required this.due, this.now});

  final StudentExtensionCubit cubit;
  final DateTime due;
  final DateTime? now;

  @override
  State<_ExtensionSheet> createState() => _ExtensionSheetState();
}

class _ExtensionSheetState extends State<_ExtensionSheet> {
  final _reason = TextEditingController();
  late DateTime _until;
  String? _untilError;
  String? _reasonError;
  String? _submitError;
  bool _sending = false;

  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _until = defaultExtensionUntil(widget.due, _now);
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickUntil() async {
    final due = widget.due.toLocal();
    final now = _now;
    final first = due.isAfter(now) ? due : now;
    final last = due.add(kExtensionMaxAfterDue);
    final date = await showDatePicker(
      context: context,
      initialDate: _until.isBefore(first) ? first : _until,
      firstDate: DateTime(first.year, first.month, first.day),
      lastDate: last,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_until),
    );
    if (time == null || !mounted) return;
    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      _until = picked;
      _untilError = validateExtensionUntil(
        AppLocalizations.of(context)!,
        picked,
        widget.due,
        _now,
      );
    });
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context)!;
    final untilError = validateExtensionUntil(l10n, _until, widget.due, _now);
    final reasonError = _reason.text.trim().isEmpty
        ? l10n.studentExtensionReasonRequired
        : null;
    setState(() {
      _untilError = untilError;
      _reasonError = reasonError;
      _submitError = null;
    });
    if (untilError != null || reasonError != null) return;
    setState(() => _sending = true);
    final failure = await widget.cubit.submit(
      reason: _reason.text,
      until: _until,
    );
    if (!mounted) return;
    if (failure == null) {
      Navigator.pop(context, true);
      return;
    }
    final text = studentExtensionFailureText(l10n, failure);
    setState(() {
      _sending = false;
      // Lỗi về mốc thời gian hiện dưới ô ngày, còn lại dưới nút
      if (failure.code == ExtensionErrorCode.tooLong ||
          failure.code == ExtensionErrorCode.untilInvalid ||
          failure.code == ExtensionErrorCode.invalidTime) {
        _untilError = text;
      } else {
        _submitError = text;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.studentExtensionSheetTitle,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              AppSpacing.vGap4,
              Text(
                l10n.studentExtensionCurrentDue(
                  formatAssignmentDateTime(widget.due),
                ),
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              AppSpacing.vGap16,
              InkWell(
                key: const Key('extension_until_field'),
                onTap: _sending ? null : _pickUntil,
                borderRadius: AppRadius.borderMd,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.studentExtensionUntilLabel,
                    helperText: _untilError == null
                        ? l10n.studentExtensionUntilHint
                        : null,
                    errorText: _untilError,
                    errorMaxLines: 3,
                    helperMaxLines: 2,
                    suffixIcon: const Icon(Icons.event_outlined),
                  ),
                  child: Text(formatAssignmentDateTime(_until)),
                ),
              ),
              AppSpacing.vGap16,
              TextField(
                key: const Key('extension_reason_field'),
                controller: _reason,
                enabled: !_sending,
                minLines: 3,
                maxLines: 6,
                maxLength: kExtensionReasonMaxLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.studentExtensionReasonLabel,
                  errorText: _reasonError,
                  alignLabelWithHint: true,
                ),
                onChanged: (_) {
                  if (_reasonError != null) {
                    setState(() => _reasonError = null);
                  }
                },
              ),
              Text(
                l10n.studentExtensionReviewNote,
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              if (_submitError != null) ...[
                AppSpacing.vGap12,
                Text(
                  _submitError!,
                  key: const Key('extension_submit_error'),
                  style: tt.bodyMedium?.copyWith(color: cs.error),
                ),
              ],
              AppSpacing.vGap16,
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: l10n.cancel,
                      variant: AppButtonVariant.secondary,
                      onPressed: _sending
                          ? null
                          : () => Navigator.pop(context, false),
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: AppButton(
                      key: const Key('extension_send'),
                      label: l10n.studentExtensionSend,
                      loading: _sending,
                      onPressed: _send,
                    ),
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
