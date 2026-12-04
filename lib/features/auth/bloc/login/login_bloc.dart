import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/data/device_info_helper.dart';
import 'package:study/features/auth/data/error_handler.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/data/oauth/oauth_login_exception.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({
    required AuthRepository authRepository,
    required DeviceInfoHelper deviceInfoHelper,
  }) : _authRepository = authRepository,
       _deviceInfoHelper = deviceInfoHelper,
       super(LoginInitial()) {
    on<LoginSubmitted>(_onSubmitted);
    on<LoginRoleSelected>(_onRoleSelected);
    on<LoginOAuthRequested>(_onOAuthRequested);
  }

  final AuthRepository _authRepository;
  final DeviceInfoHelper _deviceInfoHelper;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginInProgress());

    try {
      final deviceInfo = await _deviceInfoHelper.getDeviceInfo();
      final response = await _authRepository.login(
        email: event.email,
        password: event.password,
        deviceInfo: deviceInfo,
      );

      await _emitLoginResponse(response, emit);
    } on DioException catch (e) {
      emit(_dioFailure(e));
    } catch (_) {
      // Không lộ exception kỹ thuật; UI map sang l10n errorUnknown
      emit(const LoginFailure.unknown());
    }
  }

  Future<void> _onOAuthRequested(
    LoginOAuthRequested event,
    Emitter<LoginState> emit,
  ) async {
    // Đang đăng nhập (mật khẩu hoặc OAuth) → bỏ qua lượt bấm thêm
    if (state is LoginInProgress) return;
    emit(LoginInProgress());

    try {
      final deviceInfo = await _deviceInfoHelper.getDeviceInfo();
      final response = await _authRepository.loginWithOAuth(
        provider: event.provider,
        deviceInfo: deviceInfo,
      );
      await _emitLoginResponse(response, emit);
    } on OAuthLoginException catch (e) {
      switch (e.reason) {
        // Đóng trình duyệt = huỷ, không báo lỗi; trùng lượt cũng im lặng
        case OAuthLoginFailureReason.cancelled:
        case OAuthLoginFailureReason.inProgress:
          emit(LoginInitial());
        default:
          emit(LoginOAuthFailure(e.reason, callbackError: e.callbackError));
      }
    } on DioException catch (e) {
      emit(_dioFailure(e));
    } catch (_) {
      emit(const LoginFailure.unknown());
    }
  }

  // Phân nhánh LoginResponse dùng chung cho mật khẩu và OAuth
  Future<void> _emitLoginResponse(
    LoginResponse response,
    Emitter<LoginState> emit,
  ) async {
    // Theo API DOCS, login có 2 trường hợp:
    // 1. completed=true: login thành công với 1 role
    // 2. completed=false: cần chọn role (có session_token + roles[])

    if (response.completed && response.accessToken != null) {
      // Case 1: Login thành công (1 role)
      if (_isOrgRole(response.activeRole)) {
        await _logoutUnsupportedRole();
        emit(const LoginRoleUnsupported());
        return;
      }
      emit(
        LoginSuccess(
          AuthResponse(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken,
            user: response.user,
            activeRole: response.activeRole,
            entryContext: response.entryContext,
            currentDevice: response.currentDevice,
          ),
        ),
      );
    } else if (response.sessionToken != null) {
      // Case 2: Cần chọn role
      if (response.roles.isEmpty) {
        // Không có role nào - cần đăng ký role mới
        emit(
          LoginNeedsRoleRegistration(
            sessionToken: response.sessionToken!,
            user: response.user,
          ),
        );
      } else {
        // Có nhiều roles - cần chọn 1
        emit(
          LoginNeedsRoleSelection(
            sessionToken: response.sessionToken!,
            roles: response.roles,
            requiresOrgSelection: response.requiresOrgSelection,
          ),
        );
      }
    } else {
      emit(const LoginFailure.incompleteResponse());
    }
  }

  Future<void> _onRoleSelected(
    LoginRoleSelected event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginInProgress());

    try {
      final response = await _authRepository.selectRole(
        sessionToken: event.sessionToken,
        roleId: event.roleId,
        roleType: event.roleType,
        organizationId: event.organizationId,
      );
      if (_isOrgRole(response.activeRole)) {
        await _logoutUnsupportedRole();
        emit(const LoginRoleUnsupported());
        return;
      }
      emit(LoginSuccess(response));
    } on DioException catch (e) {
      emit(_dioFailure(e));
    } catch (_) {
      // Không lộ exception kỹ thuật; UI map sang l10n errorUnknown
      emit(const LoginFailure.unknown());
    }
  }

  // Giữ Failure để UI chọn câu l10n theo locale
  static LoginFailure _dioFailure(DioException e) {
    final failure = e.error;
    return LoginFailure(
      AuthErrorHandler.extractMessage(e),
      failure: failure is Failure ? failure : null,
    );
  }

  // Mobile chưa có shell cho org role (backend chặn org role trùng tên system role)
  static bool _isOrgRole(RoleModel? role) => role?.type == 'organization';

  // Revoke phiên server vừa cấp thay vì để session không dùng được trong storage
  Future<void> _logoutUnsupportedRole() async {
    try {
      await _authRepository.logout();
    } catch (_) {
      await _authRepository.clearSession();
    }
  }
}
