@Timeout(Duration(seconds: 60))
library;

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/student/bloc/profile/profile_bloc.dart';
import 'package:study/features/student/bloc/profile/profile_event.dart';
import 'package:study/features/student/bloc/profile/profile_state.dart';

class _AuthRepository extends Mock implements AuthRepository {}

void main() {
  group('ProfileBloc', () {
    const remote = UserModel(id: 'student-A', fullName: 'Học sinh 🏆');
    const cached = UserModel(id: 'student-A', fullName: 'Tên đã lưu');
    late _AuthRepository repository;

    setUp(() => repository = _AuthRepository());

    test('should start without exposing a cached profile', () async {
      final bloc = ProfileBloc(repository);
      addTearDown(bloc.close);

      expect(bloc.state, const ProfileInitial());
      verifyZeroInteractions(repository);
    });

    blocTest<ProfileBloc, ProfileState>(
      'should load the remote user without consulting cached identity',
      setUp: () => when(repository.getMe).thenAnswer((_) async => remote),
      build: () => ProfileBloc(repository),
      act: (bloc) => bloc.add(const ProfileStarted()),
      expect: () => [
        const ProfileInProgress(),
        const ProfileSuccess(user: remote),
      ],
      verify: (_) {
        verify(repository.getMe).called(1);
        verifyNever(repository.getSavedUser);
      },
    );

    blocTest<ProfileBloc, ProfileState>(
      'should show the saved user when loading the profile fails offline',
      setUp: () {
        when(repository.getMe).thenThrow(Exception('network'));
        when(repository.getSavedUser).thenAnswer((_) async => cached);
      },
      build: () => ProfileBloc(repository),
      act: (bloc) => bloc.add(const ProfileStarted()),
      expect: () => [
        const ProfileInProgress(),
        const ProfileSuccess(user: cached),
      ],
      verify: (_) {
        verify(repository.getMe).called(1);
        verify(repository.getSavedUser).called(1);
      },
    );

    blocTest<ProfileBloc, ProfileState>(
      'should fail instead of inventing a user when no saved user exists',
      setUp: () {
        when(repository.getMe).thenThrow(Exception('network'));
        when(repository.getSavedUser).thenAnswer((_) async => null);
      },
      build: () => ProfileBloc(repository),
      act: (bloc) => bloc.add(const ProfileStarted()),
      expect: () => [const ProfileInProgress(), isA<ProfileFailure>()],
      verify: (_) => verify(repository.getSavedUser).called(1),
    );

    blocTest<ProfileBloc, ProfileState>(
      'should wait for repository logout before emitting logged out',
      build: () => ProfileBloc(repository),
      seed: () => const ProfileSuccess(user: remote),
      act: (bloc) async {
        final started = Completer<void>();
        final pending = Completer<void>();
        when(repository.logout).thenAnswer((_) {
          started.complete();
          return pending.future;
        });
        bloc.add(const ProfileLogoutRequested());
        await started.future;
        expect(bloc.state, const ProfileSuccess(user: remote));
        pending.complete();
      },
      expect: () => [const ProfileLoggedOut()],
      verify: (_) => verify(repository.logout).called(1),
    );
  });
}
