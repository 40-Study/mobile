// Hỗ trợ IT auth học sinh: storage in-memory + repository thật trên FakeBackend.
import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/network/network_error_interceptor.dart';
import 'package:study/data/bookmark_storage.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/data/auth_api_client.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository_impl.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';

import '../support/student_it_harness.dart';

/// AuthStorage giữ trong RAM, hành vi giống storage thật (không cần keychain).
class MemoryAuthStorage implements AuthStorage {
  String? access;
  String? refresh;
  UserModel? user;
  RoleModel? role;
  ProfileModel? profile;
  OrganizationModel? org;
  EntryContextModel? entry;
  String? deviceId = 'device-qa-1';
  int clearCount = 0;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    access = accessToken;
    refresh = refreshToken;
  }

  @override
  Future<String?> getAccessToken() async => access;
  @override
  Future<String?> getRefreshToken() async => refresh;
  @override
  Future<void> clearTokens() async => access = refresh = null;
  @override
  Future<void> saveUser(UserModel u) async => user = u;
  @override
  Future<UserModel?> getUser() async => user;
  @override
  Future<void> saveActiveRole(RoleModel r) async => role = r;
  @override
  Future<RoleModel?> getActiveRole() async => role;
  @override
  Future<void> saveActiveProfile(ProfileModel p) async => profile = p;
  @override
  Future<ProfileModel?> getActiveProfile() async => profile;
  @override
  Future<void> saveActiveOrg(OrganizationModel? o) async => org = o;
  @override
  Future<OrganizationModel?> getActiveOrg() async => org;
  @override
  Future<void> saveEntryContext(EntryContextModel c) async => entry = c;
  @override
  Future<EntryContextModel?> getEntryContext() async => entry;
  @override
  Future<void> saveDeviceId(String id) async => deviceId = id;
  @override
  Future<String?> getDeviceId() async => deviceId;
  @override
  Future<bool> hasToken() async => access != null;
  @override
  Future<void> clearAll() async {
    clearCount++;
    access = refresh = null;
    user = null;
    role = null;
    profile = null;
    org = null;
  }
}

class _Bookmarks extends Mock implements BookmarkStorage {}

class _LastAccessed extends Mock implements LastAccessedCourseStorage {}

class _Goals extends Mock implements DailyGoalsStorage {}

class _Quiz extends Mock implements QuizResultStorage {}

/// Dio giống production: FakeBackend + NetworkErrorInterceptor map Failure.
Dio appDio(FakeBackend backend) =>
    fakeDio(backend)..interceptors.add(NetworkErrorInterceptor());

/// AuthRepositoryImpl thật, chỉ mock storage cục bộ không thuộc HTTP.
AuthRepositoryImpl authRepositoryFor(Dio dio, AuthStorage storage) {
  final bookmarks = _Bookmarks();
  final last = _LastAccessed();
  final goals = _Goals();
  final quiz = _Quiz();
  when(bookmarks.clear).thenAnswer((_) async {});
  when(last.clear).thenAnswer((_) async {});
  when(goals.clear).thenAnswer((_) async {});
  when(quiz.clear).thenAnswer((_) async {});
  return AuthRepositoryImpl(
    apiClient: AuthApiClient(dio),
    authStorage: storage,
    dio: dio,
    bookmarkStorage: bookmarks,
    lastAccessedStorage: last,
    dailyGoalsStorage: goals,
    quizResultStorage: quiz,
  );
}

/// Body login hoàn tất cho học sinh demo.
Map<String, Object?> studentLoginBody({
  String userId = 'u-student-1',
  String email = 'student1@demo.com',
}) => ok({
  'completed': true,
  'access_token': 'at-$userId',
  'refresh_token': 'rt-$userId',
  'user': {'id': userId, 'email': email, 'full_name': 'Học sinh Một'},
  'active_role': {'id': 'r-student', 'role_name': 'STUDENT', 'type': 'system'},
});

/// Danh sách profile có 1 profile STUDENT.
Map<String, Object?> studentProfilesBody() => ok({
  'profiles': [
    {'id': 'p-st', 'system_role_id': 'r-student', 'role_name': 'STUDENT'},
  ],
});
