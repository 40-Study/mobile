import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/bloc/role_registration/role_registration_cubit.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _AuthRepository extends Mock implements AuthRepository {}

const _student = RoleModel(id: 'sr-student', name: 'STUDENT');
const _parent = RoleModel(id: 'sr-parent', name: 'PARENT');
const _applicant = RoleModel(id: 'sr-applicant', name: 'TEACHER_APPLICANT');
const _teacher = RoleModel(id: 'sr-teacher', name: 'TEACHER');
const _owner = RoleModel(id: 'sr-owner', name: 'ORG_OWNER');
const _admin = RoleModel(id: 'sr-admin', name: 'SYSTEM_ADMIN');

const _response = AuthResponse(
  accessToken: 'secret-access-token',
  refreshToken: 'secret-refresh-token',
  user: UserModel(id: 'u1'),
  activeProfile: ProfileModel(
    id: 'usr-1',
    systemRoleId: 'sr-parent',
    roleName: 'PARENT',
  ),
);

DioException _badResponse(int status, Map<String, dynamic> body) {
  final options = RequestOptions(path: '/api/auth/select-role');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      data: body,
    ),
  );
}

void main() {
  group('RoleRegistrationCubit', () {
    late _AuthRepository repo;

    RoleRegistrationCubit build() =>
        RoleRegistrationCubit(authRepository: repo, sessionToken: 'sess-1');

    void stubSelect(Future<AuthResponse> Function() answer) {
      when(
        () => repo.selectRole(
          sessionToken: any(named: 'sessionToken'),
          roleId: any(named: 'roleId'),
          roleType: any(named: 'roleType'),
          organizationId: any(named: 'organizationId'),
        ),
      ).thenAnswer((_) => answer());
    }

    setUp(() => repo = _AuthRepository());

    test('initial state should be initial', () {
      expect(build().state.status, RoleRegistrationStatus.initial);
    });

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should hide roles that cannot be self-assigned and sort the rest',
      build: () {
        when(() => repo.getSystemRoles()).thenAnswer(
          (_) async => [
            _admin,
            _applicant,
            _teacher,
            _owner,
            _parent,
            _student,
          ],
        );
        return build();
      },
      act: (c) => c.loadRoles(),
      skip: 1,
      expect: () => [
        const RoleRegistrationState(
          status: RoleRegistrationStatus.ready,
          roles: [_student, _parent, _applicant],
        ),
      ],
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should preselect the role when only one role is available',
      build: () {
        when(
          () => repo.getSystemRoles(),
        ).thenAnswer((_) async => [_teacher, _student]);
        return build();
      },
      act: (c) => c.loadRoles(),
      skip: 1,
      expect: () => [
        const RoleRegistrationState(
          status: RoleRegistrationStatus.ready,
          roles: [_student],
          selectedRoleId: 'sr-student',
        ),
      ],
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should emit loadFailure when system roles request fails',
      build: () {
        when(
          () => repo.getSystemRoles(),
        ).thenThrow(_badResponse(500, {'error': 'Failed to get system roles'}));
        return build();
      },
      act: (c) => c.loadRoles(),
      skip: 1,
      expect: () => [
        isA<RoleRegistrationState>()
            .having(
              (s) => s.status,
              'status',
              RoleRegistrationStatus.loadFailure,
            )
            .having(
              (s) => s.failure?.message,
              'message',
              'Failed to get system roles',
            ),
      ],
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should keep timeout NetworkFailure instead of a fallback string',
      build: () {
        when(() => repo.getSystemRoles()).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/api/roles/system'),
            type: DioExceptionType.connectionTimeout,
          ),
        );
        return build();
      },
      act: (c) => c.loadRoles(),
      skip: 1,
      expect: () => [
        isA<RoleRegistrationState>().having(
          (s) => s.failure,
          'failure',
          isA<NetworkFailure>().having(
            (f) => f.kind,
            'kind',
            NetworkFailureKind.timeout,
          ),
        ),
      ],
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should drop mapper default message when 5xx body is empty',
      build: () {
        final options = RequestOptions(path: '/api/roles/system');
        when(() => repo.getSystemRoles()).thenThrow(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            error: const ServerFailure(
              message: 'Lỗi server, vui lòng thử lại sau',
              statusCode: 502,
            ),
            response: Response<dynamic>(
              requestOptions: options,
              statusCode: 502,
            ),
          ),
        );
        return build();
      },
      act: (c) => c.loadRoles(),
      skip: 1,
      expect: () => [
        isA<RoleRegistrationState>().having(
          (s) => s.failure,
          'failure',
          const ServerFailure(statusCode: 502),
        ),
      ],
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should ignore a role id that backend did not return',
      build: build,
      seed: () => const RoleRegistrationState(
        status: RoleRegistrationStatus.ready,
        roles: [_student],
      ),
      act: (c) => c.roleSelected('sr-admin'),
      expect: () => <RoleRegistrationState>[],
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should select role with login session token and emit success',
      build: () {
        stubSelect(() async => _response);
        return build();
      },
      seed: () => const RoleRegistrationState(
        status: RoleRegistrationStatus.ready,
        roles: [_student, _parent],
      ),
      act: (c) async {
        c.roleSelected('sr-parent');
        await c.submitted();
      },
      expect: () => [
        const RoleRegistrationState(
          status: RoleRegistrationStatus.ready,
          roles: [_student, _parent],
          selectedRoleId: 'sr-parent',
        ),
        const RoleRegistrationState(
          status: RoleRegistrationStatus.submitting,
          roles: [_student, _parent],
          selectedRoleId: 'sr-parent',
        ),
        const RoleRegistrationState(
          status: RoleRegistrationStatus.success,
          roles: [_student, _parent],
          selectedRoleId: 'sr-parent',
        ),
      ],
      verify: (_) => verify(
        () => repo.selectRole(
          sessionToken: 'sess-1',
          roleId: 'sr-parent',
          roleType: 'system',
          organizationId: null,
        ),
      ).called(1),
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should send only one request when submit is tapped repeatedly',
      build: () {
        final completer = Completer<AuthResponse>();
        stubSelect(() => completer.future);
        Future<void>.delayed(
          const Duration(milliseconds: 10),
          () => completer.complete(_response),
        );
        return build();
      },
      seed: () => const RoleRegistrationState(
        status: RoleRegistrationStatus.ready,
        roles: [_student],
        selectedRoleId: 'sr-student',
      ),
      act: (c) async {
        unawaited(c.submitted());
        unawaited(c.submitted());
        await c.submitted();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        // Sau success cũng không gửi lại
        await c.submitted();
      },
      expect: () => [
        isA<RoleRegistrationState>().having(
          (s) => s.status,
          'status',
          RoleRegistrationStatus.submitting,
        ),
        isA<RoleRegistrationState>().having(
          (s) => s.status,
          'status',
          RoleRegistrationStatus.success,
        ),
      ],
      verify: (_) => verify(
        () => repo.selectRole(
          sessionToken: any(named: 'sessionToken'),
          roleId: any(named: 'roleId'),
          roleType: any(named: 'roleType'),
          organizationId: any(named: 'organizationId'),
        ),
      ).called(1),
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should emit sessionExpired when backend says pending login expired',
      build: () {
        stubSelect(
          () => Future.error(
            _badResponse(400, {
              'message': 'Select role failed',
              'error': 'session expired or invalid, please login again',
            }),
          ),
        );
        return build();
      },
      seed: () => const RoleRegistrationState(
        status: RoleRegistrationStatus.ready,
        roles: [_student],
        selectedRoleId: 'sr-student',
      ),
      act: (c) => c.submitted(),
      expect: () => [
        isA<RoleRegistrationState>().having(
          (s) => s.status,
          'status',
          RoleRegistrationStatus.submitting,
        ),
        isA<RoleRegistrationState>().having(
          (s) => s.status,
          'status',
          RoleRegistrationStatus.sessionExpired,
        ),
      ],
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should emit sessionExpired for normalized {code, message} body',
      build: () {
        stubSelect(
          () => Future.error(
            _badResponse(400, {
              'code': 'ERR_INVALID_REQUEST',
              'message':
                  'Yêu cầu không hợp lệ, vui lòng kiểm tra lại thông tin.',
              'error': 'session expired or invalid, please login again',
            }),
          ),
        );
        return build();
      },
      seed: () => const RoleRegistrationState(
        status: RoleRegistrationStatus.ready,
        roles: [_student],
        selectedRoleId: 'sr-student',
      ),
      act: (c) => c.submitted(),
      skip: 1,
      expect: () => [
        isA<RoleRegistrationState>().having(
          (s) => s.status,
          'status',
          RoleRegistrationStatus.sessionExpired,
        ),
      ],
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should show normalized message over legacy error text',
      build: () {
        stubSelect(
          () => Future.error(
            _badResponse(400, {
              'code': 'ERR_INVALID_REQUEST',
              'message': 'Bạn chưa có vai trò này.',
              'error': 'user does not have this system role',
            }),
          ),
        );
        return build();
      },
      seed: () => const RoleRegistrationState(
        status: RoleRegistrationStatus.ready,
        roles: [_student],
        selectedRoleId: 'sr-student',
      ),
      act: (c) => c.submitted(),
      skip: 1,
      expect: () => [
        isA<RoleRegistrationState>()
            .having(
              (s) => s.status,
              'status',
              RoleRegistrationStatus.submitFailure,
            )
            .having(
              (s) => s.failure?.message,
              'message',
              'Bạn chưa có vai trò này.',
            )
            .having((s) => s.failure?.code, 'code', 'ERR_INVALID_REQUEST'),
      ],
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should emit submitFailure and allow retry on other backend errors',
      build: () {
        stubSelect(
          () => Future.error(
            _badResponse(400, {'error': 'user does not have this system role'}),
          ),
        );
        return build();
      },
      seed: () => const RoleRegistrationState(
        status: RoleRegistrationStatus.ready,
        roles: [_student],
        selectedRoleId: 'sr-student',
      ),
      act: (c) => c.submitted(),
      expect: () => [
        isA<RoleRegistrationState>().having(
          (s) => s.status,
          'status',
          RoleRegistrationStatus.submitting,
        ),
        isA<RoleRegistrationState>()
            .having(
              (s) => s.status,
              'status',
              RoleRegistrationStatus.submitFailure,
            )
            .having((s) => s.canEdit, 'canEdit', isTrue)
            .having(
              (s) => s.failure?.message,
              'message',
              'user does not have this system role',
            ),
      ],
    );

    blocTest<RoleRegistrationCubit, RoleRegistrationState>(
      'should fail instead of success when response has no access token',
      build: () {
        stubSelect(() async => const AuthResponse(user: UserModel(id: 'u1')));
        return build();
      },
      seed: () => const RoleRegistrationState(
        status: RoleRegistrationStatus.ready,
        roles: [_student],
        selectedRoleId: 'sr-student',
      ),
      act: (c) => c.submitted(),
      skip: 1,
      expect: () => [
        isA<RoleRegistrationState>().having(
          (s) => s.status,
          'status',
          RoleRegistrationStatus.submitFailure,
        ),
      ],
    );
    test('success state should not expose tokens to state logging', () async {
      stubSelect(() async => _response);
      final cubit = build();
      cubit.emit(
        const RoleRegistrationState(
          status: RoleRegistrationStatus.ready,
          roles: [_student],
          selectedRoleId: 'sr-student',
        ),
      );

      await cubit.submitted();

      expect(cubit.state.status, RoleRegistrationStatus.success);
      final logged = cubit.state.toString();
      expect(logged, isNot(contains('secret-access-token')));
      expect(logged, isNot(contains('secret-refresh-token')));
      await cubit.close();
    });

    test('should not emit when closed before select-role completes', () async {
      final completer = Completer<AuthResponse>();
      stubSelect(() => completer.future);
      final cubit = build();
      cubit.emit(
        const RoleRegistrationState(
          status: RoleRegistrationStatus.ready,
          roles: [_student],
          selectedRoleId: 'sr-student',
        ),
      );

      final pending = cubit.submitted();
      await cubit.close();
      completer.complete(_response);

      // Emit sau close sẽ throw StateError
      await expectLater(pending, completes);
    });

    test('should not emit when closed before select-role fails', () async {
      final completer = Completer<AuthResponse>();
      stubSelect(() => completer.future);
      final cubit = build();
      cubit.emit(
        const RoleRegistrationState(
          status: RoleRegistrationStatus.ready,
          roles: [_student],
          selectedRoleId: 'sr-student',
        ),
      );

      final pending = cubit.submitted();
      await cubit.close();
      completer.completeError(_badResponse(500, {'error': 'boom'}));

      await expectLater(pending, completes);
    });
  });
}
