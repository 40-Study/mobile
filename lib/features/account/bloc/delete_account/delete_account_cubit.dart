import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/account/bloc/delete_account/delete_account_state.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

/// DELETE /api/auth/me: xác nhận mật khẩu rồi vô hiệu hoá tài khoản.
class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const DeleteAccountState());

  final AuthRepository _authRepository;

  // Password chỉ đi qua tham số, không nằm trong state (talker log state)
  Future<void> submit(String password) async {
    if (state.isSubmitting || password.isEmpty) return;
    emit(const DeleteAccountState(status: DeleteAccountStatus.submitting));
    try {
      await _authRepository.deleteAccount(password: password);
      if (isClosed) return;
      emit(const DeleteAccountState(status: DeleteAccountStatus.success));
    } catch (e) {
      if (isClosed) return;
      emit(
        DeleteAccountState(
          status: DeleteAccountStatus.failure,
          error: mapDeleteAccountError(e),
        ),
      );
    }
  }

  /// Gõ lại mật khẩu → xoá lỗi dưới ô
  void clearError() {
    if (state.status == DeleteAccountStatus.failure) {
      emit(const DeleteAccountState());
    }
  }
}

/// Map lỗi theo `code` backend (auth_service_account.go).
DeleteAccountError mapDeleteAccountError(Object error) {
  final failure = switch (error) {
    DioException(error: final Failure f) => f,
    DioException() => DioErrorMapper.map(error),
    Failure() => error,
    _ => null,
  };
  return switch (failure) {
    ServerFailure(code: 'ERR_INVALID_PASSWORD') =>
      DeleteAccountError.wrongPassword,
    ServerFailure(code: 'ERR_ACCOUNT_HAS_BALANCE') =>
      DeleteAccountError.hasBalance,
    NetworkFailure() => DeleteAccountError.network,
    UnauthorizedFailure() => DeleteAccountError.sessionExpired,
    _ => DeleteAccountError.unknown,
  };
}
