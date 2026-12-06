import 'package:study/core/logger/app_logger.dart';
import 'package:study/core/push/push_notification_service.dart';
import 'package:study/di/di_container.dart';

/// Trước API đăng xuất: huỷ token thiết bị trên backend (API cần đăng nhập).
/// Chưa đăng ký DI (test) → bỏ qua; lỗi không chặn đăng xuất.
Future<void> unregisterPushDevice() async {
  try {
    if (diContainer.isRegistered<PushNotificationService>()) {
      await diContainer<PushNotificationService>().unregister();
    }
  } catch (e) {
    AppLogger.w('Unregister push device failed', e);
  }
}

/// Xoá phiên (đăng xuất / hết phiên / đổi tài khoản): huỷ token FCM trên máy.
Future<void> clearPushSession() async {
  try {
    if (diContainer.isRegistered<PushNotificationService>()) {
      await diContainer<PushNotificationService>().clearLocal();
    }
  } catch (e) {
    AppLogger.w('Clear push session failed', e);
  }
}

/// Push foreground đã nhận (app sẵn sàng) để badge chưa đọc refresh. Chưa đăng
/// ký DI (test) → stream rỗng.
Stream<Object?> pushForegroundSignals() =>
    diContainer.isRegistered<PushNotificationService>()
    ? diContainer<PushNotificationService>().foregroundNotifications
    : const Stream<Object?>.empty();
