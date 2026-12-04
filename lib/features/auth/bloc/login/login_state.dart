part of 'login_bloc.dart';

sealed class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object?> get props => [];
}

final class LoginInitial extends LoginState {}

final class LoginInProgress extends LoginState {}

/// Đăng nhập thành công (1 role - login hoàn tất).
final class LoginSuccess extends LoginState {
  const LoginSuccess(this.response);
  final AuthResponse response;

  @override
  List<Object?> get props => [response];
}

/// Cần chọn role từ danh sách đã có (2+ roles).
/// roles là UnifiedRoleDto[] từ API
final class LoginNeedsRoleSelection extends LoginState {
  const LoginNeedsRoleSelection({
    required this.sessionToken,
    required this.roles,
    this.requiresOrgSelection = false,
  });
  final String sessionToken;
  final List<RoleModel> roles;
  final bool requiresOrgSelection;

  @override
  List<Object?> get props => [sessionToken, roles, requiresOrgSelection];
}

/// Cần đăng ký role mới (0 roles - sau login không có role nào).
final class LoginNeedsRoleRegistration extends LoginState {
  const LoginNeedsRoleRegistration({required this.sessionToken, this.user});
  final String sessionToken;
  final UserModel? user;

  @override
  List<Object?> get props => [sessionToken, user];
}

/// Server đã cấp phiên cho vai trò tổ chức nhưng mobile chưa có shell → đã logout.
/// UI map sang l10n `authOrgRoleUnsupported`.
final class LoginRoleUnsupported extends LoginState {
  const LoginRoleUnsupported();
}

/// [failure] dùng để UI map lỗi mạng/không rõ sang l10n.
final class LoginFailure extends LoginState {
  const LoginFailure(this.message, {this.failure}) : incompleteResponse = false;

  /// Lỗi không rõ; UI map sang l10n `errorUnknown`.
  const LoginFailure.unknown()
    : message = '',
      failure = const UnknownFailure(),
      incompleteResponse = false;

  /// Response thiếu cả token lẫn session.
  const LoginFailure.incompleteResponse()
    : message = '',
      failure = null,
      incompleteResponse = true;

  final String message;
  final Failure? failure;
  final bool incompleteResponse;

  @override
  List<Object?> get props => [message, failure, incompleteResponse];
}

/// Đăng nhập OAuth thất bại; UI map [reason]/[callbackError] sang l10n.
final class LoginOAuthFailure extends LoginState {
  const LoginOAuthFailure(this.reason, {this.callbackError});

  final OAuthLoginFailureReason reason;

  /// Mã lỗi deep link (OAuthCallbackErrorCode) khi reason = callbackError.
  final String? callbackError;

  @override
  List<Object?> get props => [reason, callbackError];
}
