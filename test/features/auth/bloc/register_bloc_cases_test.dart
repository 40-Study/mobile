// T1 — RegisterBloc: đăng ký + OTP (UT, mock AuthRepository).
import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/bloc/register/register_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _AuthRepository extends Mock implements AuthRepository {}

DioException _http(int status, Object? body) {
  final options = RequestOptions(path: '/api/auth/register/request');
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
  group('RegisterBloc', () {
    late _AuthRepository repo;

    setUp(() {
      repo = _AuthRepository();
    });

    void stubRequest(Future<void> Function() answer) => when(
      () => repo.registerRequest(
        email: any(named: 'email'),
        password: any(named: 'password'),
        confirmPassword: any(named: 'confirmPassword'),
        userName: any(named: 'userName'),
        fullName: any(named: 'fullName'),
      ),
    ).thenAnswer((_) => answer());

    blocTest<RegisterBloc, RegisterState>(
      'should forward every form field and emit OTP sent',
      build: () {
        stubRequest(() async {});
        return RegisterBloc(authRepository: repo);
      },
      act: (b) => b.add(
        const RegisterSubmitted(
          email: 'hs.moi@demo.com',
          password: 'Abcd1234!',
          confirmPassword: 'Abcd1234!',
          userName: 'hocsinh_moi',
          fullName: 'Nguyễn Thị Ánh 🌟',
        ),
      ),
      expect: () => [isA<RegisterInProgress>(), isA<RegisterOTPSent>()],
      verify: (_) => verify(
        () => repo.registerRequest(
          email: 'hs.moi@demo.com',
          password: 'Abcd1234!',
          confirmPassword: 'Abcd1234!',
          userName: 'hocsinh_moi',
          fullName: 'Nguyễn Thị Ánh 🌟',
        ),
      ).called(1),
    );

    blocTest<RegisterBloc, RegisterState>(
      'should show backend error when email already exists (409)',
      build: () {
        stubRequest(
          () async => throw _http(409, {
            'code': 'EMAIL_EXISTS',
            'error': 'Email đã được sử dụng',
          }),
        );
        return RegisterBloc(authRepository: repo);
      },
      act: (b) => b.add(
        const RegisterSubmitted(
          email: 'student1@demo.com',
          password: 'Abcd1234!',
          confirmPassword: 'Abcd1234!',
          userName: 'student1',
        ),
      ),
      expect: () => [
        isA<RegisterInProgress>(),
        const RegisterFailure('Email đã được sử dụng'),
      ],
    );

    blocTest<RegisterBloc, RegisterState>(
      'should show first validation error when backend returns 422 errors[]',
      build: () {
        stubRequest(
          () async => throw _http(422, {
            'message': 'Validation failed',
            'errors': [
              {'field': 'password', 'error': 'Mật khẩu chưa đủ mạnh'},
              {'field': 'user_name', 'error': 'Tên đăng nhập không hợp lệ'},
            ],
          }),
        );
        return RegisterBloc(authRepository: repo);
      },
      act: (b) => b.add(
        const RegisterSubmitted(
          email: 'a@demo.com',
          password: 'abcdefgh',
          confirmPassword: 'abcdefgh',
          userName: 'abc',
        ),
      ),
      expect: () => [
        isA<RegisterInProgress>(),
        const RegisterFailure('Mật khẩu chưa đủ mạnh'),
      ],
    );

    blocTest<RegisterBloc, RegisterState>(
      'should keep network failure message mapped by interceptor',
      build: () {
        stubRequest(
          () async => throw DioException(
            requestOptions: RequestOptions(path: '/x'),
            type: DioExceptionType.connectionError,
            error: const NetworkFailure('Không thể kết nối đến server'),
          ),
        );
        return RegisterBloc(authRepository: repo);
      },
      act: (b) => b.add(
        const RegisterSubmitted(
          email: 'a@demo.com',
          password: 'Abcd1234!',
          confirmPassword: 'Abcd1234!',
          userName: 'abc',
        ),
      ),
      expect: () => [
        isA<RegisterInProgress>(),
        const RegisterFailure('Không thể kết nối đến server'),
      ],
    );

    blocTest<RegisterBloc, RegisterState>(
      'should emit success after server verifies OTP',
      build: () {
        when(
          () => repo.registerVerify(email: 'a@demo.com', otp: '123456'),
        ).thenAnswer(
          (_) async => const RegisterResponse(
            id: 'u-new',
            email: 'a@demo.com',
            userName: 'abc',
          ),
        );
        return RegisterBloc(authRepository: repo);
      },
      act: (b) =>
          b.add(const RegisterOTPSubmitted(email: 'a@demo.com', otp: '123456')),
      expect: () => [isA<RegisterInProgress>(), isA<RegisterSuccess>()],
    );

    blocTest<RegisterBloc, RegisterState>(
      'should show backend message when OTP is wrong or expired (400)',
      build: () {
        when(
          () => repo.registerVerify(email: 'a@demo.com', otp: '000000'),
        ).thenThrow(
          _http(400, {
            'code': 'INVALID_OTP',
            'message': 'Mã OTP không đúng hoặc đã hết hạn',
          }),
        );
        return RegisterBloc(authRepository: repo);
      },
      act: (b) =>
          b.add(const RegisterOTPSubmitted(email: 'a@demo.com', otp: '000000')),
      expect: () => [
        isA<RegisterInProgress>(),
        const RegisterFailure('Mã OTP không đúng hoặc đã hết hạn'),
      ],
    );

    blocTest<RegisterBloc, RegisterState>(
      'should request a new OTP with the same form data on resend',
      build: () {
        stubRequest(() async {});
        return RegisterBloc(authRepository: repo);
      },
      act: (b) => b.add(
        const RegisterOTPResent(
          email: 'a@demo.com',
          password: 'Abcd1234!',
          confirmPassword: 'Abcd1234!',
          userName: 'abc',
        ),
      ),
      expect: () => [isA<RegisterInProgress>(), isA<RegisterOTPSent>()],
      verify: (_) => verify(
        () => repo.registerRequest(
          email: 'a@demo.com',
          password: 'Abcd1234!',
          confirmPassword: 'Abcd1234!',
          userName: 'abc',
          fullName: null,
        ),
      ).called(1),
    );

    blocTest<RegisterBloc, RegisterState>(
      'should surface rate limit (429) message on resend',
      build: () {
        stubRequest(
          () async => throw _http(429, {
            'code': 'RATE_LIMITED',
            'message': 'Bạn đã yêu cầu quá nhiều lần',
          }),
        );
        return RegisterBloc(authRepository: repo);
      },
      act: (b) => b.add(
        const RegisterOTPResent(
          email: 'a@demo.com',
          password: 'Abcd1234!',
          confirmPassword: 'Abcd1234!',
          userName: 'abc',
        ),
      ),
      expect: () => [
        isA<RegisterInProgress>(),
        const RegisterFailure('Bạn đã yêu cầu quá nhiều lần'),
      ],
    );
  });
}
