import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/utils/uuid.dart';

void main() {
  group('isUuid', () {
    test('should accept trimmed uuid and reject others', () {
      expect(isUuid(' 11111111-1111-4111-8111-111111111111 '), isTrue);
      expect(isUuid('mock_1_minh_1'), isFalse);
      expect(isUuid(''), isFalse);
      expect(isUuid(null), isFalse);
    });
  });
}
