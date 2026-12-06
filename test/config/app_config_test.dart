import 'package:flutter_test/flutter_test.dart';
import 'package:study/config/app_config.dart';
import 'package:study/config/env.dart';

void main() {
  group('validateReleaseBaseUrl', () {
    test('should accept https URL in release', () {
      expect(
        () => validateReleaseBaseUrl(
          'https://api.fortex.example',
          isRelease: true,
        ),
        returnsNormally,
      );
    });

    test('should accept upper-case HTTPS scheme in release', () {
      expect(
        () => validateReleaseBaseUrl(
          'HTTPS://api.fortex.example',
          isRelease: true,
        ),
        returnsNormally,
      );
    });

    for (final url in [
      'http://api.fortex.example',
      'http://127.0.0.1:5000',
      'ws://api.fortex.example',
      'api.fortex.example',
      'https://',
      'https:// x',
      'https:///path',
      'https://api fortex.example',
      '',
      '   ',
    ]) {
      test('should throw StateError for "$url" in release', () {
        expect(
          () => validateReleaseBaseUrl(url, isRelease: true),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              contains('https://'),
            ),
          ),
        );
      });
    }

    test('should not block http in dev/qa', () {
      expect(
        () => validateReleaseBaseUrl('http://127.0.0.1:5000', isRelease: false),
        returnsNormally,
      );
      expect(
        () => validateReleaseBaseUrl('', isRelease: false),
        returnsNormally,
      );
    });
  });

  group('requiresHttpsBaseUrl', () {
    test('should require https for release build type', () {
      expect(
        requiresHttpsBaseUrl(isReleaseBuildType: true, flavor: null),
        isTrue,
      );
      expect(
        requiresHttpsBaseUrl(isReleaseBuildType: true, flavor: 'dev'),
        isTrue,
      );
    });

    test('should require https for prod flavor even with ENV dev/qa', () {
      expect(
        requiresHttpsBaseUrl(isReleaseBuildType: false, flavor: 'prod'),
        isTrue,
      );
    });

    test('should not require https for dev/qa flavor', () {
      for (final flavor in [null, 'dev', 'qa']) {
        expect(
          requiresHttpsBaseUrl(isReleaseBuildType: false, flavor: flavor),
          isFalse,
          reason: 'flavor=$flavor',
        );
      }
    });
  });

  group('AppConfig', () {
    test('should read base URL from build-time Env by default', () {
      const config = AppConfig();

      expect(config.url, Env.baseUrl);
    });

    test('should use injected base URL', () {
      const config = AppConfig(baseUrl: 'http://flow.invalid');

      expect(config.url, 'http://flow.invalid');
    });
  });
}
