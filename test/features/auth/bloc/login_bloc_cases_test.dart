// T1 — LoginBloc: các nhánh đăng nhập học sinh (UT, mock AuthRepository).
import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/bloc/login/login_bloc.dart';
import 'package:study/features/auth/data/device_info_helper.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _AuthRepository extends Mock implements AuthRepository {}

class _DeviceInfo extends Mock implements DeviceInfoHelper {}

const _device = DeviceInfoModel(
  deviceId: 'd-1',
  deviceName: 'iPhone',
  os: 'ios',
  appVersion: '1.0.0',
);
const _studentRole = RoleModel(id: 'r-st', name: 'STUDENT', type: 'system');
const _user = UserModel(id: 'u-1', email: 'student1@demo.com');

void main() {
  setUpAll(() => registerFallbackValue(_device));

  group('LoginBloc', () {
    late _AuthRepository repo;
    late _DeviceInfo device;

    setUp(() {
      repo = _AuthRepository();
      device = _DeviceInfo();
      when(() => device.getDeviceInfo()).thenAnswer((_) async => _device);
    });

    LoginBloc build() =>
        LoginBloc(authRepository: repo, deviceInfoHelper: device);

    void stubLogin(Future<LoginResponse> Function() answer) => when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
        deviceInfo: any(named: 'deviceInfo'),
      ),
    ).thenAnswer((_) => answer());

    blocTest<LoginBloc, LoginState>(
      'should emit success with tokens and student role when completed',
      build: () {
        stubLogin(
          () async => const LoginResponse(
            completed: true,
            accessToken: 'at',
            refreshToken: 'rt',
            user: _user,
            activeRole: _studentRole,
          ),
        );
        return build();
      },
      act: (b) => b.add(
        const LoginSubmitted(
          email: 'student1@demo.com',
          password: 'Secret123!',
        ),
      ),
      expect: () => [
        isA<LoginInProgress>(),
        isA<LoginSuccess>()
            .having((s) => s.response.user, 'user', _user)
            .having((s) => s.response.activeRole, 'role', _studentRole),
      ],
      verify: (_) => verify(
        () => repo.login(
          email: 'student1@demo.com',
          password: 'Secret123!',
          deviceInfo: _device,
        ),
      ).called(1),
    );

    blocTest<LoginBloc, LoginState>(
      'should ask to pick a role when account has several roles',
      build: () {
        stubLogin(
          () async => const LoginResponse(
            sessionToken: 'sess',
            roles: [
              _studentRole,
              RoleModel(id: 'r-p', name: 'PARENT', type: 'system'),
            ],
          ),
        );
        return build();
      },
      act: (b) => b.add(
        const LoginSubmitted(email: 'a@demo.com', password: 'x1234567'),
      ),
      expect: () => [
        isA<LoginInProgress>(),
        isA<LoginNeedsRoleSelection>()
            .having((s) => s.sessionToken, 'session', 'sess')
            .having((s) => s.roles, 'roles', hasLength(2)),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'should ask to register a role when account has none',
      build: () {
        stubLogin(
          () async => const LoginResponse(sessionToken: 'sess', user: _user),
        );
        return build();
      },
      act: (b) => b.add(
        const LoginSubmitted(email: 'a@demo.com', password: 'x1234567'),
      ),
      expect: () => [
        isA<LoginInProgress>(),
        const LoginNeedsRoleRegistration(sessionToken: 'sess', user: _user),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'should fail when completed response has no access token nor session',
      build: () {
        stubLogin(() async => const LoginResponse(completed: true));
        return build();
      },
      act: (b) => b.add(
        const LoginSubmitted(email: 'a@demo.com', password: 'x1234567'),
      ),
      expect: () => [isA<LoginInProgress>(), isA<LoginFailure>()],
    );

    blocTest<LoginBloc, LoginState>(
      'should show backend error for wrong password (401)',
      build: () {
        final options = RequestOptions(path: '/api/auth/login');
        stubLogin(
          () async => throw DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            error: const UnauthorizedFailure('Email hoặc mật khẩu không đúng'),
          ),
        );
        return build();
      },
      act: (b) => b.add(
        const LoginSubmitted(email: 'a@demo.com', password: 'wrong123'),
      ),
      expect: () => [
        isA<LoginInProgress>(),
        const LoginFailure(
          'Email hoặc mật khẩu không đúng',
          failure: UnauthorizedFailure('Email hoặc mật khẩu không đúng'),
        ),
      ],
    );

    test(
      'should not leak raw exception text when response is malformed',
      () async {
        stubLogin(() async => throw TypeError());
        final bloc = build()
          ..add(
            const LoginSubmitted(email: 'a@demo.com', password: 'x1234567'),
          );
        final failure = await bloc.stream.firstWhere((s) => s is LoginFailure);
        expect((failure as LoginFailure).message, isNot(contains('TypeError')));
        expect(failure.failure, isA<UnknownFailure>());
        await bloc.close();
      },
    );

    blocTest<LoginBloc, LoginState>(
      'should emit success after picking STUDENT role',
      build: () {
        when(
          () => repo.selectRole(
            sessionToken: 'sess',
            roleId: 'r-st',
            roleType: 'system',
          ),
        ).thenAnswer(
          (_) async => const AuthResponse(
            accessToken: 'at',
            refreshToken: 'rt',
            user: _user,
            activeRole: _studentRole,
          ),
        );
        return build();
      },
      act: (b) => b.add(
        const LoginRoleSelected(
          sessionToken: 'sess',
          roleId: 'r-st',
          roleType: 'system',
        ),
      ),
      expect: () => [isA<LoginInProgress>(), isA<LoginSuccess>()],
      verify: (_) => verifyNever(() => repo.logout()),
    );

    blocTest<LoginBloc, LoginState>(
      'should show message when session token expired during role pick',
      build: () {
        when(
          () => repo.selectRole(
            sessionToken: any(named: 'sessionToken'),
            roleId: any(named: 'roleId'),
            roleType: any(named: 'roleType'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/api/auth/select-role'),
            error: const ServerFailure(
              message: 'Phiên chọn vai trò đã hết hạn',
              statusCode: 401,
            ),
          ),
        );
        return build();
      },
      act: (b) => b.add(
        const LoginRoleSelected(
          sessionToken: 'old',
          roleId: 'r-st',
          roleType: 'system',
        ),
      ),
      expect: () => [
        isA<LoginInProgress>(),
        const LoginFailure(
          'Phiên chọn vai trò đã hết hạn',
          failure: ServerFailure(
            message: 'Phiên chọn vai trò đã hết hạn',
            statusCode: 401,
          ),
        ),
      ],
    );
  });
}
