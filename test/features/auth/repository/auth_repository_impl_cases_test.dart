// T1 — AuthRepositoryImpl: xoá dữ liệu cục bộ khi đăng xuất/hết phiên (UT).
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

HttpResponse<dynamic> _http(Object? data) => HttpResponse<dynamic>(
  data,
  Response<dynamic>(requestOptions: RequestOptions(), data: data),
);

// Dữ liệu cục bộ của học sinh A trước khi đăng xuất
const _seed = <String, Object>{
  'student_search_history_v1_u-a': ['toán 12', 'vật lý'],
  'student_search_history_v1_u-b': ['hoá'],
  'student_contest_draft_v1_u-a_att-1': '{"answers":{}}',
  'app_locale': 'en',
  'app_theme': 1,
};

void main() {
  setUpAll(() {
    registerFallbackValue(const UserModel(id: 'x'));
    registerFallbackValue(const RoleModel(id: 'x', name: 'x'));
    registerFallbackValue(const ProfileModel(id: 'x'));
  });

  group('AuthRepositoryImpl', () {
    late _Api api;
    late _AuthStorage authStorage;
    late _QuizResults quiz;
    late AuthRepositoryImpl repo;

    setUp(() {
      SharedPreferences.setMockInitialValues(Map.of(_seed));
      api = _Api();
      authStorage = _AuthStorage();
      quiz = _QuizResults();
      final bookmarks = _Bookmarks();
      final last = _LastAccessed();
      final goals = _Goals();
      when(() => authStorage.clearAll()).thenAnswer((_) async {});
      when(
        () => authStorage.saveTokens(
          accessToken: any(named: 'accessToken'),
          refreshToken: any(named: 'refreshToken'),
        ),
      ).thenAnswer((_) async {});
      when(() => authStorage.saveUser(any())).thenAnswer((_) async {});
      when(() => authStorage.saveActiveRole(any())).thenAnswer((_) async {});
      when(() => authStorage.saveActiveOrg(any())).thenAnswer((_) async {});
      when(() => authStorage.saveActiveProfile(any())).thenAnswer((_) async {});
      when(() => bookmarks.clear()).thenAnswer((_) async {});
      when(() => last.clear()).thenAnswer((_) async {});
      when(() => goals.clear()).thenAnswer((_) async {});
      when(() => quiz.clear()).thenAnswer((_) async {});
      repo = AuthRepositoryImpl(
        apiClient: api,
        authStorage: authStorage,
        dio: Dio(),
        bookmarkStorage: bookmarks,
        lastAccessedStorage: last,
        dailyGoalsStorage: goals,
        quizResultStorage: quiz,
      );
    });

    Future<Set<String>> keys() async =>
        (await SharedPreferences.getInstance()).getKeys();

    test(
      'logout should wipe search history and exam drafts of every user but keep app prefs',
      () async {
        when(() => api.logout()).thenAnswer((_) async => _http({}));

        await repo.logout();

        expect(await keys(), {'app_locale', 'app_theme'});
        verify(() => authStorage.clearAll()).called(1);
        verify(() => quiz.clear()).called(1);
      },
    );

    test(
      'clearSession should wipe search history and drafts on session expiry',
      () async {
        await repo.clearSession();

        expect(await keys(), {'app_locale', 'app_theme'});
        verify(() => quiz.clear()).called(1);
      },
    );

    test(
      'clearSession should still clear prefs when secure storage throws',
      () async {
        when(() => authStorage.clearAll()).thenThrow(Exception('keychain'));
        when(() => quiz.clear()).thenThrow(Exception('keychain'));

        await repo.clearSession();

        expect(await keys(), {'app_locale', 'app_theme'});
      },
    );

    test(
      'deleteAccount should clear local data after server confirms',
      () async {
        when(() => api.deleteAccount(any())).thenAnswer((_) async => _http({}));

        await repo.deleteAccount(password: 'Secret123!');

        verify(() => api.deleteAccount({'password': 'Secret123!'})).called(1);
        expect(await keys(), {'app_locale', 'app_theme'});
      },
    );

    test('deleteAccount should send only otp for OAuth accounts', () async {
      when(() => api.deleteAccount(any())).thenAnswer((_) async => _http({}));

      await repo.deleteAccount(otp: '123456');

      verify(() => api.deleteAccount({'otp': '123456'})).called(1);
    });

    test('requestDeleteAccountOtp should read expires_in_seconds', () async {
      when(() => api.requestDeleteAccountOtp()).thenAnswer(
        (_) async => _http({
          'message': 'ok',
          'data': {'expires_in_seconds': 120},
        }),
      );

      expect(await repo.requestDeleteAccountOtp(), 120);
    });

    test('deleteAccount should keep local data when server rejects', () async {
      when(() => api.deleteAccount(any())).thenThrow(
        DioException(requestOptions: RequestOptions(path: '/api/auth/me')),
      );

      await expectLater(
        repo.deleteAccount(password: 'wrong'),
        throwsA(isA<DioException>()),
      );

      expect(await keys(), containsAll(_seed.keys));
    });

    test('login should save session only when login is completed', () async {
      when(() => api.login(any())).thenAnswer(
        (_) async => _http({
          'data': {
            'completed': false,
            'session_token': 'sess',
            'roles': [
              {'id': 'r1', 'role_name': 'STUDENT', 'type': 'system'},
              {'id': 'r2', 'role_name': 'PARENT', 'type': 'system'},
            ],
          },
        }),
      );

      final res = await repo.login(
        email: 'student1@demo.com',
        password: 'Secret123!',
        deviceInfo: const DeviceInfoModel(
          deviceId: 'd',
          deviceName: 'n',
          os: 'o',
          appVersion: '1',
        ),
      );

      expect(res.sessionToken, 'sess');
      expect(res.roles, hasLength(2));
      verifyNever(
        () => authStorage.saveTokens(
          accessToken: any(named: 'accessToken'),
          refreshToken: any(named: 'refreshToken'),
        ),
      );
    });

    test('login completed should persist tokens, user and role', () async {
      when(() => api.login(any())).thenAnswer(
        (_) async => _http({
          'data': {
            'completed': true,
            'access_token': 'at',
            'refresh_token': 'rt',
            'user': {'id': 'u-a', 'email': 'student1@demo.com'},
            'active_role': {
              'id': 'r1',
              'role_name': 'STUDENT',
              'type': 'system',
            },
          },
        }),
      );

      await repo.login(
        email: 'student1@demo.com',
        password: 'Secret123!',
        deviceInfo: const DeviceInfoModel(
          deviceId: 'd',
          deviceName: 'n',
          os: 'o',
          appVersion: '1',
        ),
      );

      verify(
        () => authStorage.saveTokens(accessToken: 'at', refreshToken: 'rt'),
      ).called(1);
      verify(
        () => authStorage.saveUser(
          const UserModel(id: 'u-a', email: 'student1@demo.com'),
        ),
      ).called(1);
      verify(
        () => authStorage.saveActiveRole(
          const RoleModel(id: 'r1', name: 'STUDENT', type: 'system'),
        ),
      ).called(1);
    });
  });
}
