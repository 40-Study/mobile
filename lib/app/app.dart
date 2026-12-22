import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/app/device_integrity_warning.dart';
import 'package:study/app/keyboard_dismissal.dart';
import 'package:study/app/localization.dart';
import 'package:study/app/push_foreground_banner.dart';
import 'package:study/bloc/init/init_bloc.dart';
import 'package:study/bloc/locale/locale_cubit.dart';
import 'package:study/bloc/theme/app_theme.dart';
import 'package:study/core/push/push_notification_service.dart';
import 'package:study/core/security/device_integrity_checker.dart';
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

          return BlocSelector<
            ThemeCubit,
            AppThemeSettings,
            (ThemeMode, AppThemeVariant)
          >(
            selector: (settings) => (settings.themeMode, settings.variant),
            builder: (context, selected) {
              final (themeMode, variant) = selected;
              final textTheme = createTextTheme(context: context);
              final theme = MaterialTheme(textTheme, variant: variant);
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
                scaffoldMessengerKey: navigator.scaffoldMessengerKey,
                onGenerateRoute: navigator.onGenerateRoute,
                builder: (_, child) => AppKeyboardDismissal(
                  child: AppListeners(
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

/// Listener toàn app (điều hướng theo Init/Auth, push FCM). Public để test
/// wiring push foreground mà không phải dựng cả [App].
@visibleForTesting
class AppListeners extends StatefulWidget {
  const AppListeners({
    required this.navigator,
    required this.child,
    this.integrityCheckEnabled = kDeviceIntegrityCheckEnabled,
  });

  final NavigationService navigator;
  final Widget child;

  /// Mặc định chỉ bật ở release (hoặc cờ QA); test truyền vào để giả lập.
  final bool integrityCheckEnabled;

  @override
  State<AppListeners> createState() => _AppListenersState();
}

class _AppListenersState extends State<AppListeners> {
  late final PushForegroundBanner _banner = PushForegroundBanner(
    navigatorKey: widget.navigator.navigatorKey,
    messengerKey: widget.navigator.scaffoldMessengerKey,
    onView: (n) => _openFromPush(widget.navigator, n),
  );

  late final DeviceIntegrityWarning _integrityWarning = DeviceIntegrityWarning(
    navigatorKey: widget.navigator.navigatorKey,
    checker: diContainer.isRegistered<DeviceIntegrityChecker>()
        ? diContainer<DeviceIntegrityChecker>()
        : null,
    enabled: widget.integrityCheckEnabled,
  );

  PushNotificationService? get _push =>
      diContainer.isRegistered<PushNotificationService>()
      ? diContainer<PushNotificationService>()
      : null;

  @override
  void initState() {
    super.initState();
    final push = _push;
    if (push == null) return;
    push.onOpen ??= (n) => _openFromPush(widget.navigator, n);
    // Push lúc app đang mở: service chỉ gọi khi app sẵn sàng (đã đăng nhập)
    push.onForeground = _banner.show;
  }

  @override
  void dispose() {
    final push = _push;
    if (push != null && push.onForeground == _banner.show) {
      push.onForeground = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigator = widget.navigator;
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
            } else {
              return;
            }
            // App đã sẵn sàng (màn đầu tiên): kiểm root/jailbreak 1 lần/phiên
            unawaited(_integrityWarning.checkAndWarn());
          },
        ),
        // Push FCM: đăng nhập (hoặc mở app khi còn phiên, đổi tài khoản) →
        // gửi token thiết bị lên backend.
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              curr is AuthAuthenticated &&
              (prev is! AuthAuthenticated || prev.user.id != curr.user.id),
          listener: (_, _) {
            // Đổi tài khoản: bỏ banner push của tài khoản cũ
            _banner.hide();
            _push?.syncToken();
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              prev is AuthAuthenticated && curr is AuthUnauthenticated,
          listener: (_, state) {
            if (state is AuthUnauthenticated) {
              _banner.hide();
              navigator.pushAndRemoveAll(Routes.login);
            }
          },
        ),
      ],
      child: widget.child,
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
