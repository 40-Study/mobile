import 'package:study/core/logger/app_logger.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/di/di_container.dart';
import 'package:study/widgets/chat/chat_draft_store.dart';

/// Đăng xuất / hết phiên / đổi tài khoản: ngắt WebSocket + xoá nháp chat.
/// Chưa đăng ký DI (test) → bỏ qua; lỗi không chặn luồng đăng xuất.
Future<void> clearRealtimeSession() async {
  try {
    if (diContainer.isRegistered<RealtimeClient>()) {
      await diContainer<RealtimeClient>().disconnectAndClear();
    }
  } catch (e) {
    AppLogger.w('Clear realtime session failed', e);
  }
  try {
    if (diContainer.isRegistered<ChatDraftStore>()) {
      diContainer<ChatDraftStore>().clearAll();
    }
  } catch (e) {
    AppLogger.w('Clear chat drafts failed', e);
  }
}
