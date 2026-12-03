import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/account/bloc/delete_account/delete_account_cubit.dart';
import 'package:study/features/account/bloc/delete_account/delete_account_state.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

DioException _dioError(int status, Map<String, dynamic> body) {
  final options = RequestOptions(path: '/api/auth/me', method: 'DELETE');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

void main() {
  group('DeleteAccountCubit', () {
    late _MockAuthRepository repo;

    setUp(() => repo = _MockAuthRepository());

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'submit should emit success after DELETE /auth/me',
      setUp: () => when(
        () => repo.deleteAccount(password: 'secret'),
      ).thenAnswer((_) async {}),
      build: () => DeleteAccountCubit(authRepository: repo),
      act: (c) => c.submit('secret'),
      expect: () => const [
        DeleteAccountState(status: DeleteAccountStatus.submitting),
        DeleteAccountState(status: DeleteAccountStatus.success),
      ],
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'submit should map ERR_INVALID_PASSWORD to wrongPassword',
      setUp: () => when(() => repo.deleteAccount(password: 'bad')).thenThrow(
        _dioError(400, {
          'code': 'ERR_INVALID_PASSWORD',
          'message': 'invalid password',
        }),
      ),
      build: () => DeleteAccountCubit(authRepository: repo),
      act: (c) => c.submit('bad'),
      skip: 1,
      expect: () => const [
        DeleteAccountState(
          status: DeleteAccountStatus.failure,
          error: DeleteAccountError.wrongPassword,
        ),
      ],
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'submit should map ERR_ACCOUNT_HAS_BALANCE to hasBalance',
      setUp: () => when(() => repo.deleteAccount(password: 'p')).thenThrow(
        _dioError(409, {'code': 'ERR_ACCOUNT_HAS_BALANCE', 'message': 'x'}),
      ),
      build: () => DeleteAccountCubit(authRepository: repo),
      act: (c) => c.submit('p'),
      skip: 1,
      expect: () => const [
        DeleteAccountState(
          status: DeleteAccountStatus.failure,
          error: DeleteAccountError.hasBalance,
        ),
      ],
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'submit should ignore empty password',
      build: () => DeleteAccountCubit(authRepository: repo),
      act: (c) => c.submit(''),
      expect: () => const <DeleteAccountState>[],
    );
  });
}
