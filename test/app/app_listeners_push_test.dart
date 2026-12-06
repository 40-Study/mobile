import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/app.dart';
import 'package:study/bloc/init/init_bloc.dart';
import 'package:study/core/push/push_notification_service.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/routes/router.dart';

class _InitBloc extends MockBloc<InitEvent, InitState> implements InitBloc {}

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _FakeApi implements PushDeviceApi {
  @override
  Future<void> register(String token, String platform) async {}
  @override
  Future<void> unregister(String token) async {}
}

class _FakeMessaging implements PushMessaging {
  final foreground = StreamController<PushTap>.broadcast();
  final taps = StreamController<PushTap>.broadcast();
  final refresh = StreamController<String>.broadcast();

  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<String?> getToken() async => null;
  @override
  Future<void> deleteToken() async {}
  @override
  Stream<String> get onTokenRefresh => refresh.stream;
  @override
  Stream<PushTap> get onTap => taps.stream;
  @override
  Stream<PushTap> get onForeground => foreground.stream;
  @override
  Future<PushTap?> initialTap() async => null;
  @override
  Future<void> configureForegroundPresentation() async {}

  Future<void> close() async {
    await foreground.close();
    await taps.close();
    await refresh.close();
  }
}

const _push1 = PushTap(
  title: 'Bài tập mới',
  body: 'Toán',
  data: {'notification_id': 'n-1', 'notification_type': 'new_message'},
);

void main() {
  late _FakeMessaging messaging;
  late PushNotificationService push;
  late _InitBloc initBloc;
  late _AuthBloc authBloc;
  late StreamController<AuthState> auth;
  late NavigationService navigator;

  setUp(() async {
    messaging = _FakeMessaging();
    push = PushNotificationService(
      api: _FakeApi(),
      messaging: messaging,
      platform: 'android',
    );
    await push.init();
    push.markAppReady();
    diContainer.registerSingleton<PushNotificationService>(push);

    initBloc = _InitBloc();
    whenListen(
      initBloc,
      const Stream<InitState>.empty(),
      initialState: InitInitial(),
    );
    auth = StreamController<AuthState>.broadcast();
    authBloc = _AuthBloc();
    const u1 = AuthAuthenticated(user: UserModel(id: 'u1'));
    whenListen(authBloc, auth.stream, initialState: u1);
    navigator = NavigationService(navigatorKey: GlobalKey<NavigatorState>());
  });

  tearDown(() async {
    await diContainer.unregister<PushNotificationService>();
    await push.dispose();
    await messaging.close();
    await auth.close();
  });

  Widget listeners() => MultiBlocProvider(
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
      // Route giả: không dựng màn thật khi listener điều hướng
      onGenerateRoute: (s) => MaterialPageRoute<void>(
        settings: s,
        builder: (_) => Scaffold(body: Text('route:${s.name}')),
      ),
      builder: (_, child) => AppListeners(navigator: navigator, child: child!),
    ),
  );

  Future<void> receivePush(WidgetTester tester) async {
    messaging.foreground.add(_push1);
    await tester.pumpAndSettle();
  }

  testWidgets('gắn onForeground khi init, push tới → hiện banner', (
    tester,
  ) async {
    await tester.pumpWidget(listeners());
    expect(push.onForeground, isNotNull);

    await receivePush(tester);
    expect(find.text('Bài tập mới'), findsOneWidget);
    expect(find.text('Xem'), findsOneWidget);
  });

  testWidgets('dispose gỡ onForeground', (tester) async {
    await tester.pumpWidget(listeners());
    expect(push.onForeground, isNotNull);

    await tester.pumpWidget(const SizedBox());
    expect(push.onForeground, isNull);
  });

  testWidgets('đăng xuất → ẩn banner', (tester) async {
    await tester.pumpWidget(listeners());
    await receivePush(tester);
    expect(find.text('Bài tập mới'), findsOneWidget);

    auth.add(AuthUnauthenticated());
    await tester.pumpAndSettle();
    expect(find.text('Bài tập mới'), findsNothing);
    expect(find.text('route:${Routes.login}'), findsOneWidget);
  });

  testWidgets('đổi tài khoản → ẩn banner của tài khoản cũ', (tester) async {
    await tester.pumpWidget(listeners());
    await receivePush(tester);
    expect(find.text('Bài tập mới'), findsOneWidget);

    auth.add(const AuthAuthenticated(user: UserModel(id: 'u2')));
    await tester.pumpAndSettle();
    expect(find.text('Bài tập mới'), findsNothing);
  });
}
