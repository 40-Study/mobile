import 'package:study/l10n/app_localizations.dart';

String contestStatus(dynamic value, AppLocalizations l10n) =>
    switch ('$value') {
      'DRAFT' => l10n.teacherContestStatusDraft,
      'PENDING_REVIEW' => l10n.teacherContestStatusPendingReview,
      'PUBLISHED' => l10n.teacherContestStatusPublished,
      'REJECTED' => l10n.teacherContestStatusRejected,
      'CANCELLED' => l10n.teacherContestStatusCancelled,
      _ => '$value',
    };
