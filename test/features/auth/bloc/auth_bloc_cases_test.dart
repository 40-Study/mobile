// T1 — AuthBloc: phiên, đăng xuất, đổi tài khoản (UT, mock AuthRepository).
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _AuthRepository extends Mock implements AuthRepository {}

const _userA = UserModel(id: 'u-a', email: 'student1@demo.com');
const _userB = UserModel(id: 'u-b', email: 'student2@demo.com');
const _studentProfile = ProfileModel(
  id: 'p-st',
  systemRoleId: 'r-st',
  roleName: 'STUDENT',
);

void main() {
  setUpAll(() => registerFallbackValue(const AuthResponse()));

  group('AuthBloc', () {
    late _AuthRepository repo;

    setUp(() {
      repo = _AuthRepository();
      when(() => repo.logout()).thenAnswer((_) async {});
      when(() => repo.clearSession()).thenAnswer((_) async {});
      when(() => repo.saveSession(any())).thenAnswer((_) async {});
    });

    blocTest<AuthBloc, AuthState>(
      'should switch to the new account without keeping old user data',
      build: () => AuthBloc(repo),
      act: (b) async {
        b.add(
          const AuthLoggedIn(
            AuthResponse(user: _userA, activeProfile: _studentProfile),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        b.add(AuthLoggedOut());
        await Future<void>.delayed(Duration.zero);
        b.add(
          const AuthLoggedIn(
            AuthResponse(user: _userB, activeProfile: _studentProfile),
          ),
        );
      },
      expect: () => [
        const AuthAuthenticated(user: _userA, activeProfile: _studentProfile),
        isA<AuthUnauthenticated>(),
        const AuthAuthenticated(user: _userB, activeProfile: _studentProfile),
      ],
      verify: (_) => verify(() => repo.logout()).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'should expose isStudent for STUDENT profile',
      build: () => AuthBloc(repo),
      act: (b) => b.add(
        const AuthLoggedIn(
          AuthResponse(user: _userA, activeProfile: _studentProfile),
        ),
      ),
      expect: () => [
        isA<AuthAuthenticated>()
            .having((s) => s.isStudent, 'isStudent', isTrue)
            .having((s) => s.isParent, 'isParent', isFalse),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'should keep active profile when user info is updated',
      build: () => AuthBloc(repo),
      seed: () =>
          const AuthAuthenticated(user: _userA, activeProfile: _studentProfile),
      act: (b) => b.add(
        const AuthUserUpdated(
          UserModel(id: 'u-a', email: 'student1@demo.com', fullName: 'Mới'),
        ),
      ),
      expect: () => [
        isA<AuthAuthenticated>()
            .having((s) => s.user.fullName, 'name', 'Mới')
            .having((s) => s.activeProfile, 'profile', _studentProfile),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'should ignore user update when signed out',
      build: () => AuthBloc(repo),
      seed: AuthUnauthenticated.new,
      act: (b) => b.add(const AuthUserUpdated(_userA)),
      expect: () => <AuthState>[],
    );

    blocTest<AuthBloc, AuthState>(
      'should keep current user when profile switch response has no user',
      build: () => AuthBloc(repo),
      seed: () => const AuthAuthenticated(user: _userA),
      act: (b) => b.add(
        const AuthProfileSwitched(
          AuthResponse(activeProfile: _studentProfile),
        ),
      ),
      expect: () => [
        const AuthAuthenticated(user: _userA, activeProfile: _studentProfile),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'should clear local session and sign out when session expires',
      build: () => AuthBloc(repo),
      seed: () => const AuthAuthenticated(user: _userA),
      act: (b) => b.add(AuthSessionExpired()),
      expect: () => [isA<AuthUnauthenticated>()],
      verify: (_) {
        verify(() => repo.clearSession()).called(1);
        verifyNever(() => repo.logout());
      },
    );

    blocTest<AuthBloc, AuthState>(
      'should emit unauthenticated once when logout is tapped twice',
      build: () => AuthBloc(repo),
      seed: () => const AuthAuthenticated(user: _userA),
      act: (b) async {
        b.add(AuthLoggedOut());
        b.add(AuthLoggedOut());
      },
      expect: () => [isA<AuthUnauthenticated>()],
    );
  });
}
