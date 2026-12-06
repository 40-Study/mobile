import 'package:equatable/equatable.dart';
import 'package:study/core/utils/server_file_url.dart';

// isUuid chuyển sang core; re-export để import cũ vẫn chạy
export 'package:study/core/utils/uuid.dart' show isUuid;

/// Loại hội thoại backend: `DIRECT` | `GROUP`.
enum ConversationType { direct, group }

/// Số tin mỗi trang (backend mặc định 50).
const messagePageSize = 30;

/// Giới hạn độ dài tin nhắn phía client.
const messageMaxLength = 4000;

int _toInt(Object? raw) => switch (raw) {
  num v => v.toInt(),
  String v => int.tryParse(v) ?? 0,
  _ => 0,
};

String? _text(Object? raw) {
  if (raw is! String) return null;
  final value = raw.trim();
  return value.isEmpty ? null : value;
}

DateTime? _date(Object? raw) =>
    raw is String ? DateTime.tryParse(raw)?.toLocal() : null;

List<Object?> _list(Object? raw) => raw is List ? raw : const [];

/// Người tham gia hội thoại (`ParticipantResponse`).
class ChatParticipant extends Equatable {
  const ChatParticipant({
    required this.userId,
    this.userName = '',
    this.fullName,
    this.avatarUrl,
    this.isOnline = false,
  });

  final String userId;
  final String userName;
  final String? fullName;
  final String? avatarUrl;
  final bool isOnline;

  /// Ưu tiên họ tên như web.
  String get displayName => fullName ?? userName;

  static ChatParticipant? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['user_id']);
    if (id == null) return null;
    return ChatParticipant(
      userId: id,
      userName: _text(raw['user_name']) ?? '',
      fullName: _text(raw['full_name']),
      avatarUrl: _text(raw['avatar_url']),
      isOnline: raw['is_online'] == true,
    );
  }

  @override
  List<Object?> get props => [userId, userName, fullName, avatarUrl, isOnline];
}

/// Reaction gộp theo emoji; [userIds] để biết mình đã thả chưa.
class MessageReaction extends Equatable {
  const MessageReaction({required this.emoji, this.userIds = const []});

  final String emoji;
  final List<String> userIds;

  int get count => userIds.length;

  static MessageReaction? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final emoji = _text(raw['emoji']);
    if (emoji == null) return null;
    final users = _list(
      raw['users'],
    ).whereType<String>().toSet().toList(growable: false);
    return MessageReaction(emoji: emoji, userIds: users);
  }

  @override
  List<Object?> get props => [emoji, userIds];
}

/// Giới hạn tệp đính kèm (`POST /attachments/upload`, mục 20c).
const attachmentMaxBytes = 4 * 1024 * 1024;

/// Số tệp tối đa trong một tin.
const messageMaxAttachments = 10;

/// Đuôi tệp backend nhận (còn kiểm magic bytes phía server).
const attachmentAllowedExtensions = {
  'png',
  'jpg',
  'jpeg',
  'gif',
  'webp',
  'pdf',
  'docx',
  'xlsx',
  'pptx',
  'zip',
  'txt',
};

const _imageExtensions = {'png', 'jpg', 'jpeg', 'gif', 'webp'};

String _extensionOf(String name) {
  final dot = name.lastIndexOf('.');
  return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
}

/// Mã lỗi tệp đính kèm của backend (dùng chung cho kiểm tra phía client).
abstract final class AttachmentErrorCodes {
  static const fileRequired = 'ATTACHMENT_FILE_REQUIRED';
  static const typeNotAllowed = 'ATTACHMENT_TYPE_NOT_ALLOWED';
  static const tooLarge = 'ATTACHMENT_TOO_LARGE';
  static const notFound = 'ATTACHMENT_NOT_FOUND';
  static const alreadyUsed = 'ATTACHMENT_ALREADY_USED';
  static const tooMany = 'TOO_MANY_ATTACHMENTS';
  static const unavailable = 'ATTACHMENTS_UNAVAILABLE';

  /// Client: không mở được link tệp sau khi đã lấy lại link.
  static const openFailed = 'ATTACHMENT_OPEN_FAILED';
}

/// Validate trước khi upload; null = hợp lệ, ngược lại là mã lỗi backend.
String? validateAttachment(String fileName, int sizeBytes) {
  if (!attachmentAllowedExtensions.contains(_extensionOf(fileName))) {
    return AttachmentErrorCodes.typeNotAllowed;
  }
  if (sizeBytes <= 0) return AttachmentErrorCodes.fileRequired;
  if (sizeBytes > attachmentMaxBytes) return AttachmentErrorCodes.tooLarge;
  return null;
}

/// Tệp đính kèm của tin (`MessageAttachmentResponse`).
/// [url] là presigned GET ngắn hạn; hết hạn thì đọc lại tin để lấy link mới.
class MessageAttachment extends Equatable {
  const MessageAttachment({
    required this.id,
    this.fileName = '',
    this.url,
    this.urlExpiresAt,
    this.fileSize,
    this.mimeType,
  });

  final String id;
  final String fileName;
  final String? url;
  final DateTime? urlExpiresAt;
  final int? fileSize;
  final String? mimeType;

  bool get isImage {
    final mime = mimeType?.toLowerCase();
    if (mime != null && mime.isNotEmpty) return mime.startsWith('image/');
    return _imageExtensions.contains(_extensionOf(fileName));
  }

  /// https (release) / http+https (dev), không userinfo; còn lại null.
  Uri? get safeUri => safeServerFileUri(url);

  /// Hết hạn (trừ hao [margin] cho đồng hồ lệch / thời gian mở).
  bool isExpired({
    DateTime? now,
    Duration margin = const Duration(seconds: 30),
  }) {
    final at = urlExpiresAt;
    if (safeUri == null) return true;
    if (at == null) return false;
    return !(now ?? DateTime.now()).add(margin).isBefore(at);
  }

  static MessageAttachment? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    if (id == null) return null;
    final size = raw['file_size'];
    return MessageAttachment(
      id: id,
      fileName: _text(raw['file_name']) ?? '',
      url: _text(raw['file_url']),
      urlExpiresAt: _date(raw['url_expires_at']),
      fileSize: size is num ? size.toInt() : null,
      mimeType: _text(raw['mime_type']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    fileName,
    url,
    urlExpiresAt,
    fileSize,
    mimeType,
  ];
}

/// Kết quả `POST /attachments/upload`; [uploadId] gửi kèm tin.
class MessageUpload extends Equatable {
  const MessageUpload({
    required this.uploadId,
    this.fileName = '',
    this.mimeType,
    this.fileSize = 0,
  });

  final String uploadId;
  final String fileName;
  final String? mimeType;
  final int fileSize;

  static MessageUpload? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['upload_id']);
    if (id == null) return null;
    return MessageUpload(
      uploadId: id,
      fileName: _text(raw['file_name']) ?? '',
      mimeType: _text(raw['mime_type']),
      fileSize: _toInt(raw['file_size']),
    );
  }

  @override
  List<Object?> get props => [uploadId, fileName, mimeType, fileSize];
}

/// Trạng thái gửi phía client (tin đã có trên server luôn là [sent]).
/// [rejected]: lỗi không gửi lại được (vd tệp đã bị dọn) → chỉ cho bỏ tin.
enum MessageSendState { sending, sent, failed, rejected }

/// Một tin nhắn (`MessageResponse`).
class ConversationMessage extends Equatable {
  const ConversationMessage({
    required this.id,
    required this.conversationId,
    this.senderId,
    this.senderName = '',
    this.senderFullName,
    this.senderAvatar,
    this.type = 'TEXT',
    this.content,
    this.isEdited = false,
    this.isPinned = false,
    this.reactions = const [],
    this.attachments = const [],
    int attachmentCount = 0,
    this.replyToContent,
    this.createdAt,
    this.sendState = MessageSendState.sent,
    this.localId,
  }) : _attachmentCount = attachmentCount;

  final String id;
  final String conversationId;
  final String? senderId;
  final String senderName;
  final String? senderFullName;
  final String? senderAvatar;
  final String type;
  final String? content;
  final bool isEdited;
  final bool isPinned;
  final List<MessageReaction> reactions;

  /// Đủ thông tin tệp (REST / gói `conversation_message`).
  final List<MessageAttachment> attachments;

  /// Gói nhẹ (`conversation_new_message`) chỉ có số tệp.
  final int _attachmentCount;
  final String? replyToContent;
  final DateTime? createdAt;
  final MessageSendState sendState;

  /// Id tạm khi gửi optimistic; null với tin từ server.
  final String? localId;

  String get senderDisplayName => senderFullName ?? senderName;

  int get attachmentCount => attachments.length > _attachmentCount
      ? attachments.length
      : _attachmentCount;

  /// Tin có tệp mà toàn là ảnh (theo tệp, hoặc theo `type` khi chỉ có số tệp).
  bool get isImageOnly => attachments.isNotEmpty
      ? attachments.every((a) => a.isImage)
      : type == 'IMAGE';

  bool get isLocal => localId != null;

  static ConversationMessage? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final convId = _text(raw['conversation_id']);
    if (id == null || convId == null) return null;
    final reply = raw['reply_to'];
    return ConversationMessage(
      id: id,
      conversationId: convId,
      senderId: _text(raw['sender_id']),
      senderName: _text(raw['sender_name']) ?? '',
      senderFullName: _text(raw['sender_full_name']),
      senderAvatar: _text(raw['sender_avatar']),
      type: _text(raw['type']) ?? 'TEXT',
      content: raw['content'] is String ? raw['content'] as String : null,
      isEdited: raw['is_edited'] == true,
      isPinned: raw['is_pinned'] == true,
      reactions: _list(
        raw['reactions'],
      ).map(MessageReaction.tryParse).whereType<MessageReaction>().toList(),
      attachments: _list(
        raw['attachments'],
      ).map(MessageAttachment.tryParse).whereType<MessageAttachment>().toList(),
      attachmentCount: _list(raw['attachments']).length,
      replyToContent: reply is Map ? _text(reply['content']) : null,
      createdAt: _date(raw['created_at']),
    );
  }

  ConversationMessage copyWith({
    String? id,
    String? content,
    bool? isEdited,
    bool? isPinned,
    List<MessageReaction>? reactions,
    List<MessageAttachment>? attachments,
    MessageSendState? sendState,
    String? Function()? localId,
  }) => ConversationMessage(
    id: id ?? this.id,
    conversationId: conversationId,
    senderId: senderId,
    senderName: senderName,
    senderFullName: senderFullName,
    senderAvatar: senderAvatar,
    type: type,
    content: content ?? this.content,
    isEdited: isEdited ?? this.isEdited,
    isPinned: isPinned ?? this.isPinned,
    reactions: reactions ?? this.reactions,
    attachments: attachments ?? this.attachments,
    attachmentCount: _attachmentCount,
    replyToContent: replyToContent,
    createdAt: createdAt,
    sendState: sendState ?? this.sendState,
    localId: localId != null ? localId() : this.localId,
  );

  /// Thêm/bỏ reaction của [userId]; idempotent để REST + WS không cộng 2 lần.
  ConversationMessage applyReaction(
    String emoji,
    String userId, {
    required bool add,
  }) {
    final next = <MessageReaction>[];
    var found = false;
    for (final r in reactions) {
      if (r.emoji != emoji) {
        next.add(r);
        continue;
      }
      found = true;
      final users = r.userIds.toList();
      if (add && !users.contains(userId)) users.add(userId);
      if (!add) users.remove(userId);
      if (users.isNotEmpty) {
        next.add(MessageReaction(emoji: emoji, userIds: users));
      }
    }
    if (!found && add) {
      next.add(MessageReaction(emoji: emoji, userIds: [userId]));
    }
    return copyWith(reactions: next);
  }

  @override
  List<Object?> get props => [
    id,
    conversationId,
    senderId,
    senderName,
    senderFullName,
    senderAvatar,
    type,
    content,
    isEdited,
    isPinned,
    reactions,
    attachments,
    _attachmentCount,
    replyToContent,
    createdAt,
    sendState,
    localId,
  ];
}

/// Hội thoại (`ConversationResponse`).
class Conversation extends Equatable {
  const Conversation({
    required this.id,
    this.type = ConversationType.direct,
    this.name,
    this.groupId,
    this.lastMessage,
    this.lastMessageAt,
    this.messageCount = 0,
    this.unreadCount = 0,
    this.isMuted = false,
    this.isPinned = false,
    this.isBlocked,
    this.participants = const [],
  });

  final String id;
  final ConversationType type;
  final String? name;
  final String? groupId;
  final ConversationMessage? lastMessage;
  final DateTime? lastMessageAt;
  final int messageCount;
  final int unreadCount;
  final bool isMuted;
  final bool isPinned;

  /// Chỉ có ở chi tiết DM; null = không biết.
  final bool? isBlocked;
  final List<ChatParticipant> participants;

  bool get isGroup => type == ConversationType.group;

  /// Người kia của DM (khác [viewerId]).
  ChatParticipant? peer(String? viewerId) {
    if (isGroup) return null;
    for (final p in participants) {
      if (p.userId != viewerId) return p;
    }
    return null;
  }

  /// Tên hiển thị: DM → tên người kia; nhóm → tên nhóm hoặc ghép tên.
  String displayName(String? viewerId) {
    if (!isGroup) return peer(viewerId)?.displayName ?? name ?? '';
    final n = name;
    if (n != null) return n;
    return participants
        .where((p) => p.userId != viewerId)
        .map((p) => p.displayName)
        .where((s) => s.isNotEmpty)
        .take(3)
        .join(', ');
  }

  /// Mốc sắp xếp danh sách.
  DateTime get activityAt =>
      lastMessage?.createdAt ??
      lastMessageAt ??
      DateTime.fromMillisecondsSinceEpoch(0);

  static Conversation? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    if (id == null) return null;
    final blocked = raw['is_blocked'];
    return Conversation(
      id: id,
      type: _text(raw['type'])?.toUpperCase() == 'GROUP'
          ? ConversationType.group
          : ConversationType.direct,
      name: _text(raw['name']),
      groupId: _text(raw['group_id']),
      lastMessage: ConversationMessage.tryParse(raw['last_message']),
      lastMessageAt: _date(raw['last_message_at']),
      messageCount: _toInt(raw['message_count']),
      unreadCount: _toInt(raw['unread_count']),
      isMuted: raw['is_muted'] == true,
      isPinned: raw['is_pinned'] == true,
      isBlocked: blocked is bool ? blocked : null,
      participants: _list(
        raw['participants'],
      ).map(ChatParticipant.tryParse).whereType<ChatParticipant>().toList(),
    );
  }

  Conversation copyWith({
    ConversationMessage? Function()? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
    bool? isMuted,
    bool? isPinned,
    bool? Function()? isBlocked,
  }) => Conversation(
    id: id,
    type: type,
    name: name,
    groupId: groupId,
    lastMessage: lastMessage != null ? lastMessage() : this.lastMessage,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    messageCount: messageCount,
    unreadCount: unreadCount ?? this.unreadCount,
    isMuted: isMuted ?? this.isMuted,
    isPinned: isPinned ?? this.isPinned,
    isBlocked: isBlocked != null ? isBlocked() : this.isBlocked,
    participants: participants,
  );

  @override
  List<Object?> get props => [
    id,
    type,
    name,
    groupId,
    lastMessage,
    lastMessageAt,
    messageCount,
    unreadCount,
    isMuted,
    isPinned,
    isBlocked,
    participants,
  ];
}

/// Một trang danh sách (`{items, total_count, page, limit}`).
class PagedResult<T> extends Equatable {
  const PagedResult({
    required this.items,
    this.total = 0,
    this.page = 1,
    this.limit = 0,
  });

  final List<T> items;
  final int total;
  final int page;
  final int limit;

  bool get hasMore => page * limit < total && items.isNotEmpty;

  static PagedResult<T>? tryParse<T>(
    Object? raw,
    String key,
    T? Function(Object?) parse,
  ) {
    if (raw is! Map) return null;
    final list = raw[key];
    if (list != null && list is! List) return null;
    return PagedResult<T>(
      items: _list(list).map(parse).whereType<T>().toList(),
      total: _toInt(raw['total_count']),
      page: _toInt(raw['page']),
      limit: _toInt(raw['limit']),
    );
  }

  @override
  List<Object?> get props => [items, total, page, limit];
}

/// `GET /messages/unread`.
class UnreadSummary extends Equatable {
  const UnreadSummary({this.total = 0, this.byConversation = const {}});

  final int total;
  final Map<String, int> byConversation;

  static UnreadSummary? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final map = <String, int>{};
    for (final item in _list(raw['conversations'])) {
      if (item is! Map) continue;
      final id = _text(item['conversation_id']);
      if (id != null) map[id] = _toInt(item['unread_count']);
    }
    return UnreadSummary(
      total: _toInt(raw['total_unread']),
      byConversation: map,
    );
  }

  @override
  List<Object?> get props => [total, byConversation];
}
