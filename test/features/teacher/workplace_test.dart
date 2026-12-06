import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/teacher/bloc/workplace/teacher_workplace_cubit.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository_impl.dart';

import 'repository/_teacher_api_mock.dart';

class _Storage extends Mock implements AuthStorage {}

class _Repository extends Mock implements AuthRepository {}

Map<String, dynamic> _orgs(List<Map<String, dynamic>> rows, int total) => {
  'data': {'organizations': rows, 'total': total},
};

/// Cubit thật + repository thật, chỉ giả TeacherApi/AuthStorage/AuthRepository.
void main() {
  late MockTeacherApi api;
  late _Storage storage;
  late _Repository repository;

  setUpAll(() => registerFallbackValue(const AuthResponse()));

  setUp(() {
    api = MockTeacherApi();
    storage = _Storage();
    repository = _Repository();
  });

  TeacherWorkplaceCubit build() => TeacherWorkplaceCubit(
    TeacherWorkplaceRepositoryImpl(
      api,
      storage: storage,
      authRepository: repository,
    ),
  );

  test(
    'late scope response after account leaves does not restore old session',
    () async {
      final response = Completer<dynamic>();
      when(() => storage.getActiveOrg()).thenAnswer((_) async => null);
      when(() => storage.getActiveProfile()).thenAnswer((_) async => null);
      api
          .whenGet('/me/organizations')
          .thenAnswer(
            (_) async => _orgs([
              {
                'id': 'organization',
                'name': 'Organization',
                'status': 'active',
              },
            ], 1),
          );
      api.whenPost('/auth/select-org').thenAnswer((_) => response.future);
      final cubit = build();
      await cubit.initialize();
      final switching = cubit.select(cubit.state.organizations.single);
      await cubit.close();
      response.complete({
        'data': {
          'access_token': 'access',
          'refresh_token': 'refresh',
          'active_org': {'id': 'organization', 'name': 'Organization'},
        },
      });
      expect(await switching, isNull);
      verifyNever(() => repository.saveSession(any()));
      expect(cubit.state.revision, 0);
    },
  );

  test(
    'loads every membership page with pageSize and excludes inactive membership',
    () async {
      when(() => storage.getActiveOrg()).thenAnswer(
        (_) async => const OrganizationModel(id: 'third', name: 'Third'),
      );
      final pages = <int>[];
      api.whenGet().thenAnswer((invocation) async {
        expect(invocation.positionalArguments.single, '/me/organizations');
        final query = invocation.namedArguments[#query] as Map<String, dynamic>;
        expect(query['pageSize'], 100);
        expect(query.containsKey('page_size'), false);
        final page = query['page'] as int;
        pages.add(page);
        return _orgs(
          page == 1
              ? [
                  {'id': 'first', 'name': 'First', 'status': 'active'},
                  {
                    'id': 'suspended',
                    'name': 'Suspended',
                    'status': 'inactive',
                  },
                ]
              : [
                  {'id': 'third', 'name': 'Third', 'status': 'active'},
                ],
          3,
        );
      });
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.initialize();
      expect(pages, [1, 2]);
      expect(cubit.state.organizations.map((org) => org.id), [
        'first',
        'third',
      ]);
      expect(cubit.state.activeOrg?.id, 'third');
      expect(cubit.state.failure, isNull);
      expect(cubit.state.scopeLoaded, isTrue);
    },
  );

  test(
    'missing saved membership fails closed and preserves previous scope',
    () async {
      when(() => storage.getActiveOrg()).thenAnswer(
        (_) async => const OrganizationModel(
          id: 'removed',
          name: 'Previous organization',
        ),
      );
      api
          .whenGet('/me/organizations')
          .thenAnswer((_) async => _orgs(const [], 0));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.initialize();
      expect(cubit.state.initialized, true);
      expect(cubit.state.scopeLoaded, false);
      expect(
        teacherFailureMessage(cubit.state.failure!),
        contains('không còn là thành viên'),
      );
      expect(cubit.state.activeOrg?.id, 'removed');
      expect(cubit.state.revision, 0);
    },
  );

  test(
    'failed token rotation does not save session or switch displayed scope',
    () async {
      when(() => storage.getActiveOrg()).thenAnswer(
        (_) async => const OrganizationModel(id: 'first', name: 'First'),
      );
      api
          .whenGet('/me/organizations')
          .thenAnswer(
            (_) async => _orgs([
              {'id': 'first', 'name': 'First', 'status': 'active'},
              {'id': 'second', 'name': 'Second', 'status': 'active'},
            ], 2),
          );
      api
          .whenPost('/auth/select-org')
          .thenAnswer(
            (_) async => {
              'data': {
                'active_org': {'id': 'second', 'name': 'Second'},
                'access_token': 'incomplete-session',
              },
            },
          );
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.initialize();
      final failure = await cubit.select(cubit.state.organizations.last);
      expect(failure, isA<ServerFailure>());
      expect(cubit.state.activeOrg?.id, 'first');
      expect(cubit.state.revision, 0);
      expect(cubit.state.busy, false);
      expect(cubit.state.failure, failure);
      verifyNever(() => repository.saveSession(any()));
    },
  );

  test(
    'successful token rotation saves real scope before invalidating views',
    () async {
      when(() => storage.getActiveOrg()).thenAnswer((_) async => null);
      when(() => storage.getActiveProfile()).thenAnswer(
        (_) async =>
            const ProfileModel(id: 'teacher-profile', roleName: 'TEACHER'),
      );
      when(() => repository.saveSession(any())).thenAnswer((_) async {});
      api
          .whenGet('/me/organizations')
          .thenAnswer(
            (_) async => _orgs([
              {
                'id': 'organization',
                'name': 'Organization',
                'status': 'active',
              },
            ], 1),
          );
      api.whenPost('/auth/select-org').thenAnswer((invocation) async {
        expect(
          (invocation.namedArguments[#data] as Map)['organization_id'],
          'organization',
        );
        return {
          'data': {
            'active_org': {'id': 'organization', 'name': 'Organization'},
            'access_token': 'access',
            'refresh_token': 'refresh',
          },
        };
      });
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.initialize();
      expect(await cubit.select(cubit.state.organizations.single), isNull);
      final response =
          verify(() => repository.saveSession(captureAny())).captured.single
              as AuthResponse;
      expect(response.activeProfile?.roleName, 'TEACHER');
      expect(response.activeOrg?.id, 'organization');
      expect(cubit.state.activeOrg?.id, 'organization');
      expect(cubit.state.revision, 1);
      expect(cubit.state.busy, false);
      expect(cubit.state.failure, isNull);
    },
  );
}
