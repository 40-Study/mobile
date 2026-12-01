import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/bloc/auth_error_reason.dart';
import 'package:study/features/auth/bloc/security/security_state.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class SecurityCubit extends Cubit<SecurityState> {
  SecurityCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const SecurityInitial());

  final AuthRepository _authRepository;
  bool _changingPassword = false;

  Future<void> loadDevices() async {
    emit(const SecurityLoading());
    try {
      final results = await Future.wait([
        _authRepository.getDevices(),
        _authRepository.getLinkedAccounts(),
      ]);
      final devices = results[0] as List<DeviceModel>;
      final linkedAccounts = results[1] as List<LinkedAccountModel>;
      emit(SecurityLoaded(devices: devices, linkedAccounts: linkedAccounts));
    } catch (e) {
      emit(SecurityFailure(reason: _parseError(e)));
    }
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
    required DeviceInfoModel deviceInfo,
    bool revokeOthers = false,
  }) async {
    // Prevent duplicate request khi đang đổi mật khẩu
    if (_changingPassword) return;
    _changingPassword = true;
    final currentDevices = _getCurrentDevices();
    final currentLinkedAccounts = _getCurrentLinkedAccounts();
    emit(
      SecurityChangingPassword(
        devices: currentDevices,
        linkedAccounts: currentLinkedAccounts,
      ),
    );

    try {
      await _authRepository.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
        deviceInfo: deviceInfo,
        revokeOthers: revokeOthers,
      );
      // Màn đã pop khi request đang chờ → không emit sau close
      if (isClosed) return;
      emit(
        SecurityPasswordChanged(
          devices: currentDevices,
          linkedAccounts: currentLinkedAccounts,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        SecurityFailure(
          reason: _parseError(e),
          devices: currentDevices,
          linkedAccounts: currentLinkedAccounts,
        ),
      );
    } finally {
      _changingPassword = false;
    }
  }

  Future<void> unlinkAccount(String provider) async {
    final currentDevices = _getCurrentDevices();
    final currentLinkedAccounts = _getCurrentLinkedAccounts();
    emit(
      SecurityUnlinkingAccount(
        devices: currentDevices,
        linkedAccounts: currentLinkedAccounts,
        provider: provider,
      ),
    );

    try {
      await _authRepository.unlinkAccount(provider: provider);
      final updatedAccounts = currentLinkedAccounts
          .where((a) => a.provider != provider)
          .toList();
      emit(
        SecurityAccountUnlinked(
          devices: currentDevices,
          linkedAccounts: updatedAccounts,
          provider: provider,
        ),
      );
    } catch (e) {
      emit(
        SecurityFailure(
          reason: _parseError(e),
          devices: currentDevices,
          linkedAccounts: currentLinkedAccounts,
        ),
      );
    }
  }

  Future<void> logoutAllDevices() async {
    final currentDevices = _getCurrentDevices();
    final currentLinkedAccounts = _getCurrentLinkedAccounts();
    emit(
      SecurityLoggingOutAll(
        devices: currentDevices,
        linkedAccounts: currentLinkedAccounts,
      ),
    );

    try {
      await _authRepository.logoutAll();
      emit(const SecurityLoggedOutAll());
    } catch (e) {
      emit(
        SecurityFailure(
          reason: _parseError(e),
          devices: currentDevices,
          linkedAccounts: currentLinkedAccounts,
        ),
      );
    }
  }

  List<DeviceModel> _getCurrentDevices() {
    return switch (state) {
      SecurityLoaded(:final devices) => devices,
      SecurityChangingPassword(:final devices) => devices,
      SecurityPasswordChanged(:final devices) => devices,
      SecurityLoggingOutAll(:final devices) => devices,
      SecurityUnlinkingAccount(:final devices) => devices,
      SecurityAccountUnlinked(:final devices) => devices,
      SecurityFailure(:final devices) => devices,
      _ => [],
    };
  }

  List<LinkedAccountModel> _getCurrentLinkedAccounts() {
    return switch (state) {
      SecurityLoaded(:final linkedAccounts) => linkedAccounts,
      SecurityChangingPassword(:final linkedAccounts) => linkedAccounts,
      SecurityPasswordChanged(:final linkedAccounts) => linkedAccounts,
      SecurityLoggingOutAll(:final linkedAccounts) => linkedAccounts,
      SecurityUnlinkingAccount(:final linkedAccounts) => linkedAccounts,
      SecurityAccountUnlinked(:final linkedAccounts) => linkedAccounts,
      SecurityFailure(:final linkedAccounts) => linkedAccounts,
      _ => [],
    };
  }

  AuthErrorReason _parseError(dynamic error) {
    final message = error.toString();
    if (message.contains('401')) return AuthErrorReason.sessionExpired;
    if (message.contains('400')) return AuthErrorReason.wrongOldPassword;
    if (message.contains('network')) return AuthErrorReason.network;
    return AuthErrorReason.unknown;
  }
}
