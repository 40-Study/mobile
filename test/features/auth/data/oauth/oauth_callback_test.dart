// OAuth mobile — parse deep link com.duong.fortystudy://oauth/callback và URL bắt đầu luồng.
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/data/oauth/oauth_callback.dart';
import 'package:study/features/auth/data/oauth/oauth_start_uri.dart';

const _code = 'Zm9vYmFyYmF6cXV4MTIzNDU2Nzg5MGFiY2RlZmdoaWpr';

void main() {
  group('parseOAuthCallback', () {
    test('redirect uri matches backend default allowlist', () {
      expect(
        OAuthMobileConfig.redirectUri,
        'com.duong.fortystudy://oauth/callback',
      );
    });

    test('returns code on success', () {
      final r = parseOAuthCallback(
        'com.duong.fortystudy://oauth/callback?code=$_code',
      );
      expect(r, isA<OAuthCallbackCode>());
      expect((r as OAuthCallbackCode).code, _code);
    });

    test('returns error code', () {
      for (final code in [
        'access_denied',
        'invalid_request',
        'link_unsupported',
        'unsupported_provider',
        'invalid_state',
        'provider_error',
        'account_not_verified',
        'email_required',
        'email_unverified',
        'account_disabled',
        'server_error',
      ]) {
        final r = parseOAuthCallback(
          'com.duong.fortystudy://oauth/callback?error=$code',
        );
        expect(r, isA<OAuthCallbackError>(), reason: code);
        expect((r as OAuthCallbackError).code, code);
      }
    });

    test('error wins over code', () {
      final r = parseOAuthCallback(
        'com.duong.fortystudy://oauth/callback?error=server_error&code=$_code',
      );
      expect(r, isA<OAuthCallbackError>());
    });

    test('rejects wrong scheme/host/path', () {
      for (final url in [
        'https://oauth/callback?code=$_code',
        'com.evil.app://oauth/callback?code=$_code',
        'com.duong.fortystudy://evil/callback?code=$_code',
        'com.duong.fortystudy://oauth/other?code=$_code',
        'com.duong.fortystudy://oauth/callback/extra?code=$_code',
        'com.duong.fortystudy://user@oauth/callback?code=$_code',
        'com.duong.fortystudy://oauth:8080/callback?code=$_code',
      ]) {
        expect(
          parseOAuthCallback(url),
          isA<OAuthCallbackInvalid>(),
          reason: url,
        );
      }
    });

    test('rejects missing, empty, duplicated or malformed code', () {
      for (final url in [
        'com.duong.fortystudy://oauth/callback',
        'com.duong.fortystudy://oauth/callback?code=',
        'com.duong.fortystudy://oauth/callback?code=a&code=b',
        'com.duong.fortystudy://oauth/callback?code=%3Cscript%3E',
        'com.duong.fortystudy://oauth/callback?error=%3Cb%3EHi',
        'not a url %%%',
      ]) {
        expect(
          parseOAuthCallback(url),
          isA<OAuthCallbackInvalid>(),
          reason: url,
        );
      }
    });

    test('toString does not leak code', () {
      expect(const OAuthCallbackCode(_code).toString(), isNot(contains(_code)));
    });
  });

  group('buildOAuthStartUri', () {
    const device = DeviceInfoModel(
      deviceId: '0190f0a1-0000-4000-8000-000000000001',
      deviceName: 'Android Device',
      os: 'android',
    );

    test('builds GET /api/auth/oauth/{provider} with PKCE + device params', () {
      final uri = buildOAuthStartUri(
        baseUrl: 'https://api.example.com/',
        provider: 'google',
        codeChallenge: 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
        deviceInfo: device,
      );

      expect(uri.scheme, 'https');
      expect(uri.host, 'api.example.com');
      expect(uri.path, '/api/auth/oauth/google');
      expect(uri.queryParameters, {
        'redirect_uri': 'com.duong.fortystudy://oauth/callback',
        'code_challenge': 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
        'code_challenge_method': 'S256',
        'device_id': device.deviceId,
        'device_name': 'Android Device',
        'os': 'android',
      });
      // redirect_uri phải được URL-encode
      expect(
        uri.toString(),
        contains('com.duong.fortystudy%3A%2F%2Foauth%2Fcallback'),
      );
    });

    test('truncates device_name to 100 bytes and os to 50 bytes', () {
      final uri = buildOAuthStartUri(
        baseUrl: 'http://10.0.2.2:8080',
        provider: 'github',
        codeChallenge: 'c' * 43,
        deviceInfo: DeviceInfoModel(
          deviceId: 'not-a-uuid',
          deviceName: 'Đ' * 80,
          os:
              'Linux 5.10.43-android12-9-00001-g2b5a7f6 '
              '#1 SMP PREEMPT Mon Jan 1',
        ),
      );
      final q = uri.queryParameters;
      expect(uri.path, '/api/auth/oauth/github');
      expect(q.containsKey('device_id'), isFalse);
      expect(truncateUtf8(q['device_name']!, 100), q['device_name']);
      expect(q['device_name']!.length, 50); // 'Đ' = 2 byte
      expect(q['os']!.length, 50);
    });
  });
}
