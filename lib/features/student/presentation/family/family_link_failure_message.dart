import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

/// Message hiển thị theo status/code backend; 5xx/unknown dùng [fallback].
///
/// Code đã biết luôn dùng l10n (message backend chỉ có tiếng Việt, không theo
/// locale); message server chỉ hiện khi 4xx không có code đã biết.
String familyLinkFailureText(
  AppLocalizations l10n,
  Failure failure, {
  required String fallback,
  String? rateLimitMessage,
}) {
  switch (failure) {
    case NetworkFailure():
      return networkFailureText(l10n, failure);
    case UnauthorizedFailure():
      return l10n.studentFamilySessionExpired;
    case ServerFailure(:final statusCode, :final code, :final message):
      final status = statusCode ?? 0;
      final hasMessage = message != null && message.isNotEmpty;
      final codeDefault = _codeDefault(l10n, code);
      if (codeDefault != null) return codeDefault;
      // 429 không có code: rate limiter IP/global
      if (status == 429) {
        return rateLimitMessage ?? l10n.studentFamilyRateLimited;
      }
      if (status == 403) return l10n.studentFamilyForbidden;
      if (status >= 400 && status < 500 && hasMessage) return message;
      return fallback;
    case CacheFailure() || UnknownFailure():
      return fallback;
  }
}

String? _codeDefault(AppLocalizations l10n, String? code) => switch (code) {
  FamilyLinkErrorCode.studentNotFound => l10n.studentFamilyErrorStudentNotFound,
  FamilyLinkErrorCode.pendingExists => l10n.studentFamilyErrorPendingExists,
  FamilyLinkErrorCode.alreadyActive => l10n.studentFamilyErrorAlreadyActive,
  FamilyLinkErrorCode.circular => l10n.studentFamilyErrorCircular,
  FamilyLinkErrorCode.cooldown => l10n.studentFamilyErrorCooldown,
  FamilyLinkErrorCode.dailyLimit => l10n.studentFamilyErrorDailyLimit,
  FamilyLinkErrorCode.linkSelf => l10n.studentFamilyErrorLinkSelf,
  FamilyLinkErrorCode.parentRoleRequired =>
    l10n.studentFamilyErrorParentRoleRequired,
  FamilyLinkErrorCode.parentRoleRevoked =>
    l10n.studentFamilyErrorParentRoleRevoked,
  FamilyLinkErrorCode.requestNotFound => l10n.studentFamilyErrorRequestNotFound,
  FamilyLinkErrorCode.requestNotPending =>
    l10n.studentFamilyErrorRequestNotPending,
  FamilyLinkErrorCode.linkNotFound => l10n.studentFamilyErrorLinkNotFound,
  FamilyLinkErrorCode.validationFailed =>
    l10n.studentFamilyErrorValidationFailed,
  FamilyLinkErrorCode.minorCannotUnlink =>
    l10n.studentFamilyErrorMinorCannotUnlink,
  FamilyLinkErrorCode.minorPermissionsLocked =>
    l10n.studentFamilyErrorMinorPermissionsLocked,
  FamilyLinkErrorCode.invalidStudentDob =>
    l10n.studentFamilyErrorInvalidStudentDob,
  _ => null,
};

String familyLinkRelationshipText(AppLocalizations l10n, String relationship) {
  return switch (relationship) {
    'parent' => l10n.studentFamilyRelationshipParent,
    'guardian' => l10n.studentFamilyRelationshipGuardian,
    'grandparent' => l10n.studentFamilyRelationshipGrandparent,
    _ => l10n.studentFamilyRelationshipOther,
  };
}
