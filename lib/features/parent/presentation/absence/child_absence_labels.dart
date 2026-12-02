import 'package:flutter/material.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/l10n/app_localizations.dart';

/// Nhãn + tông màu trạng thái đơn xin phép.
extension AbsenceRequestStatusLabel on AbsenceRequestStatus {
  String label(AppLocalizations l10n) => switch (this) {
    AbsenceRequestStatus.pending => l10n.parentP2AbsencePending,
    AbsenceRequestStatus.approved => l10n.parentP2AbsenceApproved,
    AbsenceRequestStatus.rejected => l10n.parentP2AbsenceRejected,
    AbsenceRequestStatus.cancelled => l10n.parentP2AbsenceCancelledStatus,
    AbsenceRequestStatus.unknown => l10n.parentP2AbsenceUnknownStatus,
  };

  ChildRecordsTone get tone => switch (this) {
    AbsenceRequestStatus.pending => ChildRecordsTone.warning,
    AbsenceRequestStatus.approved => ChildRecordsTone.success,
    AbsenceRequestStatus.rejected => ChildRecordsTone.danger,
    AbsenceRequestStatus.cancelled ||
    AbsenceRequestStatus.unknown => ChildRecordsTone.neutral,
  };

  IconData get icon => switch (this) {
    AbsenceRequestStatus.pending => Icons.hourglass_empty,
    AbsenceRequestStatus.approved => Icons.check_circle_outline,
    AbsenceRequestStatus.rejected => Icons.block,
    AbsenceRequestStatus.cancelled => Icons.remove_circle_outline,
    AbsenceRequestStatus.unknown => Icons.help_outline,
  };
}

/// Dòng ngày + giờ buổi học: `05/12/2026 · 08:00–09:30`.
String absenceSessionTimeText(DateTime? date, String start, String end) {
  final time = start.isEmpty ? '' : (end.isEmpty ? start : '$start–$end');
  return [
    if (date != null) formatChildDay(date),
    if (time.isNotEmpty) time,
  ].join(' · ');
}

/// Tên buổi ngắn: `Toán 9A · T6 04/12 · 19:00`.
String absenceSessionTitle(AppLocalizations l10n, AbsenceSessionOption s) => [
  s.className ?? l10n.parentP2UnknownClass,
  '${parentWeekdayShort(l10n, s.date.weekday)} ${formatChildShortDay(s.date)}',
  if (s.startTime.isNotEmpty) s.startTime,
].join(' · ');
