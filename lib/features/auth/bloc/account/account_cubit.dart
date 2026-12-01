import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/bloc/account/account_state.dart';
import 'package:study/features/auth/bloc/auth_error_reason.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class AccountCubit extends Cubit<AccountState> {
  AccountCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const AccountInitial());

  final AuthRepository _authRepository;
  int _loadToken = 0;

  Future<void> loadAccount() async {
    // Token để bỏ response cũ khi đã có lần load mới hơn
    final token = ++_loadToken;
    emit(const AccountLoading());
    try {
      final user = await _authRepository.getMe();
      if (isClosed || token != _loadToken) return;
      emit(AccountLoaded(user: user));
    } catch (e) {
      if (isClosed || token != _loadToken) return;
      emit(AccountFailure(reason: _parseError(e)));
    }
  }

  Future<void> updateAccount({
    String? fullName,
    String? phone,
    String? dateOfBirth,
  }) async {
    final currentUser = switch (state) {
      AccountLoaded(:final user) => user,
      AccountUpdateSuccess(:final user) => user,
      AccountFailure(:final user) => user,
      _ => null,
    };

    if (currentUser == null) return;

    emit(AccountUpdating(user: currentUser));
    try {
      final updatedUser = await _authRepository.updateMe(
        fullName: fullName,
        phone: phone,
        dateOfBirth: dateOfBirth,
      );
      emit(AccountUpdateSuccess(user: updatedUser));
    } catch (e) {
      emit(AccountFailure(reason: _parseError(e), user: currentUser));
    }
  }

  Future<void> updateAvatar(String filePath) async {
    final currentUser = switch (state) {
      AccountLoaded(:final user) => user,
      AccountUpdateSuccess(:final user) => user,
      AccountFailure(:final user) => user,
      _ => null,
    };

    if (currentUser == null) return;

    emit(AccountUpdating(user: currentUser));
    try {
      final avatarUrl = await _authRepository.uploadFile(filePath);
      if (avatarUrl.isEmpty) throw Exception('Upload failed');
      final updatedUser = await _authRepository.updateMe(avatarUrl: avatarUrl);
      emit(AccountUpdateSuccess(user: updatedUser));
    } catch (e) {
      emit(AccountFailure(reason: _parseError(e), user: currentUser));
    }
  }

  AuthErrorReason _parseError(dynamic error) {
    final message = error.toString();
    if (message.contains('401')) return AuthErrorReason.sessionExpired;
    if (message.contains('network')) return AuthErrorReason.network;
    return AuthErrorReason.unknown;
  }
}
