import 'package:flutter/material.dart';
import 'package:study/features/student/data/reports/report_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

String reportSheetTitle(AppLocalizations l10n, ReportTargetType type) =>
    switch (type) {
      ReportTargetType.course => l10n.studentReportTitleCourse,
      ReportTargetType.review => l10n.studentReportTitleReview,
      ReportTargetType.discussion => l10n.studentReportTitleDiscussion,
      ReportTargetType.user => l10n.studentReportTitleUser,
    };

String reportReasonLabel(AppLocalizations l10n, ReportReason reason) =>
    switch (reason) {
      ReportReason.spam => l10n.studentReportReasonSpam,
      ReportReason.inappropriate => l10n.studentReportReasonInappropriate,
      ReportReason.copyright => l10n.studentReportReasonCopyright,
      ReportReason.harassment => l10n.studentReportReasonHarassment,
      ReportReason.other => l10n.studentReportReasonOther,
    };

String reportTypeLabel(AppLocalizations l10n, ReportTargetType? type) =>
    switch (type) {
      ReportTargetType.course => l10n.studentReportTypeCourse,
      ReportTargetType.review => l10n.studentReportTypeReview,
      ReportTargetType.discussion => l10n.studentReportTypeDiscussion,
      ReportTargetType.user => l10n.studentReportTypeUser,
      null => l10n.studentReportTypeUnknown,
    };

String reportStatusLabel(AppLocalizations l10n, ReportStatus status) =>
    switch (status) {
      ReportStatus.pending => l10n.studentReportStatusPending,
      ReportStatus.reviewing => l10n.studentReportStatusReviewing,
      ReportStatus.resolved => l10n.studentReportStatusResolved,
      ReportStatus.dismissed => l10n.studentReportStatusDismissed,
      ReportStatus.unknown => l10n.studentReportStatusUnknown,
    };

/// Màu chữ trạng thái: chỉ tô chữ, không nền.
Color reportStatusColor(BuildContext context, ReportStatus status) {
  final cs = Theme.of(context).colorScheme;
  final tokens = context.tokens;
  return switch (status) {
    ReportStatus.pending => tokens.warningText,
    ReportStatus.reviewing => cs.primary,
    ReportStatus.resolved => tokens.success,
    ReportStatus.dismissed || ReportStatus.unknown => cs.onSurfaceVariant,
  };
}
