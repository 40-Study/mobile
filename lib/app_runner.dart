import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:study/app/app.dart';
import 'package:study/config/app_config.dart';
import 'package:study/config/env.dart';
import 'package:study/config/environment.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/core/network/certificate_pinning.dart';
import 'package:study/core/push/push_notification_service.dart';
import 'package:study/di/di_container.dart';
import 'package:study/di/di_initializer.dart';
import 'package:study/widgets/app_error_view.dart';

Future<void> run([
  List<DeviceOrientation> orientations = const [DeviceOrientation.portraitUp],
]) async {
  WidgetsFlutterBinding.ensureInitialized();

  final environment = Environment<AppConfig>.instance();

  // Bắt buộc https cho bản release (ENV=prod hoặc flavor prod); dev/qa không
  // chặn. Gọi TRƯỚC khi gắn handler toàn cục để StateError không bị
  // PlatformDispatcher.onError nuốt mất.
  validateReleaseBaseUrl(
    environment.config.url,
    isRelease: requiresHttpsBaseUrl(
      isReleaseBuildType: environment.isRelease,
      flavor: appFlavor,
    ),
  );

  installGlobalErrorHandlers(showFriendlyErrorWidget: !kDebugMode);

  // Pin SPKI cho host API (Dio + WebSocket); CERT_PINS rỗng ⇒ tắt. Gắn trước
  // initDI để mọi HttpClient đều đi qua override.
  installCertificatePinning(
    CertificatePinningPolicy.fromConfig(
      baseUrl: environment.config.url,
      rawPins: Env.certPins,
    ),
  );

  await SystemChrome.setPreferredOrientations(orientations);

  await initDI(diContainer, 'dev');

  // Push FCM: thiếu cấu hình Firebase lúc build thì tự tắt, không chặn app.
  final push = PushNotificationService(
    api: DioPushDeviceApi(diContainer<Dio>()),
  );
  diContainer.registerSingleton<PushNotificationService>(push);
  await push.init();

  _runApp();
}

/// Bắt lỗi toàn cục: lỗi framework ([FlutterError.onError]), lỗi async không
/// ai bắt ([PlatformDispatcher.onError]). Handler cũ vẫn được gọi tiếp (mặc
/// định là [FlutterError.presentError]; trong test là handler của binding).
/// Bản không phải debug thay [ErrorWidget] mặc định (lộ thông báo lỗi) bằng
/// [AppErrorView].
@visibleForTesting
void installGlobalErrorHandlers({required bool showFriendlyErrorWidget}) {
  final previousFlutterOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    AppLogger.e(
      'FlutterError: ${details.exceptionAsString()}',
      details.exception,
      details.stack,
    );
    previousFlutterOnError?.call(details);
  };

  final previousPlatformOnError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.e('Uncaught error', error, stack);
    previousPlatformOnError?.call(error, stack);
    return true;
  };

  if (showFriendlyErrorWidget) {
    ErrorWidget.builder = (_) => const AppErrorView();
  }
}

void _runApp() {
  runApp(const App());
}
