import 'package:equatable/equatable.dart';

/// Một sự kiện server đẩy qua `/api/ws`: `{event, payload}`.
class RealtimeEvent extends Equatable {
  const RealtimeEvent(this.type, [this.payload]);

  /// Tên sự kiện, vd `conversation_message`.
  final String type;

  /// JSON đã decode (thường là `Map<String, dynamic>`).
  final Object? payload;

  /// Payload dạng Map; sai kiểu → null.
  Map<String, dynamic>? get payloadMap {
    final p = payload;
    if (p is! Map) return null;
    return p.map((k, v) => MapEntry(k.toString(), v));
  }

  @override
  List<Object?> get props => [type, payload];
}

/// Trạng thái kết nối realtime.
enum RealtimeStatus {
  /// Chưa nối hoặc đã ngắt chủ động (đăng xuất).
  idle,
  connecting,
  connected,

  /// Đang chờ backoff để nối lại.
  reconnecting,

  /// Không có token / refresh không cứu được → chờ đăng nhập lại.
  unauthorized,

  /// App ở nền lâu nên đã ngắt, nối lại khi mở app.
  suspended,
}

/// Tên sự kiện backend (`internal/socket/types.go`).
abstract final class RealtimeEvents {
  static const subscribe = 'subscribe';
  static const unsubscribe = 'unsubscribe';
  static const error = 'error';
  static const ping = 'ping';
  static const pong = 'pong';
  static const subscribeDenied = 'subscribe_denied';
  static const conversationMessage = 'conversation_message';
  static const messageEdited = 'message_edited';
  static const messageDeleted = 'message_deleted';
  static const messageReaction = 'message_reaction';
  static const conversationTyping = 'conversation_typing';
  static const conversationBlockedChanged = 'conversation_blocked_changed';

  /// Kênh cá nhân `user:<id>` (server tự đăng ký khi nối).
  static const conversationNewMessage = 'conversation_new_message';
  static const conversationCreated = 'conversation_created';
}
