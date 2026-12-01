import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/utils/server_file_url.dart';

void main() {
  group('safeServerFileUri', () {
    test('should accept https in any build', () {
      expect(
        safeServerFileUri('https://cdn.example.test/a.png?X-Amz-Signature=x'),
        isNotNull,
      );
      expect(
        safeServerFileUri(
          'https://cdn.example.test/a.png',
          allowInsecure: false,
        ),
        isNotNull,
      );
    });

    test('should accept http only when insecure is allowed (dev MinIO)', () {
      const url = 'http://192.168.1.10:9000/messages/a.png';
      expect(safeServerFileUri(url, allowInsecure: true), isNotNull);
      expect(safeServerFileUri(url, allowInsecure: false), isNull);
    });

    test('should reject other schemes, userinfo and empty host', () {
      for (final raw in [
        null,
        '',
        'javascript:alert(1)',
        'file:///etc/passwd',
        'https://user:pass@cdn.example.test/a.png',
        'https:///a.png',
      ]) {
        expect(
          safeServerFileUri(raw, allowInsecure: true),
          isNull,
          reason: raw,
        );
      }
    });
  });
}
