@Timeout(Duration(seconds: 60))
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/auth/bloc/account/account_cubit.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/change_password_screen.dart';
import 'package:study/features/auth/presentation/edit_profile_screen.dart';
import 'package:study/features/auth/presentation/security_screen.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_screen.dart';
import 'package:study/features/student/presentation/profile/profile_screen.dart';

import '../../../../integration/student/support/student_it_harness.dart';
import '../../../../support/student_portfolio_fixtures.dart';

class _Auth extends Mock implements AuthBloc {}

class _Repository extends Mock implements AuthRepository {}

void main() {
  final screens = <String, Widget Function()>{
    'ProfileScreen': () => const ProfileScreen(),
    'EditProfileScreen': () => const EditProfileScreen(),
    'SecurityScreen': () => const SecurityScreen(),
    'ChangePasswordScreen': () => const ChangePasswordScreen(),
    'PortfolioScreen': () => const PortfolioScreen(),
  };
  setUp(
    () => GetIt.instance.registerSingleton<PortfolioRepository>(
      FakePortfolioRepository(),
    ),
  );
  tearDown(() => GetIt.instance.reset());
  for (final screen in screens.entries) {
    group(screen.key, () {
      testWidgets(
        'should render ${screen.key} across student viewports scales themes and locales',
        (tester) async {
          final auth = _Auth();
          final repository = _Repository();
          const user = UserModel(
            id: 'student',
            fullName: 'Học sinh QA',
            email: 'qa@example.test',
          );
          when(
            () => auth.state,
          ).thenReturn(const AuthAuthenticated(user: user));
          when(
            () => auth.stream,
          ).thenAnswer((_) => const Stream<AuthState>.empty());
          when(repository.getMe).thenAnswer((_) async => user);
          when(repository.getProfiles).thenAnswer((_) async => []);
          when(repository.getDevices).thenAnswer((_) async => []);
          when(repository.getLinkedAccounts).thenAnswer((_) async => []);
          final account = AccountCubit(authRepository: repository);
          addTearDown(account.close);
          await account.loadAccount();
          for (final viewport in kStudentViewports.entries) {
            for (final scale in [1.0, 1.3, 2.0]) {
              for (final language in ['vi', 'en']) {
                for (final dark in [false, true]) {
                  setViewport(tester, viewport.value, textScale: scale);
                  await tester.pumpWidget(
                    KeyedSubtree(
                      key: UniqueKey(),
                      child: RepositoryProvider<AuthRepository>.value(
                        value: repository,
                        child: MultiBlocProvider(
                          providers: [
                            BlocProvider<AuthBloc>.value(value: auth),
                            BlocProvider.value(value: account),
                          ],
                          child: studentApp(
                            screen.value(),
                            locale: Locale(language),
                            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                          ),
                        ),
                      ),
                    ),
                  );
                  await tester.pumpAndSettle();
                  expect(find.byType(Scaffold), findsWidgets);
                  expect(
                    tester.takeException(),
                    isNull,
                    reason:
                        '${screen.key} ${viewport.key} scale=$scale locale=$language dark=$dark',
                  );
                }
              }
            }
          }
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    });
  }
}
