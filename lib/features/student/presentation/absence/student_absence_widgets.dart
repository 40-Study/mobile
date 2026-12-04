import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Câu lỗi đơn xin phép phía học viên; mã chung dùng lại câu của phụ huynh.
String studentAbsenceFailureText(
  AppLocalizations l10n,
  Failure failure, {
  ChildRecordsAction action = ChildRecordsAction.load,
}) => switch (failure) {
  ServerFailure(code: 'ERR_ABSENCE_NOT_REQUESTER') =>
    l10n.studentAbsenceErrorNotRequester,
  ServerFailure(code: kErrAbsenceConfirmRequired) =>
    l10n.studentAbsenceErrorConfirmRequired,
  ServerFailure(code: 'NOT_STUDENT') => l10n.studentAbsenceErrorNotStudent,
  ServerFailure(code: 'ERR_ABSENCE_REQUEST_DUPLICATE') =>
    l10n.studentAbsenceErrorDuplicate,
  ServerFailure(statusCode: 404) when action == ChildRecordsAction.submit =>
    l10n.studentAbsenceErrorSessionNotFound,
  _ => childRecordsFailureText(l10n, failure, action: action),
};

/// `Buổi 9 · Python cơ bản` (thiếu số buổi thì chỉ tên lớp).
String studentAbsenceSessionTitle(
  AppLocalizations l10n, {
  required String? className,
  int sessionNumber = 0,
}) => [
  if (sessionNumber > 0) l10n.parentP2SessionNumber(sessionNumber),
  className ?? l10n.parentP2UnknownClass,
].join(' · ');

/// `Thứ Sáu 06/12, 18:00–19:30`.
String studentAbsenceTimeText(
  AppLocalizations l10n,
  DateTime? date,
  String start,
  String end,
) {
  final time = start.isEmpty ? '' : (end.isEmpty ? start : '$start–$end');
  final day = date == null
      ? ''
      : DateFormat('EEEE dd/MM', l10n.localeName).format(date);
  return [day, time].where((s) => s.isNotEmpty).join(', ');
}

/// Dòng nhãn – giá trị phẳng (giống chi tiết buổi học).
class StudentAbsenceKvRow extends StatelessWidget {
  const StudentAbsenceKvRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
            AppSpacing.hGap12,
            Expanded(
              flex: 3,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: tt.bodyMedium?.copyWith(
                  color: valueColor ?? cs.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
