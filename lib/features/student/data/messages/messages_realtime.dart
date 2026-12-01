import 'package:equatable/equatable.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/core/realtime/realtime_event.dart';
import 'package:study/features/student/data/messages/message_models.dart';

/// Sự kiện tin nhắn realtime đã parse.
sealed class ChatRealtimeEvent extends Equatable {
  const ChatRealtimeEvent(this.conversationId);

  final String conversationId;

  @override
  List<Object?> get props => [conversationId];
}

final class ChatMessageCreated extends ChatRealtimeEvent {
  ChatMessageCreated(this.message) : super(message.conversationId);

  final ConversationMessage message;

  @override
  List<Object?> get props => [conversationId, message];
}

final class ChatMessageEdited extends ChatRealtimeEvent {
  ChatMessageEdited(this.message) : super(message.conversationId);

  final ConversationMessage message;

  @override
  List<Object?> get props => [conversationId, message];
}

final class ChatMessageDeleted extends ChatRealtimeEvent {
  const ChatMessageDeleted(super.conversationId, this.messageId);

  final String messageId;

  @override
  List<Object?> get props => [conversationId, messageId];
}

final class ChatReactionChanged extends ChatRealtimeEvent {
  const ChatReactionChanged(
    super.conversationId, {
    required this.messageId,
    required this.userId,
    required this.emoji,
    required this.added,
  });

  final String messageId;
  final String userId;
  final String emoji;
  final bool added;

  @override
  List<Object?> get props => [conversationId, messageId, userId, emoji, added];
}

final class ChatTypingChanged extends ChatRealtimeEvent {
  const ChatTypingChanged(
    super.conversationId, {
    required this.userId,
    required this.userName,
    required this.isTyping,
  });

  final String userId;
  final String userName;
  final bool isTyping;

  @override
  List<Object?> get props => [conversationId, userId, userName, isTyping];
}

final class ChatBlockedChanged extends ChatRealtimeEvent {
  const ChatBlockedChanged(super.conversationId, {required this.isBlocked});

  final bool isBlocked;

  @override
  List<Object?> get props => [conversationId, isBlocked];
}

String? _id(Object? raw) =>
    raw is String && raw.trim().isNotEmpty ? raw.trim() : null;

/// Parse 1 [RealtimeEvent] sang [ChatRealtimeEvent]; không thuộc chat → null.
ChatRealtimeEvent? parseChatRealtimeEvent(RealtimeEvent event) {
  final p = event.payloadMap;
  if (p == null) return null;
  switch (event.type) {
    case RealtimeEvents.conversationMessage:
      final m = ConversationMessage.tryParse(p);
      return m == null ? null : ChatMessageCreated(m);
    case RealtimeEvents.messageEdited:
      final m = ConversationMessage.tryParse(p);
      return m == null ? null : ChatMessageEdited(m);
    case RealtimeEvents.messageDeleted:
      final conv = _id(p['conversation_id']);
      final msg = _id(p['message_id']);
      if (conv == null || msg == null) return null;
      return ChatMessageDeleted(conv, msg);
    case RealtimeEvents.messageReaction:
      final conv = _id(p['conversation_id']);
      final msg = _id(p['message_id']);
      final user = _id(p['user_id']);
      final emoji = _id(p['emoji']);
      if (conv == null || msg == null || user == null || emoji == null) {
        return null;
      }
      return ChatReactionChanged(
        conv,
        messageId: msg,
        userId: user,
        emoji: emoji,
        added: p['action'] != 'remove',
      );
    case RealtimeEvents.conversationTyping:
      final conv = _id(p['conversation_id']);
      final user = _id(p['user_id']);
      if (conv == null || user == null) return null;
      return ChatTypingChanged(
        conv,
        userId: user,
        userName: p['user_name'] is String ? p['user_name'] as String : '',
        isTyping: p['is_typing'] == true,
      );
    case RealtimeEvents.conversationBlockedChanged:
      final conv = _id(p['conversation_id']);
      if (conv == null) return null;
      return ChatBlockedChanged(conv, isBlocked: p['is_blocked'] == true);
    default:
      return null;
  }
}

/// Lớp mỏng trên [RealtimeClient] cho tin nhắn: kênh `conversation:<id>`.
class MessagesRealtime {
  MessagesRealtime(this._client);

  final RealtimeClient _client;

  static String channelOf(String conversationId) =>
      'conversation:$conversationId';

  Stream<ChatRealtimeEvent> get events =>
      _client.events.map(parseChatRealtimeEvent).where((e) => e != null).cast();

  /// Hội thoại bị server từ chối subscribe (không còn là thành viên).
  Stream<String> get deniedConversations => _client.deniedChannels
      .where((c) => c.startsWith(_prefix))
      .map((c) => c.substring(_prefix.length));

  static const _prefix = 'conversation:';

  /// Bắn mỗi lần nối (lại) được → resync REST.
  Stream<void> get connected => _client.connected;

  bool get isConnected => _client.status == RealtimeStatus.connected;

  void watch(String conversationId) {
    _client.connect();
    _client.subscribe(channelOf(conversationId));
  }

  void unwatch(String conversationId) =>
      _client.unsubscribe(channelOf(conversationId));

  /// Server tự gắn user_id/user_name; chỉ gửi khi đã subscribe kênh.
  bool sendTyping(String conversationId, {required bool isTyping}) =>
      _client.send(RealtimeEvents.conversationTyping, {
        'conversation_id': conversationId,
        'is_typing': isTyping,
      });

  void ensureConnected() => _client.connect();
}
