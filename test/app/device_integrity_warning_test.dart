import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/app.dart';
import 'package:study/bloc/init/init_bloc.dart';
import 'package:study/core/security/device_integrity_checker.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/routes/router.dart';

import '../core/security/fake_device_integrity_checker.dart';

class _InitBloc extends MockBloc<InitEvent, InitState> implements InitBloc {}

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _title = 'Cảnh báo bảo mật thiết bị';

void main() {
  late StreamController<InitState> init;
  late _InitBloc initBloc;
  late _AuthBloc authBloc;
  late NavigationService navigator;

  setUp(() {
    init = StreamController<InitState>.broadcast();
    initBloc = _InitBloc();
    whenListen(initBloc, init.stream, initialState: InitInitial());
    authBloc = _AuthBloc();
    whenListen(
      authBloc,
      const Stream<AuthState>.empty(),
      initialState: AuthUnauthenticated(),
    );
    navigator = NavigationService(navigatorKey: GlobalKey<NavigatorState>());
  });

  tearDown(() async {
    if (diContainer.isRegistered<DeviceIntegrityChecker>()) {
      await diContainer.unregister<DeviceIntegrityChecker>();
    }
    await init.close();
  });

  FakeDeviceIntegrityChecker register(FakeDeviceIntegrityChecker checker) {
    diContainer.registerSingleton<DeviceIntegrityChecker>(checker);
    return checker;
  }

  Widget listeners({bool enabled = true}) => MultiBlocProvider(
    providers: [
      BlocProvider<InitBloc>.value(value: initBloc),
      BlocProvider<AuthBloc>.value(value: authBloc),
    ],
    child: MaterialApp(
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      navigatorKey: navigator.navigatorKey,
      scaffoldMessengerKey: navigator.scaffoldMessengerKey,
      onGenerateRoute: (s) => MaterialPageRoute<void>(
        settings: s,
        builder: (_) => Scaffold(body: Text('route:${s.name}')),
      ),
      builder: (_, child) => AppListeners(
        navigator: navigator,
        integrityCheckEnabled: enabled,
        child: child!,
      ),
    ),
  );

  Future<void> emit(WidgetTester tester, InitState state) async {
    init.add(state);
    await tester.pumpAndSettle();
  }

  testWidgets('phát hiện root/jailbreak → hiện cảnh báo đúng 1 lần/phiên', (
    tester,
  ) async {
    final checker = register(FakeDeviceIntegrityChecker(compromised: true));
    await tester.pumpWidget(listeners());

    await emit(tester, InitOpenApp());
    expect(find.text(_title), findsOneWidget);
    expect(find.text('route:${Routes.app}'), findsOneWidget);

    // Không chặn app: bấm "Tôi đã hiểu" là dùng tiếp
    await tester.tap(find.text('Tôi đã hiểu'));
    await tester.pumpAndSettle();
    expect(find.text(_title), findsNothing);
    expect(find.text('route:${Routes.app}'), findsOneWidget);

    // Điều hướng Init lần nữa trong cùng phiên → không kiểm, không hiện lại
    await emit(tester, InitOpenLogin());
    expect(find.text(_title), findsNothing);
    expect(checker.calls, 1);
  });

  testWidgets('không phát hiện → không hiện cảnh báo', (tester) async {
    final checker = register(FakeDeviceIntegrityChecker());
    await tester.pumpWidget(listeners());

    await emit(tester, InitOpenApp());
    expect(checker.calls, 1);
    expect(find.text(_title), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('checker ném lỗi → không hiện, không crash', (tester) async {
    final checker = register(
      FakeDeviceIntegrityChecker(error: PlatformException(code: 'boom')),
    );
    await tester.pumpWidget(listeners());

    await emit(tester, InitOpenOnboarding());
    expect(checker.calls, 1);
    expect(find.text(_title), findsNothing);
    expect(tester.takeException(), isNull);
    expect(find.text('route:${Routes.onboarding}'), findsOneWidget);
  });

  testWidgets('không phải release (cờ tắt) → không gọi checker', (
    tester,
  ) async {
    final checker = register(FakeDeviceIntegrityChecker(compromised: true));
    await tester.pumpWidget(listeners(enabled: false));

    await emit(tester, InitOpenApp());
    expect(checker.calls, 0);
    expect(find.text(_title), findsNothing);
  });

  testWidgets('mặc định trong flutter test → không gọi checker', (
    tester,
  ) async {
    final checker = register(FakeDeviceIntegrityChecker(compromised: true));
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<InitBloc>.value(value: initBloc),
          BlocProvider<AuthBloc>.value(value: authBloc),
        ],
        child: MaterialApp(
          navigatorKey: navigator.navigatorKey,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          onGenerateRoute: (s) => MaterialPageRoute<void>(
            settings: s,
            builder: (_) => const SizedBox(),
          ),
          builder: (_, child) =>
              AppListeners(navigator: navigator, child: child!),
        ),
      ),
    );

    await emit(tester, InitOpenApp());
    expect(checker.calls, 0);
  });
}
