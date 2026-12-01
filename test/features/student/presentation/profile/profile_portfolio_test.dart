import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/config/preview_flags.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_screen.dart';
import 'package:study/features/student/presentation/profile/profile_screen.dart';
import 'package:study/l10n/app_localizations.dart';

class _Auth extends Mock implements AuthBloc {}

class _Repository extends Mock implements AuthRepository {}

void main() {
  group('ProfileScreen portfolio preview gate', () {
    for (final language in ['vi', 'en']) {
      testWidgets('should gate portfolio entry and DEMO content in $language', (
        tester,
      ) async {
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
        if (kPreviewDataEnabled) {
          expect(find.text(l10n.portfolio), findsOneWidget);
          await tester.tap(find.text(l10n.portfolio));
          await tester.pumpAndSettle();
          expect(find.byType(PortfolioScreen), findsOneWidget);
          expect(find.text(l10n.studentPortfolioDemo), findsOneWidget);
        } else {
          expect(find.text(l10n.portfolio), findsNothing);
          expect(find.byIcon(Icons.web_rounded), findsNothing);
        }
      });
      testWidgets('should gate direct portfolio route in $language', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(1000, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(language),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: const PortfolioScreen(),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(PortfolioScreen)),
        )!;
        expect(
          find.text(l10n.studentPortfolioDemo),
          kPreviewDataEnabled ? findsOneWidget : findsNothing,
        );
        expect(
          find.text(l10n.studentPortfolioUnavailable),
          kPreviewDataEnabled ? findsNothing : findsOneWidget,
        );
      });
    }
  });
}
