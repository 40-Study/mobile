import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

/// Map [Failure] của gói AI sang câu l10n.
String aiFailureText(AppLocalizations l10n, Failure failure) {
  if (failure is NetworkFailure) return networkFailureText(l10n, failure);
  return switch (aiErrorKindOf(failure)) {
    AiErrorKind.rateLimited => switch (aiRetryAfterSeconds(failure)) {
      final int s => l10n.studentAiRateLimited(s),
      null => l10n.studentAiRateLimitedNoTime,
    },
    AiErrorKind.unavailable => l10n.studentAiUnavailable,
    AiErrorKind.interrupted => l10n.studentAiInterrupted,
    AiErrorKind.invalidRequest => l10n.studentAiInvalidMessage,
    AiErrorKind.sessionExpired => l10n.studentSessionExpired,
    AiErrorKind.network => l10n.errorNetworkError,
    AiErrorKind.cancelled || AiErrorKind.unknown => l10n.errorUnknown,
  };
}
