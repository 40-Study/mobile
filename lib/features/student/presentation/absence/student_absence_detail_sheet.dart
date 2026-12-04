import 'package:flutter/material.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/presentation/absence/child_absence_labels.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/student/presentation/absence/student_absence_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở chi tiết đơn; trả `true` khi học viên chọn huỷ VÀ đã xác nhận.
Future<bool> showStudentAbsenceDetail(
  BuildContext context,
  AbsenceRequest request, {
  bool cancelling = false,
}) async {
  final cancel = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) =>
        StudentAbsenceDetailSheet(request: request, cancelling: cancelling),
  );
  if (cancel != true || !context.mounted) return false;
  return confirmStudentAbsenceCancel(context, request);
}

/// Hộp xác nhận huỷ đơn.
Future<bool> confirmStudentAbsenceCancel(
  BuildContext context,
  AbsenceRequest request,
) async {
  final l10n = AppLocalizations.of(context)!;
  final session = [
    studentAbsenceSessionTitle(
      l10n,
      className: request.className,
      sessionNumber: request.sessionNumber,
    ),
    studentAbsenceTimeText(l10n, request.sessionDate, request.startTime, ''),
  ].where((s) => s.isNotEmpty).join(', ');
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.parentP2AbsenceCancelConfirmTitle),
      content: Text(l10n.studentAbsenceCancelConfirmBody(session)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.parentP2AbsenceKeep),
        ),
        FilledButton(
          key: const Key('student_absence_cancel_confirm'),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
            foregroundColor: Theme.of(dialogContext).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.parentP2AbsenceCancelAction),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Chi tiết đơn: buổi, lý do, người gửi, trạng thái, ghi chú giảng viên.
/// Pop `true` khi bấm "Huỷ đơn" (chỉ đơn mình gửi còn chờ duyệt).
class StudentAbsenceDetailSheet extends StatelessWidget {
  const StudentAbsenceDetailSheet({
    super.key,
    required this.request,
    this.cancelling = false,
  });

  final AbsenceRequest request;
  final bool cancelling;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final time = studentAbsenceTimeText(
      l10n,
      request.sessionDate,
      request.startTime,
      request.endTime,
    );
    final parentName = request.parentName ?? request.requesterName;
    final requester = request.isFiledByStudent
        ? l10n.studentAbsenceRequesterSelf
        : parentName == null
        ? l10n.studentAbsenceFiledByParent
        : l10n.studentAbsenceRequesterParent(parentName);
    final createdAt = request.createdAt;
    final note = request.reviewNote;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Text(
                l10n.studentAbsenceDetailTitle,
                style: tt.titleMedium,
              ),
            ),
            AppRowGroup(
              surface: false,
              children: [
                StudentAbsenceKvRow(
                  label: l10n.studentAbsenceSessionLabel,
                  value: studentAbsenceSessionTitle(
                    l10n,
                    className: request.className,
                    sessionNumber: request.sessionNumber,
                  ),
                ),
                if (time.isNotEmpty)
                  StudentAbsenceKvRow(
                    label: l10n.studentAbsenceTimeLabel,
                    value: time,
                  ),
                StudentAbsenceKvRow(
                  label: l10n.studentAbsenceReasonLabel,
                  value: request.reason,
                ),
                StudentAbsenceKvRow(
                  label: l10n.studentAbsenceRequesterLabel,
                  value: requester,
                ),
                StudentAbsenceKvRow(
                  key: const Key('student_absence_detail_status'),
                  label: l10n.studentAbsenceStatusLabel,
                  value: request.status.label(l10n),
                  valueColor: childRecordsToneColor(
                    context,
                    request.status.tone,
                  ),
                ),
                if (note != null)
                  StudentAbsenceKvRow(
                    label: l10n.studentAbsenceReviewNoteLabel,
                    value: note,
                  ),
              ],
            ),
            if (createdAt != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  l10n.parentP2AbsenceSentAt(formatChildVnDateTime(createdAt)),
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            if (!request.isFiledByStudent)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  0,
                ),
                child: Text(
                  l10n.studentAbsenceParentOnlyCancel,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            // Đơn phụ huynh gửi: học viên không huỷ được (backend 403)
            if (request.canStudentCancel)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  0,
                ),
                child: AppButton(
                  key: const Key('student_absence_cancel'),
                  label: l10n.parentP2AbsenceCancelAction,
                  variant: AppButtonVariant.secondary,
                  loading: cancelling,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
