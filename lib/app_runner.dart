import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:study/app/app.dart';
import 'package:study/config/app_config.dart';
import 'package:study/config/environment.dart';
import 'package:study/core/push/push_notification_service.dart';
import 'package:study/di/di_container.dart';
import 'package:study/di/di_initializer.dart';

Future<void> run([
  List<DeviceOrientation> orientations = const [DeviceOrientation.portraitUp],
]) async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = Environment<AppConfig>.instance().config;
  await dotenv.load(fileName: config.envFileName);

  await SystemChrome.setPreferredOrientations(orientations);

  await initDI(diContainer, 'dev');

  // Push FCM: thiếu cấu hình Firebase trong .env thì tự tắt, không chặn app.
  final push = PushNotificationService(
    api: DioPushDeviceApi(diContainer<Dio>()),
  );
  diContainer.registerSingleton<PushNotificationService>(push);
  await push.init();

  _runApp();
}

void _runApp() {
  runApp(const App());
}
