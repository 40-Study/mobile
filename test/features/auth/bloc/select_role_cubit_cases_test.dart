// T1 — SelectRoleCubit: chọn vai trò khi đăng ký (UT, mock AuthRepository).
import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/auth/bloc/select_role/select_role_cubit.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _AuthRepository extends Mock implements AuthRepository {}

void main() {
  group('SelectRoleCubit', () {
    late _AuthRepository repo;

    setUp(() => repo = _AuthRepository());

    blocTest<SelectRoleCubit, SelectRoleState>(
      'should drop admin roles and put STUDENT first',
      build: () {
        when(() => repo.getSystemRoles()).thenAnswer(
          (_) async => const [
            RoleModel(id: '3', name: 'PARENT'),
            RoleModel(id: '9', name: 'SYSTEM_ADMIN'),
            RoleModel(id: '2', name: 'TEACHER'),
            RoleModel(id: '1', name: 'student'),
          ],
        );
        return SelectRoleCubit(authRepository: repo);
      },
      act: (c) => c.loadRoles(),
      expect: () => [
        isA<SelectRoleLoading>(),
        isA<SelectRoleLoaded>().having(
          (s) => s.roles.map((r) => r.name).toList(),
          'names',
          ['student', 'TEACHER', 'PARENT'],
        ),
      ],
    );

    blocTest<SelectRoleCubit, SelectRoleState>(
      'should emit loaded with empty list when backend has no role',
      build: () {
        when(() => repo.getSystemRoles()).thenAnswer((_) async => const []);
        return SelectRoleCubit(authRepository: repo);
      },
      act: (c) => c.loadRoles(),
      expect: () => [
        isA<SelectRoleLoading>(),
        const SelectRoleLoaded(roles: []),
      ],
    );

    blocTest<SelectRoleCubit, SelectRoleState>(
      'should emit failure with backend message on 500',
      build: () {
        final options = RequestOptions(path: '/api/auth/system-roles');
        when(() => repo.getSystemRoles()).thenThrow(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response<Object?>(
              requestOptions: options,
              statusCode: 500,
              data: {'message': 'Lỗi máy chủ'},
            ),
          ),
        );
        return SelectRoleCubit(authRepository: repo);
      },
      act: (c) => c.loadRoles(),
      expect: () => [
        isA<SelectRoleLoading>(),
        const SelectRoleFailure(message: 'Lỗi máy chủ'),
      ],
    );

    blocTest<SelectRoleCubit, SelectRoleState>(
      'should recover on retry after failure',
      build: () {
        var call = 0;
        when(() => repo.getSystemRoles()).thenAnswer((_) async {
          if (call++ == 0) {
            throw DioException(
              requestOptions: RequestOptions(path: '/x'),
              type: DioExceptionType.connectionError,
            );
          }
          return const [RoleModel(id: '1', name: 'STUDENT')];
        });
        return SelectRoleCubit(authRepository: repo);
      },
      act: (c) async {
        await c.loadRoles();
        await c.loadRoles();
      },
      expect: () => [
        isA<SelectRoleLoading>(),
        isA<SelectRoleFailure>(),
        isA<SelectRoleLoading>(),
        const SelectRoleLoaded(roles: [RoleModel(id: '1', name: 'STUDENT')]),
      ],
    );
  });
}
