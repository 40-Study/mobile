import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';

AuthAuthenticated _authAs(String role) => AuthAuthenticated(
  user: const UserModel(id: 'me'),
  activeProfile: ProfileModel(id: 'p', roleName: role),
);

void main() {
  group('AuthAuthenticated role flags', () {
    test('should treat only SYSTEM_ADMIN as system admin', () {
      expect(_authAs('SYSTEM_ADMIN').isAdmin, isTrue);
      expect(_authAs('system_admin').isAdmin, isTrue);
      for (final role in ['ORG_ADMIN', 'ADMIN', 'ORG_OWNER', 'STUDENT']) {
        expect(_authAs(role).isAdmin, isFalse, reason: role);
      }
    });

    test('should treat only ORG_OWNER as organization owner', () {
      expect(_authAs('ORG_OWNER').isOrganizationOwner, isTrue);
      for (final role in [
        'ORG_ADMIN',
        'ORG_ACADEMIC',
        'ORG_ACCOUNTANT',
        'ORG_TEACHER',
        'ORG_STUDENT',
        'SYSTEM_ADMIN',
      ]) {
        expect(_authAs(role).isOrganizationOwner, isFalse, reason: role);
      }
    });

    test('should treat only STUDENT/ORG_STUDENT as student', () {
      expect(_authAs('STUDENT').isStudent, isTrue);
      expect(_authAs('ORG_STUDENT').isStudent, isTrue);
      for (final role in ['STUDENT_ADMIN', 'ORG_ADMIN', 'TEACHER']) {
        expect(_authAs(role).isStudent, isFalse, reason: role);
      }
    });
  });
}
