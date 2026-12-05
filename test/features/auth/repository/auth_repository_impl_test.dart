import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/data/bookmark_storage.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/data/auth_api_client.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository_impl.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';

class _Api extends Mock implements AuthApiClient {}

class _AuthStorage extends Mock implements AuthStorage {}

class _Bookmarks extends Mock implements BookmarkStorage {}

class _LastAccessed extends Mock implements LastAccessedCourseStorage {}

class _Goals extends Mock implements DailyGoalsStorage {}

class _QuizResults extends Mock implements QuizResultStorage {}

HttpResponse<dynamic> _http(Map<String, dynamic> data) => HttpResponse<dynamic>(
  data,
  Response<dynamic>(requestOptions: RequestOptions(), data: data),
);

const _user = {'id': 'u-1', 'email': 'a@b.c', 'username': 'a'};

Map<String, dynamic> _selectRoleBody(Map<String, dynamic> activeRole) => {
  'data': {
    'completed': true,
    'access_token': 'at',
    'refresh_token': 'rt',
    'user': _user,
    'active_role': activeRole,
  },
};

Map<String, dynamic> _profilesBody(List<Map<String, dynamic>> profiles) => {
  'data': {'profiles': profiles},
};

void main() {
  group('AuthRepositoryImpl', () {
    late _Api api;
    late _AuthStorage authStorage;
    late _Bookmarks bookmarks;
    late _LastAccessed lastAccessed;
    late _Goals goals;
    late _QuizResults quizResults;
    late AuthRepositoryImpl repo;

    setUp(() {
      api = _Api();
      authStorage = _AuthStorage();
      bookmarks = _Bookmarks();
      lastAccessed = _LastAccessed();
      goals = _Goals();
      quizResults = _QuizResults();
      when(() => authStorage.clearAll()).thenAnswer((_) async {});
      when(() => bookmarks.clear()).thenAnswer((_) async {});
      when(() => lastAccessed.clear()).thenAnswer((_) async {});
      when(() => goals.clear()).thenAnswer((_) async {});
      when(() => quizResults.clear()).thenAnswer((_) async {});
      repo = AuthRepositoryImpl(
        apiClient: api,
        authStorage: authStorage,
        dio: Dio(),
        bookmarkStorage: bookmarks,
        lastAccessedStorage: lastAccessed,
        dailyGoalsStorage: goals,
        quizResultStorage: quizResults,
      );
    });

    test(
      'logout should clear bookmarks, goals, quiz and last accessed course even when API fails',
      () async {
        when(
          () => api.logout(),
        ).thenThrow(DioException(requestOptions: RequestOptions()));

        await expectLater(repo.logout(), throwsA(isA<DioException>()));

        verify(() => authStorage.clearAll()).called(1);
        verify(() => bookmarks.clear()).called(1);
        verify(() => lastAccessed.clear()).called(1);
        verify(() => goals.clear()).called(1);
        verify(() => quizResults.clear()).called(1);
      },
    );

    test(
      'logoutAll should still clear goals when bookmark clear throws',
      () async {
        when(
          () => api.logoutAll(),
        ).thenAnswer((_) async => throw Exception('net'));
        when(() => bookmarks.clear()).thenThrow(Exception('io'));

        await expectLater(repo.logoutAll(), throwsException);

        verify(() => goals.clear()).called(1);
        verify(() => lastAccessed.clear()).called(1);
      },
    );

    test(
      'clearSession should clear auth and quiz but keep bookmarks/goals',
      () async {
        await repo.clearSession();

        verify(() => authStorage.clearAll()).called(1);
        verify(() => quizResults.clear()).called(1);
        verifyNever(() => bookmarks.clear());
        verifyNever(() => goals.clear());
      },
    );

    group('saveSession local data owner', () {
      AuthResponse session(String id) => AuthResponse.fromJson({
        'user': {..._user, 'id': id},
      });

      setUp(() {
        registerFallbackValue(UserModel.fromJson(_user));
        when(() => authStorage.saveUser(any())).thenAnswer((_) async {});
        when(() => authStorage.saveActiveOrg(any())).thenAnswer((_) async {});
      });

      test(
        'should keep local data when the same user signs in again',
        () async {
          SharedPreferences.setMockInitialValues({
            'local_data_owner_id': 'u-1',
          });

          await repo.saveSession(session('u-1'));

          verifyNever(() => goals.clear());
          verifyNever(() => lastAccessed.clear());
        },
      );

      test('should clear previous owner data for a different user', () async {
        SharedPreferences.setMockInitialValues({'local_data_owner_id': 'u-1'});

        await repo.saveSession(session('u-2'));

        verify(() => goals.clear()).called(1);
        verify(() => lastAccessed.clear()).called(1);
        verify(() => bookmarks.clear()).called(1);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('local_data_owner_id'), 'u-2');
      });

      test('should keep old owner when a clear step fails', () async {
        SharedPreferences.setMockInitialValues({'local_data_owner_id': 'u-1'});
        when(() => bookmarks.clear()).thenThrow(Exception('io'));

        await repo.saveSession(session('u-2'));

        verify(() => goals.clear()).called(1);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('local_data_owner_id'), 'u-1');
      });

      test('should keep legacy data when no owner was recorded', () async {
        SharedPreferences.setMockInitialValues({});

        await repo.saveSession(session('u-1'));

        verifyNever(() => goals.clear());
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('local_data_owner_id'), 'u-1');
      });
    });

    test('clearSession clears quiz even when auth clear fails', () async {
      when(() => authStorage.clearAll()).thenThrow(Exception('io'));

      await repo.clearSession(); // Should not throw

      verify(() => authStorage.clearAll()).called(1);
      verify(() => quizResults.clear()).called(1);
    });

    group('selectRole', () {
      // Shape theo dto.ProfileDto Go: GetMyProfiles chỉ trả system profile
      const studentProfile = {
        'id': 'usr-student',
        'system_role_id': 'sr-student',
        'role_name': 'STUDENT',
        'status': 'active',
        'created_at': '2026-01-01T00:00:00Z',
      };
      const parentProfile = {
        'id': 'usr-parent',
        'system_role_id': 'sr-parent',
        'role_name': 'PARENT',
        'status': 'active',
        'created_at': '2026-01-01T00:00:00Z',
      };
      // dto.UnifiedRoleDto Go cho org: id = Role.ID, không có active_profile
      const orgRoleB = {
        'id': 'role-accountant',
        'type': 'organization',
        'role_name': 'ACCOUNTANT',
        'organization_id': 'org-b',
        'organization_name': 'Trường B',
        'display_name': 'Kế toán - Trường B',
      };

      setUpAll(() {
        registerFallbackValue(const UserModel(id: ''));
        registerFallbackValue(const RoleModel(id: '', name: ''));
        registerFallbackValue(const ProfileModel(id: ''));
      });

      setUp(() {
        when(
          () => authStorage.saveTokens(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
          ),
        ).thenAnswer((_) async {});
        when(() => authStorage.saveUser(any())).thenAnswer((_) async {});
        when(() => authStorage.saveActiveRole(any())).thenAnswer((_) async {});
        when(() => authStorage.saveActiveOrg(any())).thenAnswer((_) async {});
        when(
          () => authStorage.saveActiveProfile(any()),
        ).thenAnswer((_) async {});
        when(() => api.getProfiles()).thenAnswer(
          (_) async => _http(_profilesBody([parentProfile, studentProfile])),
        );
      });

      test('should save profile matching system active_role', () async {
        when(() => api.selectRole(any())).thenAnswer(
          (_) async => _http(
            _selectRoleBody({
              'id': 'usr-student',
              'type': 'system',
              'role_name': 'STUDENT',
              'display_name': 'STUDENT',
            }),
          ),
        );

        final result = await repo.selectRole(
          sessionToken: 'st',
          roleId: 'sr-student',
          roleType: 'system',
        );

        expect(result.activeProfile?.id, 'usr-student');
        final saved =
            verify(
                  () => authStorage.saveActiveProfile(captureAny()),
                ).captured.last
                as ProfileModel;
        expect(saved.id, 'usr-student');
        verifyNever(() => authStorage.clearAll());
      });

      test(
        'should keep org session from server active_role without org profile in /me/profiles',
        () async {
          when(
            () => api.selectRole(any()),
          ).thenAnswer((_) async => _http(_selectRoleBody(orgRoleB)));

          final result = await repo.selectRole(
            sessionToken: 'st',
            roleId: 'role-accountant',
            roleType: 'organization',
            organizationId: 'org-b',
          );

          expect(result.activeProfile?.type, 'organization');
          expect(result.activeProfile?.roleName, 'ACCOUNTANT');
          expect(result.activeProfile?.organizationId, 'org-b');
          final saved =
              verify(
                    () => authStorage.saveActiveProfile(captureAny()),
                  ).captured.last
                  as ProfileModel;
          expect(saved.organizationId, 'org-b');
          verify(() => authStorage.saveActiveRole(any())).called(1);
          verifyNever(() => api.getProfiles());
          verifyNever(() => authStorage.clearAll());
        },
      );

      test(
        'should fail without saving session when no system profile matches',
        () async {
          when(() => api.selectRole(any())).thenAnswer(
            (_) async => _http(
              _selectRoleBody({
                'id': 'usr-teacher',
                'type': 'system',
                'role_name': 'TEACHER',
                'display_name': 'TEACHER',
              }),
            ),
          );

          await expectLater(
            repo.selectRole(
              sessionToken: 'st',
              roleId: 'sr-teacher',
              roleType: 'system',
            ),
            throwsA(
              isA<DioException>().having(
                (e) => e.error,
                'error',
                isA<ServerFailure>(),
              ),
            ),
          );

          verifyNever(() => authStorage.saveActiveProfile(any()));
          verifyNever(() => authStorage.saveActiveRole(any()));
          verifyNever(() => authStorage.saveUser(any()));
          verify(() => authStorage.clearAll()).called(1);
        },
      );

      test('should fail when server org differs from selected org', () async {
        when(
          () => api.selectRole(any()),
        ).thenAnswer((_) async => _http(_selectRoleBody(orgRoleB)));

        await expectLater(
          repo.selectRole(
            sessionToken: 'st',
            roleId: 'role-accountant',
            roleType: 'organization',
            organizationId: 'org-a',
          ),
          throwsA(
            isA<DioException>().having(
              (e) => e.error,
              'error',
              isA<ServerFailure>(),
            ),
          ),
        );

        verifyNever(() => authStorage.saveActiveProfile(any()));
        verify(() => authStorage.clearAll()).called(1);
      });

      test('should fail when server role type differs from selected', () async {
        when(
          () => api.selectRole(any()),
        ).thenAnswer((_) async => _http(_selectRoleBody(orgRoleB)));

        await expectLater(
          repo.selectRole(
            sessionToken: 'st',
            roleId: 'role-accountant',
            roleType: 'system',
          ),
          throwsA(isA<DioException>()),
        );

        verifyNever(() => authStorage.saveActiveProfile(any()));
        verify(() => authStorage.clearAll()).called(1);
      });
    });
  });
}
