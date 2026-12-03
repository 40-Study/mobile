import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_screen.dart';
import 'package:study/features/student/presentation/profile/profile_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../../support/student_portfolio_fixtures.dart';

class _Auth extends Mock implements AuthBloc {}

class _Repository extends Mock implements AuthRepository {}

void main() {
  // Portfolio đọc dữ liệu thật (GET /portfolio/me), không còn cổng preview.
  group('ProfileScreen portfolio entry', () {
    setUp(
      () => GetIt.instance.registerSingleton<PortfolioRepository>(
        FakePortfolioRepository(),
      ),
    );
    tearDown(() => GetIt.instance.reset());

    for (final language in ['vi', 'en']) {
      testWidgets('should open real portfolio in $language', (tester) async {
        final auth = _Auth();
        final repo = _Repository();
        when(() => auth.state).thenReturn(
          const AuthAuthenticated(
            user: UserModel(id: 'student', fullName: 'Student'),
          ),
        );
        when(
          () => auth.stream,
        ).thenAnswer((_) => const Stream<AuthState>.empty());
        when(repo.getProfiles).thenAnswer((_) async => []);
        tester.view.physicalSize = const Size(1000, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          RepositoryProvider<AuthRepository>.value(
            value: repo,
            child: BlocProvider<AuthBloc>.value(
              value: auth,
              child: MaterialApp(
                locale: Locale(language),
                supportedLocales: appSupportedLocales,
                localizationsDelegates: appLocalizationsDelegates,
                home: const ProfileScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(ProfileScreen)),
        )!;
        await tester.scrollUntilVisible(find.text(l10n.portfolio), 200);
        await tester.tap(find.text(l10n.portfolio));
        await tester.pumpAndSettle();
        expect(find.byType(PortfolioScreen), findsOneWidget);
        expect(find.text(samplePortfolio.headline), findsOneWidget);
      });
    }
  });
}
