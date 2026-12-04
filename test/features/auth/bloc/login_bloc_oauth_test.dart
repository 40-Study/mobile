// OAuth mobile — LoginBloc xử lý LoginOAuthRequested.
import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/auth/bloc/login/login_bloc.dart';
import 'package:study/features/auth/data/device_info_helper.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/data/oauth/oauth_login_exception.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _AuthRepository extends Mock implements AuthRepository {}

class _DeviceInfoHelper extends Mock implements DeviceInfoHelper {}

const _device = DeviceInfoModel(
  deviceId: '0190f0a1-0000-4000-8000-000000000001',
  deviceName: 'Android Device',
  os: 'android',
);

void main() {
  setUpAll(() => registerFallbackValue(_device));

  late _AuthRepository repo;
  late _DeviceInfoHelper deviceInfo;

  LoginBloc build() =>
      LoginBloc(authRepository: repo, deviceInfoHelper: deviceInfo);

  void stubOAuth(Future<LoginResponse> Function() answer) {
    when(
      () => repo.loginWithOAuth(
        provider: any(named: 'provider'),
        deviceInfo: any(named: 'deviceInfo'),
      ),
    ).thenAnswer((_) => answer());
  }

  setUp(() {
    repo = _AuthRepository();
    deviceInfo = _DeviceInfoHelper();
    when(() => deviceInfo.getDeviceInfo()).thenAnswer((_) async => _device);
  });

  blocTest<LoginBloc, LoginState>(
    'completed → LoginSuccess',
    build: () {
      stubOAuth(
        () async => const LoginResponse(
          completed: true,
          accessToken: 'at',
          refreshToken: 'rt',
          activeRole: RoleModel(id: 'r', name: 'STUDENT', type: 'system'),
        ),
      );
      return build();
    },
    act: (b) => b.add(const LoginOAuthRequested('google')),
    expect: () => [isA<LoginInProgress>(), isA<LoginSuccess>()],
    verify: (_) => verify(
      () => repo.loginWithOAuth(provider: 'google', deviceInfo: _device),
    ).called(1),
  );

  blocTest<LoginBloc, LoginState>(
    'multi-role → LoginNeedsRoleSelection',
    build: () {
      stubOAuth(
        () async => const LoginResponse(
          sessionToken: 's',
          roles: [RoleModel(id: 'r', name: 'STUDENT')],
        ),
      );
      return build();
    },
    act: (b) => b.add(const LoginOAuthRequested('facebook')),
    expect: () => [isA<LoginInProgress>(), isA<LoginNeedsRoleSelection>()],
  );

  blocTest<LoginBloc, LoginState>(
    'new user → LoginNeedsRoleRegistration',
    build: () {
      stubOAuth(() async => const LoginResponse(sessionToken: 's'));
      return build();
    },
    act: (b) => b.add(const LoginOAuthRequested('github')),
    expect: () => [
      isA<LoginInProgress>(),
      const LoginNeedsRoleRegistration(sessionToken: 's'),
    ],
  );

  blocTest<LoginBloc, LoginState>(
    'browser closed → back to initial without failure',
    build: () {
      stubOAuth(
        () async =>
            throw const OAuthLoginException(OAuthLoginFailureReason.cancelled),
      );
      return build();
    },
    act: (b) => b.add(const LoginOAuthRequested('google')),
    expect: () => [isA<LoginInProgress>(), isA<LoginInitial>()],
  );

  blocTest<LoginBloc, LoginState>(
    'callback error → LoginOAuthFailure with code',
    build: () {
      stubOAuth(
        () async => throw const OAuthLoginException(
          OAuthLoginFailureReason.callbackError,
          callbackError: 'account_disabled',
        ),
      );
      return build();
    },
    act: (b) => b.add(const LoginOAuthRequested('google')),
    expect: () => [
      isA<LoginInProgress>(),
      const LoginOAuthFailure(
        OAuthLoginFailureReason.callbackError,
        callbackError: 'account_disabled',
      ),
    ],
  );

  blocTest<LoginBloc, LoginState>(
    'invalid grant → LoginOAuthFailure',
    build: () {
      stubOAuth(
        () async => throw const OAuthLoginException(
          OAuthLoginFailureReason.invalidGrant,
        ),
      );
      return build();
    },
    act: (b) => b.add(const LoginOAuthRequested('google')),
    expect: () => [
      isA<LoginInProgress>(),
      const LoginOAuthFailure(OAuthLoginFailureReason.invalidGrant),
    ],
  );

  final pending = Completer<LoginResponse>();
  blocTest<LoginBloc, LoginState>(
    'ignores second tap while OAuth in progress',
    build: () {
      stubOAuth(() => pending.future);
      return build();
    },
    act: (b) async {
      b
        ..add(const LoginOAuthRequested('google'))
        ..add(const LoginOAuthRequested('facebook'));
      await Future<void>.delayed(Duration.zero);
      pending.complete(const LoginResponse(sessionToken: 's'));
    },
    expect: () => [isA<LoginInProgress>(), isA<LoginNeedsRoleRegistration>()],
    verify: (_) => verify(
      () => repo.loginWithOAuth(
        provider: any(named: 'provider'),
        deviceInfo: any(named: 'deviceInfo'),
      ),
    ).called(1),
  );
}
