import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/bloc/login/login_bloc.dart';
import 'package:study/features/auth/data/oauth/oauth_callback.dart';
import 'package:study/features/auth/data/oauth/oauth_login_exception.dart';
import 'package:study/features/auth/data/select_role_error_code.dart';
import 'package:study/l10n/app_localizations.dart';

// Lỗi mạng/không rõ dùng l10n; lỗi nghiệp vụ giữ message từ server
String loginFailureMessage(AppLocalizations l10n, LoginFailure state) {
  if (state.incompleteResponse) return l10n.authLoginFailedGeneric;
  return switch (state.failure) {
    NetworkFailure(kind: NetworkFailureKind.timeout) =>
      l10n.errorNetworkTimeout,
    NetworkFailure(kind: NetworkFailureKind.badCertificate) =>
      l10n.errorNetworkBadCertificate,
    NetworkFailure() => l10n.errorNetworkError,
    UnknownFailure() => l10n.errorUnknown,
    ServerFailure(code: SelectRoleErrorCode.incomplete) =>
      l10n.authLoginIncomplete,
    ServerFailure(code: SelectRoleErrorCode.profileMismatch) =>
      l10n.authSelectRoleProfileMismatch,
    _ => state.message,
  };
}

// Câu thân thiện cho lỗi OAuth mobile, không lộ mã kỹ thuật
String oauthFailureMessage(AppLocalizations l10n, LoginOAuthFailure state) {
  return switch (state.reason) {
    OAuthLoginFailureReason.callbackError => _oauthCallbackMessage(
      l10n,
      state.callbackError,
    ),
    OAuthLoginFailureReason.invalidGrant => l10n.authOAuthErrorInvalidGrant,
    OAuthLoginFailureReason.accountLocked => l10n.authOAuthErrorAccountLocked,
    OAuthLoginFailureReason.rateLimited => l10n.authOAuthErrorRateLimited,
    OAuthLoginFailureReason.browserUnavailable =>
      l10n.authOAuthErrorBrowserUnavailable,
    OAuthLoginFailureReason.cancelled ||
    OAuthLoginFailureReason.inProgress ||
    OAuthLoginFailureReason.invalidCallback => l10n.authOAuthErrorGeneric,
  };
}

String _oauthCallbackMessage(AppLocalizations l10n, String? code) {
  return switch (code) {
    OAuthCallbackErrorCode.accessDenied => l10n.authOAuthErrorAccessDenied,
    OAuthCallbackErrorCode.invalidRequest => l10n.authOAuthErrorInvalidRequest,
    OAuthCallbackErrorCode.linkUnsupported =>
      l10n.authOAuthErrorLinkUnsupported,
    OAuthCallbackErrorCode.unsupportedProvider =>
      l10n.authOAuthErrorUnsupportedProvider,
    OAuthCallbackErrorCode.invalidState => l10n.authOAuthErrorInvalidState,
    OAuthCallbackErrorCode.providerError => l10n.authOAuthErrorProvider,
    OAuthCallbackErrorCode.accountNotVerified =>
      l10n.authOAuthErrorAccountNotVerified,
    OAuthCallbackErrorCode.emailRequired => l10n.authOAuthErrorEmailRequired,
    OAuthCallbackErrorCode.emailUnverified =>
      l10n.authOAuthErrorEmailUnverified,
    OAuthCallbackErrorCode.accountDisabled =>
      l10n.authOAuthErrorAccountDisabled,
    OAuthCallbackErrorCode.serverError => l10n.authOAuthErrorServer,
    _ => l10n.authOAuthErrorGeneric,
  };
}

/// access_denied là người dùng tự huỷ ở trang provider: hiện câu trung tính, không tô đỏ.
bool isOAuthUserCancel(LoginOAuthFailure state) =>
    state.reason == OAuthLoginFailureReason.callbackError &&
    state.callbackError == OAuthCallbackErrorCode.accessDenied;
