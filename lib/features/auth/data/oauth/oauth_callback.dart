/// Cấu hình deep link OAuth mobile, phải khớp CHÍNH XÁC allowlist backend
/// (MOBILE_OAUTH_REDIRECT_URIS, mặc định `com.duong.fortystudy://oauth/callback`).
abstract final class OAuthMobileConfig {
  static const scheme = 'com.duong.fortystudy';
  static const host = 'oauth';
  static const path = '/callback';
  static const redirectUri = '$scheme://$host$path';

  /// Provider backend hỗ trợ (GET /api/auth/oauth/:provider).
  static const providers = {'google', 'facebook', 'github'};
}

/// Mã lỗi backend trả qua deep link `?error=<mã>` (service/oauth_mobile.go).
abstract final class OAuthCallbackErrorCode {
  static const accessDenied = 'access_denied';
  static const invalidRequest = 'invalid_request';
  static const linkUnsupported = 'link_unsupported';
  static const unsupportedProvider = 'unsupported_provider';
  static const invalidState = 'invalid_state';
  static const providerError = 'provider_error';
  static const accountNotVerified = 'account_not_verified';
  static const emailRequired = 'email_required';
  static const emailUnverified = 'email_unverified';
  static const accountDisabled = 'account_disabled';
  static const serverError = 'server_error';
}

/// Kết quả deep link sau khi qua kiểm tra scheme/host/path.
sealed class OAuthCallbackResult {
  const OAuthCallbackResult();
}

/// Thành công: mã một lần (60s) để đổi lấy phiên.
final class OAuthCallbackCode extends OAuthCallbackResult {
  const OAuthCallbackCode(this.code);
  final String code;

  // Không để mã lọt vào log
  @override
  String toString() => 'OAuthCallbackCode(***)';
}

/// Backend báo lỗi bằng mã cố định.
final class OAuthCallbackError extends OAuthCallbackResult {
  const OAuthCallbackError(this.code);
  final String code;

  @override
  String toString() => 'OAuthCallbackError($code)';
}

/// URL không đúng redirect_uri đã gửi hoặc thiếu cả code lẫn error.
final class OAuthCallbackInvalid extends OAuthCallbackResult {
  const OAuthCallbackInvalid();
}

// Mã một lần là base64url 43 ký tự; backend giới hạn 128
final _codeRe = RegExp(r'^[A-Za-z0-9_-]{1,128}$');
final _errorRe = RegExp(r'^[a-z_]{1,64}$');

/// Parse deep link callback; chỉ chấp nhận đúng `com.duong.fortystudy://oauth/callback`.
OAuthCallbackResult parseOAuthCallback(String url) {
  final Uri uri;
  try {
    uri = Uri.parse(url);
  } on FormatException {
    return const OAuthCallbackInvalid();
  }
  if (uri.scheme != OAuthMobileConfig.scheme ||
      uri.host != OAuthMobileConfig.host ||
      uri.path != OAuthMobileConfig.path ||
      uri.hasPort ||
      uri.userInfo.isNotEmpty) {
    return const OAuthCallbackInvalid();
  }
  final params = uri.queryParametersAll;
  final errors = params['error'];
  final codes = params['code'];
  // Trùng tham số = URL bị chế, không đoán
  if ((errors?.length ?? 0) > 1 || (codes?.length ?? 0) > 1) {
    return const OAuthCallbackInvalid();
  }
  final error = errors?.single;
  if (error != null && error.isNotEmpty) {
    return _errorRe.hasMatch(error)
        ? OAuthCallbackError(error)
        : const OAuthCallbackInvalid();
  }
  final code = codes?.single;
  if (code != null && _codeRe.hasMatch(code)) {
    return OAuthCallbackCode(code);
  }
  return const OAuthCallbackInvalid();
}
