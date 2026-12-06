import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/core/push/push_session.dart';
import 'package:study/core/realtime/realtime_session_cleanup.dart';
import 'package:study/data/bookmark_storage.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/data/local_data_owner.dart';
import 'package:study/features/auth/data/auth_api_client.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/dto/dto.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/data/oauth/oauth_browser.dart';
import 'package:study/features/auth/data/oauth/oauth_callback.dart';
import 'package:study/features/auth/data/oauth/oauth_login_exception.dart';
import 'package:study/features/auth/data/oauth/oauth_pkce.dart';
import 'package:study/features/auth/data/oauth/oauth_start_uri.dart';
import 'package:study/features/auth/data/select_role_error_code.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:study/features/student/data/contests/contest_draft_storage.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/search_history_storage.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthApiClient apiClient,
    required AuthStorage authStorage,
    required Dio dio,
    required BookmarkStorage bookmarkStorage,
    required LastAccessedCourseStorage lastAccessedStorage,
    required DailyGoalsStorage dailyGoalsStorage,
    required QuizResultStorage quizResultStorage,
    OAuthBrowser oauthBrowser = const FlutterWebAuth2Browser(),
    PkcePair Function()? pkceFactory,
  }) : _api = apiClient,
       _storage = authStorage,
       _dio = dio,
       _bookmarkStorage = bookmarkStorage,
       _lastAccessedStorage = lastAccessedStorage,
       _dailyGoalsStorage = dailyGoalsStorage,
       _quizResultStorage = quizResultStorage,
       _oauthBrowser = oauthBrowser,
       _pkceFactory = pkceFactory ?? PkcePair.generate;

  final AuthApiClient _api;
  final AuthStorage _storage;
  final Dio _dio;
  final BookmarkStorage _bookmarkStorage;
  final QuizResultStorage _quizResultStorage;
  final LastAccessedCourseStorage _lastAccessedStorage;
  final DailyGoalsStorage _dailyGoalsStorage;
  final OAuthBrowser _oauthBrowser;
  final PkcePair Function() _pkceFactory;

  // Chỉ 1 lượt OAuth mỗi lúc: chống đua 2 callback / bấm liên tục
  bool _oauthInFlight = false;

  // Xoá session + data local của user; mỗi storage try/catch riêng để không chặn nhau
  Future<void> _clearLocalUserData() async {
    final steps = <String, Future<void> Function()>{
      'auth': _storage.clearAll,
      'bookmarks': _bookmarkStorage.clear,
      'lastAccessed': _lastAccessedStorage.clear,
      'dailyGoals': _dailyGoalsStorage.clear,
      'quizResults': _quizResultStorage.clear,
      'searchHistory': SearchHistoryStorage.clearAll,
      'contestDrafts': ContestDraftStorage.clearAll,
      // Ngắt WS + nháp chat để không lọt sang tài khoản sau
      'realtime': clearRealtimeSession,
      // Huỷ token FCM trên máy: tài khoản cũ không nhận push nữa
      'push': clearPushSession,
      // Badge giỏ hàng không lọt sang tài khoản sau
      'commerce': clearCommerceSession,
    };
    for (final step in steps.entries) {
      try {
        await step.value();
      } catch (e) {
        AppLogger.w('Clear ${step.key} storage failed', e);
      }
    }
  }

  // Người đăng nhập khác chủ dữ liệu cục bộ → xoá phần không gắn user id
  // (hết phiên không xoá phần này để chính chủ đăng nhập lại không mất)
  Future<void> _clearPreviousOwnerData(String userId) async {
    try {
      await LocalDataOwner.claim(userId, _clearOwnerScopedData);
    } catch (e) {
      AppLogger.w('Claim local data owner failed', e);
    }
  }

  // true khi mọi bước xoá thành công
  Future<bool> _clearOwnerScopedData() async {
    final steps = <String, Future<void> Function()>{
      'bookmarks': _bookmarkStorage.clear,
      'lastAccessed': _lastAccessedStorage.clear,
      'dailyGoals': _dailyGoalsStorage.clear,
    };
    var ok = true;
    for (final step in steps.entries) {
      try {
        await step.value();
      } catch (e) {
        ok = false;
        AppLogger.w('Clear previous owner ${step.key} failed', e);
      }
    }
    return ok;
  }

  // API có thể trả về { data: {...} } hoặc trực tiếp {...}

  dynamic _extractData(dynamic responseData) {
    if (responseData is Map<String, dynamic> &&
        responseData.containsKey('data')) {
      return responseData['data'];
    }
    return responseData;
  }

  List<T> _parseList<T>(
    dynamic data,
    T Function(Map<String, dynamic>) fromJson, {
    List<String> possibleKeys = const [],
  }) {
    // Nếu data là List trực tiếp
    if (data is List<dynamic>) {
      return data.map((e) => fromJson(e as Map<String, dynamic>)).toList();
    }

    // Nếu data là Map, tìm list bên trong
    if (data is Map<String, dynamic>) {
      for (final key in possibleKeys) {
        if (data[key] is List<dynamic>) {
          return (data[key] as List<dynamic>)
              .map((e) => fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    }

    return [];
  }

  // PUBLIC APIs (không cần token)

  @override
  Future<void> registerRequest({
    required String email,
    required String password,
    required String confirmPassword,
    required String userName,
    String? fullName,
  }) async {
    final body = RegisterRequestDto(
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      userName: userName,
      fullName: fullName,
    );
    await _api.registerRequest(body.toJson());
  }

  @override
  Future<RegisterResponse> registerVerify({
    required String email,
    required String otp,
  }) async {
    final response = await _api.registerVerify(
      RegisterVerifyDto(email: email, otp: otp).toJson(),
    );
    final data = _extractData(response.data);

    // API có thể trả về { user: {...} } hoặc trực tiếp user data
    final userData = data is Map && data.containsKey('user')
        ? data['user']
        : data;
    return RegisterResponse.fromJson(userData as Map<String, dynamic>);
  }

  @override
  Future<LoginResponse> login({
    required String email,
    required String password,
    required DeviceInfoModel deviceInfo,
  }) async {
    final response = await _api.login(
      LoginRequestDto(
        email: email,
        password: password,
        deviceInfo: deviceInfo,
      ).toJson(),
    );

    return _handleLoginResponse(response.data, source: 'Login');
  }

  // Dùng chung cho /auth/login và /auth/oauth/exchange (cùng LoginResponseDto)
  Future<LoginResponse> _handleLoginResponse(
    dynamic body, {
    required String source,
  }) async {
    final data = _extractData(body) as Map<String, dynamic>;
    final loginResponse = LoginResponse.fromJson(data);
    AppLogger.auth(
      '$source completed=${loginResponse.completed}, hasToken=${loginResponse.accessToken != null}',
    );

    // Nếu login hoàn tất (1 role), lưu session
    if (loginResponse.completed && loginResponse.accessToken != null) {
      await saveSession(
        AuthResponse(
          accessToken: loginResponse.accessToken,
          refreshToken: loginResponse.refreshToken,
          user: loginResponse.user,
          activeRole: loginResponse.activeRole,
          entryContext: loginResponse.entryContext,
          currentDevice: loginResponse.currentDevice,
        ),
      );
    }

    return loginResponse;
  }

  @override
  Future<AuthResponse> selectRole({
    required String sessionToken,
    required String roleId,
    required String roleType,
    String? organizationId,
  }) async {
    final response = await _api.selectRole(
      SelectRoleDto(
        sessionToken: sessionToken,
        roleId: roleId,
        roleType: roleType,
        organizationId: organizationId,
      ).toJson(),
    );
    final data = _extractData(response.data) as Map<String, dynamic>;
    var authResponse = AuthResponse.fromJson(data);
    final activeRole = authResponse.activeRole;
    final accessToken = authResponse.accessToken;
    final refreshToken = authResponse.refreshToken;
    if (activeRole == null || accessToken == null || refreshToken == null) {
      throw _selectRoleFailure(
        response.response.requestOptions,
        SelectRoleErrorCode.incomplete,
      );
    }

    // Chỉ lưu token tạm để gọi API protected; profile/role lưu sau khi khớp
    await _storage.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    try {
      final activeProfile = await _resolveSelectedProfile(
        response: authResponse,
        activeRole: activeRole,
        requestedRoleId: roleId,
        requestedRoleType: roleType,
        requestedOrganizationId: organizationId,
      );
      if (activeProfile == null) {
        throw _selectRoleFailure(
          response.response.requestOptions,
          SelectRoleErrorCode.profileMismatch,
        );
      }
      AppLogger.auth(
        'selectRole: selected profile with roleName=${activeProfile.roleName}',
      );
      authResponse = authResponse.copyWith(activeProfile: activeProfile);

      // Response thiếu user thì fetch /auth/me
      if (authResponse.user == null) {
        authResponse = authResponse.copyWith(user: await getMe());
      }
    } catch (_) {
      // Rollback token tạm, không để session nửa vời trỏ sai role
      await clearSession();
      rethrow;
    }

    await saveSession(authResponse);
    return authResponse;
  }

  // Bọc Failure trong DioException để AuthErrorHandler đọc được message
  static DioException _selectRoleFailure(RequestOptions options, String code) =>
      DioException(
        requestOptions: options,
        // Không có message; UI map code sang l10n
        error: ServerFailure(code: code),
      );

  // Match profile theo active_role server; không khớp duy nhất → null
  Future<ProfileModel?> _resolveSelectedProfile({
    required AuthResponse response,
    required RoleModel activeRole,
    required String requestedRoleId,
    required String requestedRoleType,
    required String? requestedOrganizationId,
  }) async {
    // Server luôn trả active_role.type; lệch type đã chọn → reject
    if (activeRole.type != requestedRoleType) return null;

    if (requestedRoleType == 'organization') {
      return _orgProfileFromActiveRole(
        activeRole: activeRole,
        requestedRoleId: requestedRoleId,
        requestedOrganizationId: requestedOrganizationId,
      );
    }

    // System: active_role.id là UserSystemRole.ID (= profile.id)
    bool matches(ProfileModel p) =>
        p.organizationId == null &&
        (p.id == activeRole.id ||
            p.systemRoleId == activeRole.id ||
            p.systemRoleId == requestedRoleId) &&
        (activeRole.name.isEmpty || _sameRoleName(p.roleName, activeRole.name));

    final fromResponse = response.activeProfile;
    if (fromResponse != null && matches(fromResponse)) return fromResponse;

    final profiles = await getProfiles();
    AppLogger.auth('selectRole: fetched ${profiles.length} profiles');
    final matched = profiles.where(matches).toList();
    return matched.length == 1 ? matched.single : null;
  }

  // /me/profiles chỉ có system profile → org profile dựng từ active_role server đã xác nhận
  static ProfileModel? _orgProfileFromActiveRole({
    required RoleModel activeRole,
    required String requestedRoleId,
    required String? requestedOrganizationId,
  }) {
    final orgId = activeRole.organizationId;
    if (orgId == null ||
        orgId != requestedOrganizationId ||
        activeRole.id != requestedRoleId ||
        activeRole.name.isEmpty) {
      return null;
    }
    return ProfileModel(
      id: activeRole.id,
      type: 'organization',
      roleName: activeRole.name,
      displayName: activeRole.displayName,
      organizationId: orgId,
      organizationName: activeRole.organizationName,
    );
  }

  static bool _sameRoleName(String a, String b) =>
      a.isNotEmpty && a.toUpperCase() == b.toUpperCase();

  @override
  Future<List<RoleModel>> getSystemRoles() async {
    final response = await _api.getSystemRoles();
    final data = _extractData(response.data);

    return _parseList<RoleModel>(
      data,
      RoleModel.fromJson,
      possibleKeys: ['system_roles', 'roles', 'items'],
    );
  }

  @override
  Future<TokenPair> refreshToken() async {
    final rt = await _storage.getRefreshToken();
    final response = await _api.refreshToken(
      RefreshTokenDto(refreshToken: rt ?? '').toJson(),
    );
    final data = _extractData(response.data) as Map<String, dynamic>;
    final pair = TokenPair.fromJson(data);

    await _storage.saveTokens(
      accessToken: pair.accessToken,
      refreshToken: pair.refreshToken,
    );

    return pair;
  }

  @override
  Future<void> resetPasswordRequest({required String email}) async {
    await _api.resetPasswordRequest(
      ResetPasswordRequestDto(email: email).toJson(),
    );
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _api.resetPassword(
      ResetPasswordDto(
        email: email,
        otp: otp,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      ).toJson(),
    );
  }

  // PROTECTED APIs (cần token)

  @override
  Future<UserModel> getMe() async {
    final response = await _api.getMe();
    final data = _extractData(response.data) as Map<String, dynamic>;
    return UserModel.fromJson(data);
  }

  @override
  Future<UserModel> updateMe({
    String? username,
    String? fullName,
    String? phone,
    String? dateOfBirth,
    String? bio,
    String? avatarUrl,
  }) async {
    final body = <String, dynamic>{};
    if (username != null) body['username'] = username;
    if (fullName != null) body['full_name'] = fullName;
    if (phone != null) body['phone'] = phone;
    if (dateOfBirth != null) body['date_of_birth'] = dateOfBirth;
    if (bio != null) body['bio'] = bio;
    if (avatarUrl != null) body['avatar_url'] = avatarUrl;

    final response = await _api.updateMe(body);
    final data = _extractData(response.data) as Map<String, dynamic>;
    final user = UserModel.fromJson(data);

    await _storage.saveUser(user);
    return user;
  }

  @override
  Future<List<RoleModel>> getMyRoles() async {
    final response = await _api.getMyRoles();
    final data = _extractData(response.data);

    return _parseList<RoleModel>(
      data,
      RoleModel.fromJson,
      possibleKeys: ['roles', 'items'],
    );
  }

  @override
  Future<AuthResponse> switchRole({
    required String roleId,
    required String roleType,
    String? organizationId,
  }) async {
    final response = await _api.switchRole(
      SwitchRoleDto(
        roleId: roleId,
        roleType: roleType,
        organizationId: organizationId,
      ).toJson(),
    );
    final data = _extractData(response.data) as Map<String, dynamic>;
    var authResponse = AuthResponse.fromJson(data);

    // Lưu tokens trước
    await saveSession(authResponse);

    // API switch-role không trả về user, cần fetch
    if (authResponse.user == null && authResponse.accessToken != null) {
      try {
        final user = await getMe();
        authResponse = authResponse.copyWith(user: user);
      } catch (e, stackTrace) {
        AppLogger.w('switchRole: failed to fetch user', e);
        AppLogger.d('switchRole user fetch stackTrace', stackTrace);
      }
    }

    // Fetch full profile data để có role_name
    // API switch-role có thể trả về active_profile không đầy đủ
    try {
      final profiles = await getProfiles();
      AppLogger.auth('switchRole: fetched ${profiles.length} profiles');
      for (final p in profiles) {
        AppLogger.auth(
          'Profile: id=${p.id}, systemRoleId=${p.systemRoleId}, '
          'roleName=${p.roleName}',
        );
      }
      // Tìm profile đang active (match với roleId hoặc systemRoleId)
      final activeProfile = profiles.firstWhere(
        (p) => p.systemRoleId == roleId || p.id == roleId,
        orElse: () =>
            profiles.isNotEmpty ? profiles.first : authResponse.activeProfile!,
      );
      AppLogger.auth(
        'Selected activeProfile: roleName=${activeProfile.roleName}',
      );
      authResponse = authResponse.copyWith(activeProfile: activeProfile);
    } catch (e) {
      AppLogger.w('Error fetching profiles during switchRole', e);
    }

    await saveSession(authResponse);
    return authResponse;
  }

  @override
  Future<List<ProfileModel>> getProfiles() async {
    final response = await _api.getProfiles();
    final data = _extractData(response.data);

    return _parseList<ProfileModel>(
      data,
      ProfileModel.fromJson,
      possibleKeys: ['profiles', 'items'],
    );
  }

  @override
  Future<ProfileModel> createProfile({required String systemRoleId}) async {
    final response = await _api.createProfile(
      CreateProfileDto(systemRoleId: systemRoleId).toJson(),
    );
    final data = _extractData(response.data) as Map<String, dynamic>;

    // API trả về { profile: {...}, profiles: [...] }
    if (data.containsKey('profile')) {
      return ProfileModel.fromJson(data['profile'] as Map<String, dynamic>);
    }
    return ProfileModel.fromJson(data);
  }

  @override
  Future<void> deleteProfile({required String profileId}) async {
    await _api.deleteProfile(profileId);
  }

  @override
  Future<List<DeviceModel>> getDevices() async {
    final response = await _api.getDevices();
    final data = _extractData(response.data);

    return _parseList<DeviceModel>(
      data,
      DeviceModel.fromJson,
      possibleKeys: ['devices', 'items'],
    );
  }

  @override
  Future<void> logout() async {
    // Huỷ token push trên backend khi còn phiên đăng nhập
    await unregisterPushDevice();
    try {
      await _api.logout();
    } finally {
      await _clearLocalUserData();
    }
  }

  @override
  Future<void> logoutAll() async {
    // Huỷ token push trên backend khi còn phiên đăng nhập
    await unregisterPushDevice();
    try {
      await _api.logoutAll();
    } finally {
      await _clearLocalUserData();
    }
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
    required DeviceInfoModel deviceInfo,
    bool revokeOthers = false,
  }) async {
    await _api.changePassword({
      'old_password': oldPassword,
      'new_password': newPassword,
      'confirm_password': confirmPassword,
      'device_info': deviceInfo.toJson(),
      'revoke_others': revokeOthers,
    });
  }

  @override
  Future<void> deleteAccount({String? password, String? otp}) async {
    await _api.deleteAccount({
      if (password != null && password.isNotEmpty) 'password': password,
      if (otp != null && otp.isNotEmpty) 'otp': otp,
    });
    await _clearLocalUserData();
  }

  @override
  Future<int> requestDeleteAccountOtp() async {
    final response = await _api.requestDeleteAccountOtp();
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    final seconds = data is Map ? data['expires_in_seconds'] : null;
    // Backend hiện cố định 300s (otpTTL)
    return seconds is int && seconds > 0 ? seconds : 300;
  }

  @override
  Future<List<LinkedAccountModel>> getLinkedAccounts() async {
    final response = await _api.getLinkedAccounts();
    final data = _extractData(response.data);

    return _parseList<LinkedAccountModel>(
      data,
      LinkedAccountModel.fromJson,
      possibleKeys: ['accounts', 'linked_accounts', 'items'],
    );
  }

  @override
  Future<void> unlinkAccount({required String provider}) async {
    await _api.unlinkAccount(provider);
  }

  @override
  Future<List<UserModel>> getChildren({int page = 1, int pageSize = 50}) async {
    final response = await _api.getChildren(page: page, pageSize: pageSize);
    final data = _extractData(response.data);

    return _parseList<UserModel>(
      data,
      UserModel.fromJson,
      possibleKeys: ['children', 'items'],
    );
  }

  @override
  Future<List<OrganizationModel>> getMyOrganizations({
    int page = 1,
    int pageSize = 10,
  }) async {
    final response = await _api.getMyOrganizations(
      page: page,
      pageSize: pageSize,
    );
    final data = _extractData(response.data);

    return _parseList<OrganizationModel>(
      data,
      OrganizationModel.fromJson,
      possibleKeys: ['organizations', 'items'],
    );
  }

  // OAuth APIs

  @override
  Future<LoginResponse> loginWithOAuth({
    required String provider,
    required DeviceInfoModel deviceInfo,
  }) async {
    if (!OAuthMobileConfig.providers.contains(provider)) {
      throw ArgumentError.value(provider, 'provider');
    }
    if (_oauthInFlight) {
      throw const OAuthLoginException(OAuthLoginFailureReason.inProgress);
    }
    _oauthInFlight = true;
    try {
      // verifier chỉ nằm trong biến cục bộ của lượt này, hết hàm là bỏ
      final pkce = _pkceFactory();
      final callbackUrl = await _openOAuthBrowser(
        buildOAuthStartUri(
          baseUrl: _dio.options.baseUrl,
          provider: provider,
          codeChallenge: pkce.challenge,
          deviceInfo: deviceInfo,
        ),
      );
      final code = switch (parseOAuthCallback(callbackUrl)) {
        OAuthCallbackCode(:final code) => code,
        OAuthCallbackError(:final code) => throw OAuthLoginException(
          OAuthLoginFailureReason.callbackError,
          callbackError: code,
        ),
        OAuthCallbackInvalid() => throw const OAuthLoginException(
          OAuthLoginFailureReason.invalidCallback,
        ),
      };
      AppLogger.auth('OAuth $provider callback received, exchanging');
      return await _exchangeOAuthCode(code: code, verifier: pkce.verifier);
    } finally {
      _oauthInFlight = false;
    }
  }

  Future<String> _openOAuthBrowser(Uri url) async {
    try {
      return await _oauthBrowser.authenticate(
        url: url,
        callbackScheme: OAuthMobileConfig.scheme,
      );
    } on OAuthBrowserCancelled {
      throw const OAuthLoginException(OAuthLoginFailureReason.cancelled);
    } on OAuthBrowserUnavailable {
      throw const OAuthLoginException(
        OAuthLoginFailureReason.browserUnavailable,
      );
    }
  }

  // redirect_uri phải trùng đúng URI đã gửi lúc bắt đầu (backend so khớp chính xác)
  Future<LoginResponse> _exchangeOAuthCode({
    required String code,
    required String verifier,
  }) async {
    try {
      final response = await _api.exchangeOAuthCode({
        'code': code,
        'code_verifier': verifier,
        'redirect_uri': OAuthMobileConfig.redirectUri,
      });
      return await _handleLoginResponse(response.data, source: 'OAuth');
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;
      final errCode = body is Map ? body['code'] : null;
      if (status == 400 && errCode == 'ERR_OAUTH_INVALID_GRANT') {
        throw const OAuthLoginException(OAuthLoginFailureReason.invalidGrant);
      }
      if (status == 401 && errCode == 'ACCOUNT_LOCKED') {
        throw const OAuthLoginException(OAuthLoginFailureReason.accountLocked);
      }
      if (status == 429) {
        throw const OAuthLoginException(OAuthLoginFailureReason.rateLimited);
      }
      rethrow;
    }
  }

  @override
  Future<void> linkOAuthAccount({
    required String provider,
    required String code,
  }) async {
    await _api.linkAccount(provider, {'code': code});
  }

  // LOCAL STORAGE

  @override
  Future<void> saveSession(AuthResponse response) async {
    if (response.accessToken != null && response.refreshToken != null) {
      await _storage.saveTokens(
        accessToken: response.accessToken!,
        refreshToken: response.refreshToken!,
      );
    }
    if (response.user != null) {
      await _storage.saveUser(response.user!);
      await _clearPreviousOwnerData(response.user!.id);
    }
    if (response.activeRole != null) {
      await _storage.saveActiveRole(response.activeRole!);
    }
    await _storage.saveActiveOrg(response.activeOrg);
    if (response.activeProfile != null) {
      await _storage.saveActiveProfile(response.activeProfile!);
    }
  }

  @override
  Future<bool> isLoggedIn() => _storage.hasToken();

  @override
  Future<UserModel?> getSavedUser() => _storage.getUser();

  @override
  Future<ProfileModel?> getSavedProfile() => _storage.getActiveProfile();

  @override
  Future<RoleModel?> getSavedRole() => _storage.getActiveRole();

  @override
  // Session hết hạn: xoá auth + quiz results (sensitive), giữ bookmark/goals
  Future<void> clearSession() async {
    // Clear cả hai độc lập, không để một cái fail chặn cái kia
    final steps = <String, Future<void> Function()>{
      'auth': _storage.clearAll,
      'quizResults': _quizResultStorage.clear,
      // Lịch sử tìm kiếm không được sót sang tài khoản sau
      'searchHistory': SearchHistoryStorage.clearAll,
      'contestDrafts': ContestDraftStorage.clearAll,
      // Ngắt WS + nháp chat để không lọt sang tài khoản sau
      'realtime': clearRealtimeSession,
      // Huỷ token FCM trên máy: tài khoản cũ không nhận push nữa
      'push': clearPushSession,
      // Badge giỏ hàng không lọt sang tài khoản sau
      'commerce': clearCommerceSession,
    };
    for (final step in steps.entries) {
      try {
        await step.value();
      } catch (e) {
        AppLogger.w('Clear ${step.key} on session expiry failed', e);
      }
    }
  }

  @override
  Future<String> uploadFile(String filePath) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/upload',
      data: formData,
    );
    final data = _extractData(response.data);
    // API trả về { url: "..." } hoặc { data: { url: "..." } }
    if (data is Map<String, dynamic>) {
      return data['url'] as String? ?? '';
    }
    return '';
  }
}
