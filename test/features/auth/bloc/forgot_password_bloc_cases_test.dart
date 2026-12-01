// T1 — ForgotPasswordBloc: quên/đặt lại mật khẩu (UT, mock AuthRepository).
import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _AuthRepository extends Mock implements AuthRepository {}

DioException _http(int status, Object? body) {
  final options = RequestOptions(path: '/api/auth/reset-password');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: status,
      data: body,
    ),
  );
}

void main() {
  group('ForgotPasswordBloc', () {
    late _AuthRepository repo;

    setUp(() => repo = _AuthRepository());

    void stubReset(Object error) => when(
      () => repo.resetPassword(
        email: any(named: 'email'),
        otp: any(named: 'otp'),
        newPassword: any(named: 'newPassword'),
        confirmPassword: any(named: 'confirmPassword'),
      ),
    ).thenThrow(error);

    blocTest<ForgotPasswordBloc, ForgotPasswordState>(
      'should send reset request and emit OTP sent',
      build: () {
        when(
          () => repo.resetPasswordRequest(email: 'student1@demo.com'),
        ).thenAnswer((_) async {});
        return ForgotPasswordBloc(authRepository: repo);
      },
      act: (b) =>
          b.add(const ForgotPasswordSubmitted(email: 'student1@demo.com')),
      expect: () => [
        isA<ForgotPasswordInProgress>(),
        isA<ForgotPasswordOTPSent>(),
      ],
      verify: (_) => verify(
        () => repo.resetPasswordRequest(email: 'student1@demo.com'),
      ).called(1),
    );

    blocTest<ForgotPasswordBloc, ForgotPasswordState>(
      'should show backend message when email is unknown (404)',
      build: () {
        when(() => repo.resetPasswordRequest(email: 'none@demo.com')).thenThrow(
          _http(404, {
            'code': 'USER_NOT_FOUND',
            'message': 'Không tìm thấy tài khoản',
          }),
        );
        return ForgotPasswordBloc(authRepository: repo);
      },
      act: (b) => b.add(const ForgotPasswordSubmitted(email: 'none@demo.com')),
      expect: () => [
        isA<ForgotPasswordInProgress>(),
        const ForgotPasswordFailure('Không tìm thấy tài khoản'),
      ],
    );

    blocTest<ForgotPasswordBloc, ForgotPasswordState>(
      'should keep email and otp locally on verify without calling server',
      build: () => ForgotPasswordBloc(authRepository: repo),
      act: (b) => b.add(
        const ForgotPasswordOTPVerified(email: 'a@demo.com', otp: '123456'),
      ),
      expect: () => [
        isA<ForgotPasswordInProgress>(),
        const ForgotPasswordOTPVerifiedState(email: 'a@demo.com', otp: '123456'),
      ],
      verify: (_) => verifyZeroInteractions(repo),
    );

    blocTest<ForgotPasswordBloc, ForgotPasswordState>(
      'should reset password with otp and both password fields',
      build: () {
        when(
          () => repo.resetPassword(
            email: 'a@demo.com',
            otp: '123456',
            newPassword: 'NewPass123!',
            confirmPassword: 'NewPass123!',
          ),
        ).thenAnswer((_) async {});
        return ForgotPasswordBloc(authRepository: repo);
      },
      act: (b) => b.add(
        const ForgotPasswordResetSubmitted(
          email: 'a@demo.com',
          otp: '123456',
          newPassword: 'NewPass123!',
          confirmPassword: 'NewPass123!',
        ),
      ),
      expect: () => [
        isA<ForgotPasswordInProgress>(),
        isA<ForgotPasswordSuccess>(),
      ],
    );

    blocTest<ForgotPasswordBloc, ForgotPasswordState>(
      'should show weak password validation error from server (422)',
      build: () {
        stubReset(
          _http(422, {
            'message': 'Validation failed',
            'errors': [
              {'field': 'new_password', 'message': 'Mật khẩu chưa đủ mạnh'},
            ],
          }),
        );
        return ForgotPasswordBloc(authRepository: repo);
      },
      act: (b) => b.add(
        const ForgotPasswordResetSubmitted(
          email: 'a@demo.com',
          otp: '123456',
          newPassword: 'abcdefgh',
          confirmPassword: 'abcdefgh',
        ),
      ),
      expect: () => [
        isA<ForgotPasswordInProgress>(),
        const ForgotPasswordFailure('Mật khẩu chưa đủ mạnh'),
      ],
    );

    blocTest<ForgotPasswordBloc, ForgotPasswordState>(
      'should fail on reset when otp is wrong (400)',
      build: () {
        stubReset(
          _http(400, {'code': 'INVALID_OTP', 'error': 'Mã OTP không đúng'}),
        );
        return ForgotPasswordBloc(authRepository: repo);
      },
      act: (b) => b.add(
        const ForgotPasswordResetSubmitted(
          email: 'a@demo.com',
          otp: '999999',
          newPassword: 'NewPass123!',
          confirmPassword: 'NewPass123!',
        ),
      ),
      expect: () => [
        isA<ForgotPasswordInProgress>(),
        const ForgotPasswordFailure('Mã OTP không đúng'),
      ],
    );

    blocTest<ForgotPasswordBloc, ForgotPasswordState>(
      'should resend OTP and surface timeout failure',
      build: () {
        when(() => repo.resetPasswordRequest(email: 'a@demo.com')).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/x'),
            type: DioExceptionType.receiveTimeout,
            error: const NetworkFailure.timeout(
              'Kết nối quá chậm, vui lòng thử lại',
            ),
          ),
        );
        return ForgotPasswordBloc(authRepository: repo);
      },
      act: (b) => b.add(const ForgotPasswordOTPResent(email: 'a@demo.com')),
      expect: () => [
        isA<ForgotPasswordInProgress>(),
        const ForgotPasswordFailure('Kết nối quá chậm, vui lòng thử lại'),
      ],
    );
  });
}
