// IT đăng nhập học sinh: LoginScreen + LoginBloc + AuthRepositoryImpl + AuthApiClient thật,
// backend giả ở tầng HTTP.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/bloc/login/login_bloc.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/presentation/login_screen.dart';
import 'package:study/features/auth/presentation/widgets/auth_animated_submit_button.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/routes/router.dart';
import 'package:study/theme/style.dart';

import '../support/student_it_harness.dart';
import 'auth_it_support.dart';

void main() {
  setUpAll(() {
    PackageInfo.setMockInitialValues(
      appName: 'study',
      packageName: 'study',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    // saveSession ghi chủ dữ liệu cục bộ vào SharedPreferences
    SharedPreferences.setMockInitialValues({});
  });

  group('LoginScreen', () {
    late FakeBackend backend;
    late MemoryAuthStorage storage;
    late AuthRepository repo;
    late AuthBloc authBloc;

    setUp(() {
      backend = FakeBackend()
        ..reply('GET', '/api/auth/me/profiles', 200, studentProfilesBody());
      storage = MemoryAuthStorage();
      repo = authRepositoryFor(appDio(backend), storage);
      authBloc = AuthBloc(repo);
    });

    tearDown(() => authBloc.close());

    Future<void> pump(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
      ThemeMode themeMode = ThemeMode.light,
    }) async {
      final key = GlobalKey<NavigatorState>();
      final theme = MaterialTheme(Typography.material2021().black);
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AuthRepository>.value(value: repo),
            RepositoryProvider<AuthStorage>.value(value: storage),
            RepositoryProvider<NavigationService>.value(
              value: NavigationService(navigatorKey: key),
            ),
          ],
          child: BlocProvider.value(
            value: authBloc,
            child: MaterialApp(
              navigatorKey: key,
              locale: locale,
              supportedLocales: appSupportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              theme: theme.light(),
              darkTheme: theme.dark(),
              themeMode: themeMode,
              // Tắt animation để không load Rive trong test
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: child!,
              ),
              home: const LoginScreen(),
              onGenerateRoute: (settings) => MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => Scaffold(body: Text('route:${settings.name}')),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    Future<void> submit(
      WidgetTester tester, {
      String email = 'student1@demo.com',
      String password = 'Secret123!',
    }) async {
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), email);
      await tester.enterText(fields.at(1), password);
      await tester.tap(
        find.byType(AuthAnimatedSubmitButton<LoginBloc, LoginState>),
      );
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    AppLocalizations l10nOf(WidgetTester tester) =>
        AppLocalizations.of(tester.element(find.byType(LoginScreen)))!;

    testWidgets(
      'should post trimmed credentials with device info, save session and open app',
      (tester) async {
        backend.reply('POST', '/api/auth/login', 200, studentLoginBody());
        await pump(tester);
        await submit(tester, email: '  student1@demo.com ');

        final body =
            backend.callsTo('POST', '/api/auth/login').single.data
                as Map<String, dynamic>;
        expect(body['email'], 'student1@demo.com');
        expect(body['password'], 'Secret123!');
        expect((body['device_info'] as Map)['device_id'], storage.deviceId);
        expect(storage.access, 'at-u-student-1');
        expect(storage.refresh, 'rt-u-student-1');
        expect(find.text('route:${Routes.app}'), findsOneWidget);
        // AuthBloc tạo ở setUp (zone thật) → chờ event loop thật resolve profile
        await tester.runAsync(() async {
          if (authBloc.state is AuthAuthenticated) return;
          await authBloc.stream
              .firstWhere((s) => s is AuthAuthenticated)
              .timeout(const Duration(seconds: 5));
        });
        expect(
          authBloc.state,
          isA<AuthAuthenticated>().having((s) => s.isStudent, 'student', true),
        );
      },
    );

    testWidgets('should not send login header token on public login path', (
      tester,
    ) async {
      backend.reply('POST', '/api/auth/login', 200, studentLoginBody());
      await pump(tester);
      await submit(tester);

      final req = backend.callsTo('POST', '/api/auth/login').single;
      expect(req.headers.containsKey('Authorization'), isFalse);
      expect(req.uri.scheme, isNot('ftp'));
    });

    testWidgets('should show backend error and stay on login for 401', (
      tester,
    ) async {
      backend.reply(
        'POST',
        '/api/auth/login',
        401,
        err('INVALID_CREDENTIALS', 'Email hoặc mật khẩu không đúng'),
      );
      await pump(tester);
      await submit(tester, password: 'Wrong1234');

      expect(find.text('Email hoặc mật khẩu không đúng'), findsOneWidget);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(storage.access, isNull);
    });

    for (final (status, code, message) in [
      (403, 'ACCOUNT_DISABLED', 'Tài khoản đã bị khoá'),
      (423, 'ACCOUNT_LOCKED', 'Tài khoản tạm khoá do nhập sai nhiều lần'),
      (429, 'RATE_LIMITED', 'Quá nhiều yêu cầu, thử lại sau'),
    ]) {
      testWidgets('should show backend message for $status', (tester) async {
        backend.reply('POST', '/api/auth/login', status, err(code, message));
        await pump(tester);
        await submit(tester);

        expect(find.text(message), findsOneWidget);
        expect(storage.access, isNull);
      });
    }

    testWidgets('should show server fallback when 500 has empty body', (
      tester,
    ) async {
      backend.reply('POST', '/api/auth/login', 500);
      await pump(tester);
      await submit(tester);

      expect(find.text('Lỗi server, vui lòng thử lại sau'), findsOneWidget);
    });

    testWidgets('should show connection error when network is down', (
      tester,
    ) async {
      backend.failNetwork('POST', '/api/auth/login');
      await pump(tester);
      await submit(tester);

      // Lỗi mạng hiển thị qua l10n thay vì message thô của DioErrorMapper
      expect(find.text(l10nOf(tester).errorNetworkError), findsOneWidget);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('should show English network error when locale is en', (
      tester,
    ) async {
      backend.failNetwork('POST', '/api/auth/login');
      await pump(tester, locale: const Locale('en'));
      await submit(tester);

      expect(find.text(l10nOf(tester).errorNetworkError), findsOneWidget);
      expect(find.text('Không thể kết nối đến server'), findsNothing);
    });

    testWidgets('should not crash when backend returns malformed JSON', (
      tester,
    ) async {
      backend.reply('POST', '/api/auth/login', 200, ok(['not', 'a', 'map']));
      await pump(tester);
      await submit(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(storage.access, isNull);
    });

    testWidgets('should open role picker with session token for multi-role', (
      tester,
    ) async {
      backend.reply(
        'POST',
        '/api/auth/login',
        200,
        ok({
          'completed': false,
          'session_token': 'sess-1',
          'roles': [
            {'id': 'r-student', 'role_name': 'STUDENT', 'type': 'system'},
            {'id': 'r-parent', 'role_name': 'PARENT', 'type': 'system'},
          ],
        }),
      );
      await pump(tester);
      await submit(tester);

      expect(find.text('route:${Routes.loginRolePicker}'), findsOneWidget);
      expect(storage.access, isNull);
    });

    testWidgets('should block submit and send nothing for invalid form', (
      tester,
    ) async {
      await pump(tester);
      await submit(tester, email: 'student1', password: '1234567');

      expect(find.text('Email không hợp lệ'), findsOneWidget);
      expect(find.text('Mật khẩu tối thiểu 8 ký tự'), findsOneWidget);
      expect(backend.requests, isEmpty);
    });

    testWidgets('should send a single login when submit is tapped twice', (
      tester,
    ) async {
      final gate = Completer<void>();
      backend.on('POST', '/api/auth/login', (_) async {
        await gate.future;
        return (200, studentLoginBody());
      });
      await pump(tester);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'student1@demo.com');
      await tester.enterText(fields.at(1), 'Secret123!');
      final button = find.byType(
        AuthAnimatedSubmitButton<LoginBloc, LoginState>,
      );
      await tester.tap(button);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(button, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 50));
      gate.complete();
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(backend.callsTo('POST', '/api/auth/login'), hasLength(1));
    });

    testWidgets('should keep password out of the visible UI', (tester) async {
      await pump(tester);
      await tester.enterText(find.byType(TextFormField).at(1), 'Secret123!');
      await tester.pump();

      final field = tester.widget<EditableText>(
        find.descendant(
          of: find.byType(TextFormField).at(1),
          matching: find.byType(EditableText),
        ),
      );
      expect(field.obscureText, isTrue);
    });

    for (final entry in kStudentViewports.entries) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets('should not overflow at ${entry.key} x$scale', (
          tester,
        ) async {
          setViewport(tester, entry.value, textScale: scale);
          await pump(
            tester,
            themeMode: scale == 1.3 ? ThemeMode.dark : ThemeMode.light,
          );
          await tester.pump(const Duration(seconds: 1));
          expectNoRenderErrors(tester);
        });
      }
    }

    testWidgets('should render English login copy', (tester) async {
      await pump(tester, locale: const Locale('en'));
      final l10n = l10nOf(tester);
      // Tiêu đề và nút submit cùng là "Login" trong en
      expect(find.text(l10n.loginTitle), findsWidgets);
      expect(find.text(l10n.forgotPassword), findsOneWidget);
      expect(jsonEncode(l10n.loginTitle), isNot(contains('Đăng nhập')));
    });
  });
}
