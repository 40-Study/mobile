import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

/// Map [Failure] của gói live sang câu l10n.
String studentLiveFailureText(AppLocalizations l10n, Failure failure) {
  if (failure is NetworkFailure) return networkFailureText(l10n, failure);
  return switch (studentLiveErrorKindOf(failure)) {
    StudentLiveErrorKind.network => l10n.errorNetworkError,
    StudentLiveErrorKind.sessionExpired => l10n.studentSessionExpired,
    StudentLiveErrorKind.notStarted => l10n.studentLiveErrorNotStarted,
    StudentLiveErrorKind.ended => l10n.studentLiveErrorEnded,
    StudentLiveErrorKind.cancelled => l10n.studentLiveErrorCancelled,
    StudentLiveErrorKind.notMember => l10n.studentLiveErrorNotMember,
    StudentLiveErrorKind.kicked => l10n.studentLiveErrorKicked,
    StudentLiveErrorKind.full => l10n.studentLiveErrorFull,
    StudentLiveErrorKind.notFound => l10n.studentLiveErrorNotFound,
    StudentLiveErrorKind.unavailable => l10n.studentLiveErrorUnavailable,
    StudentLiveErrorKind.connectFailed => l10n.studentLiveErrorConnectFailed,
    StudentLiveErrorKind.duplicateIdentity => l10n.studentLiveErrorDuplicate,
    StudentLiveErrorKind.unknown => l10n.errorUnknown,
  };
}

/// Lỗi vĩnh viễn (hết buổi, không thuộc lớp, bị mời ra) → không cho thử lại.
bool studentLiveFailureRetryable(Failure failure) {
  return switch (studentLiveErrorKindOf(failure)) {
    StudentLiveErrorKind.ended ||
    StudentLiveErrorKind.cancelled ||
    StudentLiveErrorKind.notMember ||
    StudentLiveErrorKind.kicked ||
    StudentLiveErrorKind.notFound => false,
    _ => true,
  };
}
