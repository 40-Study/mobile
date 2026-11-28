import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/auth/bloc/login/login_bloc.dart';
import 'package:study/features/auth/data/device_info_helper.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _AuthRepository extends Mock implements AuthRepository {}

class _DeviceInfoHelper extends Mock implements DeviceInfoHelper {}

// Shape theo dto.UnifiedRoleDto Go của POST /auth/select-role
const _orgRole = RoleModel(
  id: 'role-accountant',
  name: 'ACCOUNTANT',
  type: 'organization',
  organizationId: 'org-b',
  organizationName: 'Trường B',
);

const _orgResponse = AuthResponse(
  accessToken: 'at',
  refreshToken: 'rt',
  user: UserModel(id: 'u1'),
  activeRole: _orgRole,
  activeProfile: ProfileModel(
    id: 'role-accountant',
    type: 'organization',
    roleName: 'ACCOUNTANT',
    organizationId: 'org-b',
  ),
);

const _studentResponse = AuthResponse(
  accessToken: 'at',
  refreshToken: 'rt',
  user: UserModel(id: 'u1'),
  activeRole: RoleModel(id: 'usr-1', name: 'STUDENT', type: 'system'),
  activeProfile: ProfileModel(id: 'usr-1', roleName: 'STUDENT'),
);

void main() {
  group('LoginBloc', () {
    late _AuthRepository repo;
    late _DeviceInfoHelper deviceInfo;

    LoginBloc build() =>
        LoginBloc(authRepository: repo, deviceInfoHelper: deviceInfo);

    void stubSelect(AuthResponse response) {
      when(
        () => repo.selectRole(
          sessionToken: any(named: 'sessionToken'),
          roleId: any(named: 'roleId'),
          roleType: any(named: 'roleType'),
          organizationId: any(named: 'organizationId'),
        ),
      ).thenAnswer((_) async => response);
    }

    const orgSelected = LoginRoleSelected(
      sessionToken: 'st',
      roleId: 'role-accountant',
      roleType: 'organization',
      organizationId: 'org-b',
    );

    setUp(() {
      repo = _AuthRepository();
      deviceInfo = _DeviceInfoHelper();
      when(() => repo.logout()).thenAnswer((_) async {});
      when(() => repo.clearSession()).thenAnswer((_) async {});
    });

    blocTest<LoginBloc, LoginState>(
      'should revoke session and emit unsupported when org role is granted',
      build: () {
        stubSelect(_orgResponse);
        return build();
      },
      act: (b) => b.add(orgSelected),
      expect: () => [isA<LoginInProgress>(), const LoginRoleUnsupported()],
      verify: (_) => verify(() => repo.logout()).called(1),
    );

    blocTest<LoginBloc, LoginState>(
      'should clear local session when org logout API fails',
      build: () {
        stubSelect(_orgResponse);
        when(() => repo.logout()).thenThrow(Exception('offline'));
        return build();
      },
      act: (b) => b.add(orgSelected),
      expect: () => [isA<LoginInProgress>(), const LoginRoleUnsupported()],
      verify: (_) => verify(() => repo.clearSession()).called(1),
    );

    blocTest<LoginBloc, LoginState>(
      'should emit success and keep session for system role',
      build: () {
        stubSelect(_studentResponse);
        return build();
      },
      act: (b) => b.add(
        const LoginRoleSelected(
          sessionToken: 'st',
          roleId: 'sr-student',
          roleType: 'system',
        ),
      ),
      expect: () => [
        isA<LoginInProgress>(),
        const LoginSuccess(_studentResponse),
      ],
      verify: (_) => verifyNever(() => repo.logout()),
    );
  });
}
