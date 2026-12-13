import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/bloc/init/init_bloc.dart';
import 'package:study/config/app_config.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/repository/onboarding_repository.dart';

class _AuthRepository extends Mock implements AuthRepository {}

class _OnboardingRepository extends Mock implements OnboardingRepository {}

class _AppConfig extends Mock implements AppConfig {}

const _user = UserModel(id: 'u1');
// Splash chờ 2,2s trước khi quyết định màn đầu
const _afterSplash = Duration(milliseconds: 2400);

void main() {
  late _AuthRepository auth;
  late _OnboardingRepository onboarding;
  late _AppConfig config;

  setUp(() {
    auth = _AuthRepository();
    onboarding = _OnboardingRepository();
    config = _AppConfig();
    when(() => config.forceShowOnboarding).thenReturn(false);
    when(() => onboarding.hasSeenOnboarding()).thenAnswer((_) async => true);
  });

  InitBloc build() => InitBloc(
    onboardingRepository: onboarding,
    authRepository: auth,
    appConfig: config,
  );

  group('InitBloc', () {
    blocTest<InitBloc, InitState>(
      'should open app when token and saved user exist',
      setUp: () {
        when(() => auth.isLoggedIn()).thenAnswer((_) async => true);
        when(() => auth.getSavedUser()).thenAnswer((_) async => _user);
      },
      build: build,
      act: (b) => b.add(InitStarted()),
      wait: _afterSplash,
      expect: () => [isA<InitOpenApp>()],
    );

    blocTest<InitBloc, InitState>(
      'should open login when token exists but saved user is missing',
      setUp: () {
        when(() => auth.isLoggedIn()).thenAnswer((_) async => true);
        when(() => auth.getSavedUser()).thenAnswer((_) async => null);
      },
      build: build,
      act: (b) => b.add(InitStarted()),
      wait: _afterSplash,
      expect: () => [isA<InitOpenLogin>()],
    );

    blocTest<InitBloc, InitState>(
      'should open login without reading user when there is no token',
      setUp: () {
        when(() => auth.isLoggedIn()).thenAnswer((_) async => false);
      },
      build: build,
      act: (b) => b.add(InitStarted()),
      wait: _afterSplash,
      expect: () => [isA<InitOpenLogin>()],
      verify: (_) => verifyNever(() => auth.getSavedUser()),
    );

    blocTest<InitBloc, InitState>(
      'should open onboarding when it has not been seen',
      setUp: () {
        when(
          () => onboarding.hasSeenOnboarding(),
        ).thenAnswer((_) async => false);
      },
      build: build,
      act: (b) => b.add(InitStarted()),
      wait: _afterSplash,
      expect: () => [isA<InitOpenOnboarding>()],
    );
  });
}
