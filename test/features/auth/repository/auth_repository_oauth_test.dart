// OAuth mobile — AuthRepositoryImpl.loginWithOAuth: PKCE + trình duyệt + POST /api/auth/oauth/exchange.
import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/data/bookmark_storage.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/data/auth_api_client.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/data/oauth/oauth_browser.dart';
import 'package:study/features/auth/data/oauth/oauth_login_exception.dart';
import 'package:study/features/auth/data/oauth/oauth_pkce.dart';
import 'package:study/features/auth/repository/auth_repository_impl.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';

class _Api extends Mock implements AuthApiClient {}

class _AuthStorage extends Mock implements AuthStorage {}

class _Bookmarks extends Mock implements BookmarkStorage {}

class _LastAccessed extends Mock implements LastAccessedCourseStorage {}

class _Goals extends Mock implements DailyGoalsStorage {}

class _QuizResults extends Mock implements QuizResultStorage {}

class _Browser extends Mock implements OAuthBrowser {}

HttpResponse<dynamic> _http(Object? data) => HttpResponse<dynamic>(
  data,
  Response<dynamic>(requestOptions: RequestOptions(), data: data),
);

DioException _dioError(int status, Object? body) {
  final req = RequestOptions(path: '/api/auth/oauth/exchange');
  return DioException(
    requestOptions: req,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: req,
      statusCode: status,
      data: body,
    ),
  );
}

const _device = DeviceInfoModel(
  deviceId: '0190f0a1-0000-4000-8000-000000000001',
  deviceName: 'Android Device',
  os: 'android',
);
const _verifier = 'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';
const _challenge = 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM';
const _code = 'one-time-code_123';
const _callback = 'com.duong.fortystudy://oauth/callback?code=$_code';

void main() {
  setUpAll(() {
    registerFallbackValue(const UserModel(id: 'x'));
    registerFallbackValue(const RoleModel(id: 'x', name: 'x'));
    registerFallbackValue(Uri());
    registerFallbackValue(<String, dynamic>{});
  });

  late _Api api;
  late _AuthStorage storage;
  late _Browser browser;
  late AuthRepositoryImpl repo;

  void stubBrowser(String result) {
    when(
      () => browser.authenticate(
        url: any(named: 'url'),
        callbackScheme: any(named: 'callbackScheme'),
      ),
    ).thenAnswer((_) async => result);
  }

  void stubExchange(Map<String, dynamic> data) {
    when(() => api.exchangeOAuthCode(any())).thenAnswer(
      (_) async => _http({'message': 'Login successful', 'data': data}),
    );
  }

  setUp(() {
    api = _Api();
    storage = _AuthStorage();
    browser = _Browser();
    when(
      () => storage.saveTokens(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
      ),
    ).thenAnswer((_) async {});
    when(() => storage.saveUser(any())).thenAnswer((_) async {});
    when(() => storage.saveActiveRole(any())).thenAnswer((_) async {});
    when(() => storage.saveActiveOrg(any())).thenAnswer((_) async {});
    repo = AuthRepositoryImpl(
      apiClient: api,
      authStorage: storage,
      dio: Dio(BaseOptions(baseUrl: 'https://api.example.com')),
      bookmarkStorage: _Bookmarks(),
      lastAccessedStorage: _LastAccessed(),
      dailyGoalsStorage: _Goals(),
      quizResultStorage: _QuizResults(),
      oauthBrowser: browser,
      pkceFactory: () => PkcePair.generate(random: _RfcRandom()),
    );
  });

  test('opens system browser with PKCE start url and custom scheme', () async {
    stubBrowser(_callback);
    stubExchange({
      'completed': false,
      'session_token': 's',
      'roles': <Object>[],
    });

    await repo.loginWithOAuth(provider: 'facebook', deviceInfo: _device);

    final captured = verify(
      () => browser.authenticate(
        url: captureAny(named: 'url'),
        callbackScheme: captureAny(named: 'callbackScheme'),
      ),
    ).captured;
    final url = captured[0] as Uri;
    expect(captured[1], 'com.duong.fortystudy');
    expect(
      url.toString(),
      startsWith('https://api.example.com/api/auth/oauth/facebook?'),
    );
    expect(url.queryParameters['code_challenge'], _challenge);
    expect(url.queryParameters['code_challenge_method'], 'S256');
    expect(
      url.queryParameters['redirect_uri'],
      'com.duong.fortystudy://oauth/callback',
    );
    expect(url.queryParameters['device_id'], _device.deviceId);
    // verifier không bao giờ đi qua trình duyệt
    expect(url.toString(), isNot(contains(_verifier)));
  });

  test(
    'completed: exchanges with same verifier + redirect_uri, saves tokens',
    () async {
      stubBrowser(_callback);
      stubExchange({
        'completed': true,
        'access_token': 'at',
        'refresh_token': 'rt',
        'user': {'id': 'u1'},
        'active_role': {'id': 'r1', 'name': 'STUDENT', 'type': 'system'},
      });

      final res = await repo.loginWithOAuth(
        provider: 'google',
        deviceInfo: _device,
      );

      expect(res.completed, isTrue);
      final body = verify(
        () => api.exchangeOAuthCode(captureAny()),
      ).captured.single;
      expect(body, {
        'code': _code,
        'code_verifier': _verifier,
        'redirect_uri': 'com.duong.fortystudy://oauth/callback',
      });
      verify(
        () => storage.saveTokens(accessToken: 'at', refreshToken: 'rt'),
      ).called(1);
    },
  );

  test('multi-role: returns session_token + roles, no tokens saved', () async {
    stubBrowser(_callback);
    stubExchange({
      'completed': false,
      'session_token': 'sess',
      'roles': [
        {'id': 'r1', 'name': 'STUDENT', 'type': 'system'},
        {'id': 'r2', 'name': 'PARENT', 'type': 'system'},
      ],
    });

    final res = await repo.loginWithOAuth(
      provider: 'google',
      deviceInfo: _device,
    );

    expect(res.sessionToken, 'sess');
    expect(res.roles, hasLength(2));
    verifyNever(
      () => storage.saveTokens(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
      ),
    );
  });

  test('needs_role_registration: session_token without roles', () async {
    stubBrowser(_callback);
    stubExchange({
      'completed': false,
      'needs_role_registration': true,
      'session_token': 'sess',
      'user': {'id': 'u-new'},
    });

    final res = await repo.loginWithOAuth(
      provider: 'github',
      deviceInfo: _device,
    );

    expect(res.sessionToken, 'sess');
    expect(res.roles, isEmpty);
    expect(res.completed, isFalse);
  });

  test('user closes browser → cancelled, no exchange', () async {
    when(
      () => browser.authenticate(
        url: any(named: 'url'),
        callbackScheme: any(named: 'callbackScheme'),
      ),
    ).thenThrow(const OAuthBrowserCancelled());

    await expectLater(
      repo.loginWithOAuth(provider: 'google', deviceInfo: _device),
      throwsA(
        isA<OAuthLoginException>().having(
          (e) => e.reason,
          'reason',
          OAuthLoginFailureReason.cancelled,
        ),
      ),
    );
    verifyNever(() => api.exchangeOAuthCode(any()));
  });

  test('callback ?error=<code> → callbackError, no exchange', () async {
    stubBrowser('com.duong.fortystudy://oauth/callback?error=email_unverified');

    await expectLater(
      repo.loginWithOAuth(provider: 'google', deviceInfo: _device),
      throwsA(
        isA<OAuthLoginException>()
            .having(
              (e) => e.reason,
              'reason',
              OAuthLoginFailureReason.callbackError,
            )
            .having((e) => e.callbackError, 'code', 'email_unverified'),
      ),
    );
    verifyNever(() => api.exchangeOAuthCode(any()));
  });

  test('callback on foreign host → invalidCallback, no exchange', () async {
    stubBrowser('com.duong.fortystudy://evil/callback?code=$_code');

    await expectLater(
      repo.loginWithOAuth(provider: 'google', deviceInfo: _device),
      throwsA(
        isA<OAuthLoginException>().having(
          (e) => e.reason,
          'reason',
          OAuthLoginFailureReason.invalidCallback,
        ),
      ),
    );
    verifyNever(() => api.exchangeOAuthCode(any()));
  });

  test('400 ERR_OAUTH_INVALID_GRANT → invalidGrant', () async {
    stubBrowser(_callback);
    when(() => api.exchangeOAuthCode(any())).thenThrow(
      _dioError(400, {'code': 'ERR_OAUTH_INVALID_GRANT', 'message': 'x'}),
    );

    await expectLater(
      repo.loginWithOAuth(provider: 'google', deviceInfo: _device),
      throwsA(
        isA<OAuthLoginException>().having(
          (e) => e.reason,
          'reason',
          OAuthLoginFailureReason.invalidGrant,
        ),
      ),
    );
  });

  test('401 ACCOUNT_LOCKED → accountLocked; 429 → rateLimited', () async {
    stubBrowser(_callback);
    when(
      () => api.exchangeOAuthCode(any()),
    ).thenThrow(_dioError(401, {'code': 'ACCOUNT_LOCKED', 'message': 'x'}));
    await expectLater(
      repo.loginWithOAuth(provider: 'google', deviceInfo: _device),
      throwsA(
        isA<OAuthLoginException>().having(
          (e) => e.reason,
          'reason',
          OAuthLoginFailureReason.accountLocked,
        ),
      ),
    );

    when(() => api.exchangeOAuthCode(any())).thenThrow(_dioError(429, null));
    await expectLater(
      repo.loginWithOAuth(provider: 'google', deviceInfo: _device),
      throwsA(
        isA<OAuthLoginException>().having(
          (e) => e.reason,
          'reason',
          OAuthLoginFailureReason.rateLimited,
        ),
      ),
    );
  });

  test('500 rethrows DioException for generic network handling', () async {
    stubBrowser(_callback);
    when(() => api.exchangeOAuthCode(any())).thenThrow(_dioError(500, null));

    await expectLater(
      repo.loginWithOAuth(provider: 'google', deviceInfo: _device),
      throwsA(isA<DioException>()),
    );
  });

  test(
    'second concurrent login is rejected while first is in flight',
    () async {
      final pending = Completer<String>();
      when(
        () => browser.authenticate(
          url: any(named: 'url'),
          callbackScheme: any(named: 'callbackScheme'),
        ),
      ).thenAnswer((_) => pending.future);
      stubExchange({'completed': false, 'session_token': 's'});

      final first = repo.loginWithOAuth(
        provider: 'google',
        deviceInfo: _device,
      );
      await expectLater(
        repo.loginWithOAuth(provider: 'google', deviceInfo: _device),
        throwsA(
          isA<OAuthLoginException>().having(
            (e) => e.reason,
            'reason',
            OAuthLoginFailureReason.inProgress,
          ),
        ),
      );
      pending.complete(_callback);
      await first;
      verify(() => api.exchangeOAuthCode(any())).called(1);

      // Xong lượt trước thì được đăng nhập lại
      stubBrowser(_callback);
      await repo.loginWithOAuth(provider: 'google', deviceInfo: _device);
    },
  );

  test('unknown provider is rejected before opening browser', () async {
    await expectLater(
      repo.loginWithOAuth(provider: 'twitter', deviceInfo: _device),
      throwsArgumentError,
    );
    verifyNever(
      () => browser.authenticate(
        url: any(named: 'url'),
        callbackScheme: any(named: 'callbackScheme'),
      ),
    );
  });
}

// Random cho ra 32 byte của RFC 7636 Appendix B → verifier/challenge cố định
class _RfcRandom implements Random {
  static const _octets = [
    116,
    24,
    223,
    180,
    151,
    153,
    224,
    37,
    79,
    250,
    96,
    125,
    216,
    173,
    187,
    186, //
    22, 212, 37, 77, 105, 214, 191, 240, 91, 88, 5, 88, 83, 132, 141, 121,
  ];
  var _i = 0;

  @override
  int nextInt(int max) => _octets[_i++ % _octets.length];

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  double nextDouble() => throw UnimplementedError();
}
