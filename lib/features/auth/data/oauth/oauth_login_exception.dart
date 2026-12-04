/// Lý do đăng nhập OAuth mobile thất bại, UI map sang l10n.
enum OAuthLoginFailureReason {
  /// Người dùng đóng trình duyệt: không báo lỗi đỏ.
  cancelled,

  /// Đang có một lượt đăng nhập OAuth khác.
  inProgress,

  /// Backend trả `?error=<mã>` qua deep link, xem [OAuthLoginException.callbackError].
  callbackError,

  /// Deep link sai scheme/host/path hoặc thiếu code.
  invalidCallback,

  /// Không mở được trình duyệt hệ thống.
  browserUnavailable,

  /// 400 ERR_OAUTH_INVALID_GRANT: mã hết hạn/đã dùng/sai verifier.
  invalidGrant,

  /// 401 ACCOUNT_LOCKED.
  accountLocked,

  /// 429: quá nhiều lượt.
  rateLimited,
}

class OAuthLoginException implements Exception {
  const OAuthLoginException(this.reason, {this.callbackError});

  final OAuthLoginFailureReason reason;

  /// Mã lỗi deep link (OAuthCallbackErrorCode) khi [reason] = callbackError.
  final String? callbackError;

  @override
  String toString() => 'OAuthLoginException($reason, $callbackError)';
}
