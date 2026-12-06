import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository_preview.dart';

import '_teacher_api_mock.dart';

class _Storage extends Mock implements AuthStorage {}

class _Auth extends Mock implements AuthRepository {}

void main() {
  late MockTeacherApi api;
  late _Storage storage;
  late _Auth auth;
  late TeacherWorkplaceRepositoryImpl repo;

  setUpAll(() => registerFallbackValue(const AuthResponse()));

  setUp(() {
    api = MockTeacherApi();
    storage = _Storage();
    auth = _Auth();
    repo = TeacherWorkplaceRepositoryImpl(
      api,
      storage: storage,
      authRepository: auth,
    );
  });

  group('TeacherWorkplaceRepositoryImpl', () {
    test('loadScope stops on a short page when total is missing', () async {
      when(() => storage.getActiveOrg()).thenAnswer((_) async => null);
      api
          .whenGet('/me/organizations')
          .thenAnswer(
            (_) async => {
              'data': {
                'organizations': [
                  {'organization_id': 'o1', 'status': 'active'},
                ],
              },
            },
          );
      final scope = (await repo.loadScope()).valueOrNull!;
      expect(scope.savedOrg, isNull);
      expect(scope.organizations.single.id, 'o1');
      // Thiếu tên → tên vai trò tổ chức mặc định
      expect(scope.organizations.single.name, isNotEmpty);
      verify(
        () => api.get('/me/organizations', query: any(named: 'query')),
      ).called(1);
    });

    test('loadScope maps storage/API errors to Failure', () async {
      when(() => storage.getActiveOrg()).thenAnswer((_) async => null);
      api.whenGet('/me/organizations').thenThrow(teacherDioError(500, null));
      expect((await repo.loadScope()).errorOrNull, isA<ServerFailure>());
    });

    test(
      'requestSession sends empty id for personal and keeps profile',
      () async {
        when(() => storage.getActiveProfile()).thenAnswer(
          (_) async => const ProfileModel(id: 'p', roleName: 'TEACHER'),
        );
        api
            .whenPost('/auth/select-org')
            .thenAnswer(
              (_) async => {
                'data': {'access_token': 'a', 'refresh_token': 'r'},
              },
            );
        final session = (await repo.requestSession(null)).valueOrNull!;
        expect(session.activeProfile?.id, 'p');
        verify(
          () => api.post('/auth/select-org', data: {'organization_id': ''}),
        ).called(1);
        verifyNever(() => auth.saveSession(any()));
      },
    );

    test('requestSession without tokens fails with noNewSession', () async {
      api
          .whenPost('/auth/select-org')
          .thenAnswer(
            (_) async => {
              'data': {'access_token': 'a'},
            },
          );
      final result = await repo.requestSession(
        const OrganizationModel(id: 'o', name: 'O'),
      );
      expect(
        result.errorOrNull,
        const ServerFailure(code: 'teacher.noNewSession'),
      );
    });

    test('saveSession delegates to AuthRepository', () async {
      when(() => auth.saveSession(any())).thenAnswer((_) async {});
      const session = AuthResponse(accessToken: 'a', refreshToken: 'r');
      expect((await repo.saveSession(session)).isSuccess, isTrue);
      verify(() => auth.saveSession(session)).called(1);
    });
  });

  group('TeacherWorkplacePreviewRepository', () {
    const preview = TeacherWorkplacePreviewRepository();

    test('has only the personal workspace', () async {
      final scope = (await preview.loadScope()).valueOrNull!;
      expect(scope.savedOrg, isNull);
      expect(scope.organizations, isEmpty);
    });

    test('never rotates a real session', () async {
      final result = await preview.requestSession(null);
      expect(result.isFailure, isTrue);
      expect((await preview.saveSession(const AuthResponse())).isSuccess, true);
    });
  });
}
