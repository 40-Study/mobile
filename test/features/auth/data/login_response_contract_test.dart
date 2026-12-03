import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/data/models/login_response.dart';

// Shape từ backend `userResponseFromModel` (auth_user_response.go): login trả đủ hồ sơ như /auth/me
void main() {
  group('LoginResponse contract', () {
    test('should parse full user profile from completed login', () {
      final response = LoginResponse.fromJson({
        'completed': true,
        'access_token': 'at',
        'refresh_token': 'rt',
        'user': {
          'id': '550e8400-e29b-41d4-a716-446655440000',
          'username': 'student123',
          'email': 'student@example.com',
          'full_name': 'Nguyễn Văn A',
          'avatar_url': 'https://example.com/a.jpg',
          'date_of_birth': '2005-01-01',
          'bio': 'Sinh viên',
          'is_active': true,
          'created_at': '2023-01-01T00:00:00Z',
        },
        'active_role': {'id': 'r1', 'type': 'system', 'name': 'STUDENT'},
      });

      final user = response.user!;
      expect(user.fullName, 'Nguyễn Văn A');
      expect(user.avatarUrl, 'https://example.com/a.jpg');
      expect(user.bio, 'Sinh viên');
      expect(user.dateOfBirth, '2005-01-01');
    });

    test('should parse user profile when role registration is needed', () {
      final response = LoginResponse.fromJson({
        'completed': false,
        'session_token': 'st',
        'needs_role_registration': true,
        'user': {
          'id': 'u1',
          'username': 'newbie',
          'email': 'n@example.com',
          'full_name': 'Trần B',
          'is_active': true,
          'created_at': '2026-12-01T00:00:00Z',
        },
      });

      expect(response.completed, isFalse);
      expect(response.user?.fullName, 'Trần B');
    });
  });
}
