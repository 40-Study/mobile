import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/account/bloc/delete_account/delete_account_state.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

/// DELETE /api/auth/me: xác nhận bằng mật khẩu, hoặc OTP email với tài khoản
/// Google/Facebook chưa có mật khẩu (POST /api/auth/me/delete-otp).
class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const DeleteAccountState());

  final AuthRepository _authRepository;

  static final _otpPattern = RegExp(r'^\d{6}$');

  // Password/OTP chỉ đi qua tham số, không nằm trong state (talker log state)
  Future<void> submit(String password) async {
    if (state.isSubmitting || password.isEmpty) return;
    await _delete(() => _authRepository.deleteAccount(password: password));
  }

  /// Gửi OTP 6 số đã nhận qua email
  Future<void> submitOtp(String otp) async {
    if (state.isSubmitting || !_otpPattern.hasMatch(otp)) return;
    await _delete(() => _authRepository.deleteAccount(otp: otp));
  }

  /// Xin mã xoá tài khoản (backend giới hạn 3 lần/10 phút)
  Future<void> requestOtp() async {
    if (state.isSendingOtp || state.isSubmitting) return;
    emit(
      state.copyWith(
        status: DeleteAccountStatus.initial,
        clearError: true,
        otpStatus: DeleteOtpStatus.sending,
      ),
    );
    try {
      final seconds = await _authRepository.requestDeleteAccountOtp();
      if (isClosed) return;
      emit(
        state.copyWith(
          otpStatus: DeleteOtpStatus.sent,
          otpExpiresInSeconds: seconds,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      final error = mapDeleteAccountError(e, requestingOtp: true);
      emit(
        state.copyWith(
          status: DeleteAccountStatus.failure,
          error: error,
          // Mã cũ (nếu có) vẫn dùng được khi chỉ bị giới hạn gửi lại
          otpStatus: state.otpExpiresInSeconds == null
              ? DeleteOtpStatus.idle
              : DeleteOtpStatus.sent,
          method: _methodFor(error),
        ),
      );
    }
  }

  Future<void> _delete(Future<void> Function() call) async {
    emit(
      state.copyWith(status: DeleteAccountStatus.submitting, clearError: true),
    );
    try {
      await call();
      if (isClosed) return;
      emit(state.copyWith(status: DeleteAccountStatus.success));
    } catch (e) {
      if (isClosed) return;
      final error = mapDeleteAccountError(e);
      emit(
        state.copyWith(
          status: DeleteAccountStatus.failure,
          error: error,
          method: _methodFor(error),
        ),
      );
    }
  }

  // Server báo sai cách xác minh (cache has_password lệch) → đổi ô nhập
  static DeleteAccountMethod? _methodFor(DeleteAccountError error) =>
      switch (error) {
        DeleteAccountError.hasPassword ||
        DeleteAccountError.passwordRequired => DeleteAccountMethod.password,
        DeleteAccountError.otpRequired => DeleteAccountMethod.otp,
        _ => null,
      };

  /// Gõ lại mật khẩu/OTP → xoá lỗi dưới ô
  void clearError() {
    if (state.status == DeleteAccountStatus.failure) {
      emit(
        state.copyWith(status: DeleteAccountStatus.initial, clearError: true),
      );
    }
  }
}

/// Map lỗi theo `code` backend (auth_service_account.go).
DeleteAccountError mapDeleteAccountError(
  Object error, {
  bool requestingOtp = false,
}) {
  final failure = switch (error) {
    DioException(error: final Failure f) => f,
    DioException() => DioErrorMapper.map(error),
    Failure() => error,
    _ => null,
  };
  return switch (failure) {
    ServerFailure(code: 'ERR_INVALID_PASSWORD') =>
      DeleteAccountError.wrongPassword,
    ServerFailure(code: 'ERR_PASSWORD_REQUIRED') =>
      DeleteAccountError.passwordRequired,
    ServerFailure(code: 'ERR_OTP_REQUIRED') => DeleteAccountError.otpRequired,
    ServerFailure(code: 'ERR_INVALID_OTP') => DeleteAccountError.invalidOtp,
    ServerFailure(code: 'ERR_OTP_EXPIRED') => DeleteAccountError.otpExpired,
    ServerFailure(code: 'ERR_OTP_TOO_MANY_ATTEMPTS') =>
      DeleteAccountError.otpTooManyAttempts,
    ServerFailure(code: 'ERR_OTP_UNAVAILABLE') =>
      DeleteAccountError.otpUnavailable,
    ServerFailure(code: 'ERR_HAS_PASSWORD') => DeleteAccountError.hasPassword,
    ServerFailure(code: 'ERR_ACCOUNT_HAS_BALANCE') =>
      DeleteAccountError.hasBalance,
    // 429 không mã riêng: rate limit 3 lần/10 phút của delete-otp
    ServerFailure(statusCode: 429) when requestingOtp =>
      DeleteAccountError.otpRateLimited,
    NetworkFailure() => DeleteAccountError.network,
    UnauthorizedFailure() => DeleteAccountError.sessionExpired,
    _ => DeleteAccountError.unknown,
  };
}
