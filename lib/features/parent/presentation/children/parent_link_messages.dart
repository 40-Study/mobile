import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_state.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/presentation/family/family_link_failure_message.dart';
import 'package:study/l10n/app_localizations.dart';

/// Map lỗi/notice của [ParentLinkState] sang chuỗi l10n.
extension ParentLinkMessages on AppLocalizations {
  String parentLinkValidationMessage(ParentLinkValidationError error) {
    return switch (error) {
      ParentLinkValidationError.emailRequired => parentLinkEmailRequired,
      ParentLinkValidationError.emailInvalid => parentLinkEmailInvalid,
      ParentLinkValidationError.relationshipRequired =>
        parentLinkRelationshipRequired,
      ParentLinkValidationError.dobRequired => parentLinkDobRequired,
      ParentLinkValidationError.messageTooLong => parentLinkMessageTooLong(
        kFamilyLinkMessageMaxLength,
      ),
    };
  }

  String? parentLinkSubmitErrorMessage(ParentLinkState state) {
    final validation = state.submitValidationError;
    if (validation != null) return parentLinkValidationMessage(validation);
    final failure = state.submitFailure;
    if (failure == null) return null;
    return _sendFailureText(failure);
  }

  // Gửi/gửi lại: cooldown có thời điểm → nói rõ khi nào gửi lại được
  String _sendFailureText(Failure failure) {
    final retryAt = parentLinkCooldownRetryAt(failure);
    if (retryAt != null) return parentLinkCooldownUntil(retryAt);
    return familyLinkFailureText(
      this,
      failure,
      fallback: parentLinkSendFailed,
      rateLimitMessage: parentLinkSendRateLimited,
    );
  }

  String parentLinkLoadErrorMessage(Failure? failure) {
    if (failure == null) return parentLinkLoadSentFailed;
    return familyLinkFailureText(
      this,
      failure,
      fallback: parentLinkLoadSentFailed,
    );
  }

  String parentLinkNoticeMessage(ParentLinkNotice notice) {
    final failure = notice.failure;
    return switch (notice.kind) {
      ParentLinkNoticeKind.requestSent => parentLinkRequestSent,
      ParentLinkNoticeKind.requestCancelled => parentLinkRequestCancelled,
      ParentLinkNoticeKind.childUnlinked => parentLinkChildUnlinked,
      ParentLinkNoticeKind.cancelFailed =>
        failure == null
            ? parentLinkCancelFailed
            : familyLinkFailureText(
                this,
                failure,
                fallback: parentLinkCancelFailed,
              ),
      ParentLinkNoticeKind.resendFailed =>
        failure == null ? parentLinkSendFailed : _sendFailureText(failure),
      ParentLinkNoticeKind.resendNeedsDob => parentLinkResendNeedsDob,
      ParentLinkNoticeKind.unlinkFailed =>
        failure == null
            ? parentLinkUnlinkFailed
            : familyLinkFailureText(
                this,
                failure,
                fallback: parentLinkUnlinkFailed,
              ),
    };
  }
}

// Backend (parent_link_service) chỉ ghi giờ gửi lại trong message:
// "... gửi lại yêu cầu sau 05/12/2026 14:30." (giờ VN)
final _cooldownAt = RegExp(r'\d{2}/\d{2}/\d{4} \d{2}:\d{2}');

/// Thời điểm gửi lại được của LINK_REQUEST_COOLDOWN; null = backend không trả.
String? parentLinkCooldownRetryAt(Failure failure) {
  if (failure is! ServerFailure ||
      failure.code != FamilyLinkErrorCode.cooldown) {
    return null;
  }
  return _cooldownAt.firstMatch(failure.message ?? '')?.group(0);
}
