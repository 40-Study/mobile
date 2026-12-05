import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/app/keyboard_dismissal.dart';
import 'package:study/app/localization.dart';
import 'package:study/bloc/init/init_bloc.dart';
import 'package:study/bloc/locale/locale_cubit.dart';
import 'package:study/bloc/theme/app_theme.dart';
import 'package:study/core/push/push_notification_service.dart';
import 'package:study/di/app_bloc_providers.dart';
import 'package:study/di/app_repository_providers.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/session_expired_notifier.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/features/student/presentation/notification/notification_navigation.dart';
import 'package:study/index.dart';
import 'package:study/theme/util.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  StreamSubscription<void>? _sessionSub;

  @override
  void dispose() {
    _sessionSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [...AppRepositoryProviders.providers()],
    child: MultiBlocProvider(
      providers: [...AppBlocProviders.providers()],
      child: Builder(
        builder: (context) {
          _listenSessionExpired(context);

          final navigator = NavigationService.of(context);

          return BlocSelector<ThemeCubit, AppThemeSettings, ThemeMode>(
            selector: (settings) => settings.themeMode,
            builder: (context, themeMode) {
              final textTheme = createTextTheme(context: context);
              final theme = MaterialTheme(textTheme);
              // null → theo ngôn ngữ máy
              final locale = context.watch<LocaleCubit>().state;

              return MaterialApp(
                debugShowCheckedModeBanner: kDebugMode,
                // Không bật restorationScopeId: app không có route khôi
                // phục được, còn bật thì khi Android mở lại app sau khi tắt
                // tiến trình nền (vd bấm push), Navigator bị dựng lại đúng
                // lúc InitOpenApp điều hướng → màn đỏ "deactivated widget".
                locale: locale,
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: appSupportedLocales,
                onGenerateTitle: (BuildContext context) => context.appTitle,
                theme: theme.light(),
                darkTheme: theme.dark(),
                themeMode: themeMode,
                navigatorKey: navigator.navigatorKey,
                onGenerateRoute: navigator.onGenerateRoute,
                builder: (_, child) => AppKeyboardDismissal(
                  child: _AppListeners(
                    navigator: navigator,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              );
            },
          );
        },
      ),
    ),
  );

  /// Khi interceptor phát hiện session hết hạn,
  /// dispatch event vào AuthBloc để xử lý.
  void _listenSessionExpired(BuildContext context) {
    if (_sessionSub != null) return;
    _sessionSub = context.read<SessionExpiredNotifier>().stream.listen((_) {
      context.read<AuthBloc>().add(AuthSessionExpired());
    });
  }
}

class _AppListeners extends StatelessWidget {
  const _AppListeners({required this.navigator, required this.child});

  final NavigationService navigator;
  final Widget child;

  PushNotificationService? get _push =>
      diContainer.isRegistered<PushNotificationService>()
      ? diContainer<PushNotificationService>()
      : null;

  @override
  Widget build(BuildContext context) {
    _push?.onOpen ??= (n) => _openFromPush(navigator, n);
    return MultiBlocListener(
      listeners: [
        BlocListener<InitBloc, InitState>(
          listener: (_, state) {
            if (state is InitOpenApp) {
              navigator.pushAndRemoveAll(Routes.app);
            } else if (state is InitOpenOnboarding) {
              navigator.pushAndRemoveAll(Routes.onboarding);
            } else if (state is InitOpenLogin) {
              navigator.pushAndRemoveAll(Routes.login);
            }
          },
        ),
        // Push FCM: đăng nhập (hoặc mở app khi còn phiên, đổi tài khoản) →
        // gửi token thiết bị lên backend.
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              curr is AuthAuthenticated &&
              (prev is! AuthAuthenticated || prev.user.id != curr.user.id),
          listener: (_, _) => _push?.syncToken(),
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              prev is AuthAuthenticated && curr is AuthUnauthenticated,
          listener: (_, state) {
            if (state is AuthUnauthenticated) {
              navigator.pushAndRemoveAll(Routes.login);
            }
          },
        ),
      ],
      child: child,
    );
  }
}

/// Bấm vào push: mở đúng màn như bấm thông báo trong danh sách; không có đích
/// thì hiện nội dung.
void _openFromPush(NavigationService navigator, NotificationModel n) {
  final context = navigator.navigatorKey.currentContext;
  if (context == null) return;
  final destination = notificationDestinationOf(context, n);
  if (destination != null) {
    openNotificationDestination(context, destination);
  } else if (n.title.isNotEmpty || n.body.isNotEmpty) {
    showNotificationContent(context, n);
  }
}
