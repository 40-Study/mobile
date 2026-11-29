import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/bloc/login/login_bloc.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/login_screen.dart';
import 'package:study/features/auth/presentation/widgets/auth_animated_submit_button.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/routes/router.dart';

class _AuthRepository extends Mock implements AuthRepository {}

class _AuthStorage extends Mock implements AuthStorage {}

void main() {
  setUpAll(() {
    registerFallbackValue(const AuthResponse());
    registerFallbackValue(
      const DeviceInfoModel(
        deviceId: 'd',
        deviceName: 'n',
        os: 'o',
        appVersion: '1',
      ),
    );
    PackageInfo.setMockInitialValues(
      appName: 'study',
      packageName: 'study',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  group('LoginScreen', () {
    late _AuthRepository repo;
    late _AuthStorage storage;

    setUp(() {
      repo = _AuthRepository();
      storage = _AuthStorage();
      when(() => storage.getDeviceId()).thenAnswer((_) async => 'device-1');
    });

    void stubLogin(LoginResponse response) {
      when(
        () => repo.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
          deviceInfo: any(named: 'deviceInfo'),
        ),
      ).thenAnswer((_) async => response);
    }

    Future<void> pumpAndLogin(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
    }) async {
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AuthRepository>.value(value: repo),
            RepositoryProvider<AuthStorage>.value(value: storage),
            RepositoryProvider<NavigationService>.value(
              value: NavigationService(navigatorKey: key),
            ),
          ],
          child: BlocProvider(
            create: (_) => AuthBloc(repo),
            child: MaterialApp(
              navigatorKey: key,
              locale: locale,
              supportedLocales: appSupportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              // Tắt animation để không load Rive trong test
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: child!,
              ),
              home: const LoginScreen(),
              onGenerateRoute: (settings) => MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => Scaffold(
                  body: Text(
                    'route:${settings.name}:'
                    '${(settings.arguments as Map?)?['sessionToken']}',
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'new@example.com');
      await tester.enterText(fields.at(1), 'password123');
      await tester.tap(
        find.byType(AuthAnimatedSubmitButton<LoginBloc, LoginState>),
      );
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('should open role registration when account has no role', (
      tester,
    ) async {
      stubLogin(const LoginResponse(sessionToken: 'sess-new'));
      await pumpAndLogin(tester);

      expect(
        find.text('route:${Routes.roleRegistration}:sess-new'),
        findsOneWidget,
      );
    });

    const orgLogin = LoginResponse(
      completed: true,
      accessToken: 'at',
      refreshToken: 'rt',
      user: UserModel(id: 'u1'),
      activeRole: RoleModel(
        id: 'org-role',
        name: 'ORG_OWNER',
        type: 'organization',
        organizationId: 'org-1',
      ),
    );

    testWidgets('should stay on login and revoke session for org role', (
      tester,
    ) async {
      stubLogin(orgLogin);
      when(() => repo.logout()).thenAnswer((_) async {});
      await pumpAndLogin(tester);

      expect(
        find.textContaining('Vai trò tổ chức chưa được hỗ trợ'),
        findsOneWidget,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.textContaining('route:'), findsNothing);
      verify(() => repo.logout()).called(1);
      verifyNever(() => repo.saveSession(any()));
    });

    testWidgets('should clear local session when org logout API fails', (
      tester,
    ) async {
      stubLogin(orgLogin);
      when(() => repo.logout()).thenThrow(Exception('500'));
      when(() => repo.clearSession()).thenAnswer((_) async {});
      await pumpAndLogin(tester, locale: const Locale('en'));

      expect(
        find.textContaining('Organization roles are not supported'),
        findsOneWidget,
      );
      expect(find.textContaining('route:'), findsNothing);
      verify(() => repo.clearSession()).called(1);
    });
  });
}
