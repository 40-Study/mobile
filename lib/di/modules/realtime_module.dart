import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart' hide Environment;
import 'package:study/config/app_config.dart';
import 'package:study/config/environment.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/core/realtime/realtime_lifecycle.dart';
import 'package:study/core/realtime/realtime_url.dart';
import 'package:study/features/auth/data/auth_storage.dart';

/// Realtime WebSocket `/api/ws` (F1), singleton cho cả app.
/// Đăng xuất/đổi tài khoản: gọi `RealtimeClient.disconnectAndClear()`.
@module
abstract class RealtimeModule {
  @lazySingleton
  RealtimeClient provideRealtimeClient(Dio dio, AuthStorage storage) =>
      WebSocketRealtimeClient(
        url: realtimeUrlFromApiBase(
          Environment<AppConfig>.instance().config.url,
        ),
        readToken: storage.getAccessToken,
        readIdentity: () async => (await storage.getUser())?.id,
        // Request có auth qua Dio → AuthInterceptor tự refresh khi 401
        refreshToken: () async {
          try {
            await dio.get<dynamic>('/api/auth/me');
          } on DioException catch (_) {}
        },
        lifecycle: AppRealtimeLifecycle(),
      );
}
