import 'package:equatable/equatable.dart';

/// Tin chat trong buổi live (`ChatMessageResponseDTO` / `model.ChatMessage`).
class StudentLiveChatMessage extends Equatable {
  const StudentLiveChatMessage({
    required this.id,
    required this.message,
    this.userId,
    this.userName,
    this.isPinned = false,
    this.createdAt,
    this.isPending = false,
  });

  final String id;
  final String message;
  final String? userId;

  /// null khi chỉ nhận qua push của server (chưa có tên) — sẽ bù bằng REST
  final String? userName;
  final bool isPinned;
  final DateTime? createdAt;

  /// Tin tạm của mình đang gửi
  final bool isPending;

  /// Thiếu id/nội dung → null (bỏ tin lỗi, không hỏng cả list)
  static StudentLiveChatMessage? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final message = raw['message'];
    if (id is! String || id.isEmpty || message is! String) return null;
    final userId = raw['user_id'];
    final userName = raw['user_name'];
    final created = raw['created_at'];
    return StudentLiveChatMessage(
      id: id,
      message: message,
      userId: userId is String && userId.isNotEmpty ? userId : null,
      userName: userName is String && userName.trim().isNotEmpty
          ? userName.trim()
          : null,
      isPinned: raw['is_pinned'] == true,
      createdAt: created is String
          ? DateTime.tryParse(created)?.toLocal()
          : null,
    );
  }

  /// Push của backend topic `lk-chat-message`: `{id, message, timestamp(ms)}`
  /// và (12/2026) đủ trường như REST: `user_id`, `user_name`, `is_pinned`,
  /// `parent_id`, `created_at`. Thiếu `created_at` thì lấy `timestamp`.
  static StudentLiveChatMessage? tryParseServerPush(Object? raw) {
    final parsed = tryParse(raw);
    if (parsed == null || parsed.createdAt != null) return parsed;
    final ts = (raw as Map)['timestamp'];
    if (ts is! num) return parsed;
    return StudentLiveChatMessage(
      id: parsed.id,
      message: parsed.message,
      userId: parsed.userId,
      userName: parsed.userName,
      isPinned: parsed.isPinned,
      createdAt: DateTime.fromMillisecondsSinceEpoch(ts.toInt()).toLocal(),
    );
  }

  StudentLiveChatMessage copyWith({
    String? userId,
    String? userName,
    bool? isPinned,
  }) => StudentLiveChatMessage(
    id: id,
    message: message,
    userId: userId ?? this.userId,
    userName: userName ?? this.userName,
    isPinned: isPinned ?? this.isPinned,
    createdAt: createdAt,
    isPending: isPending,
  );

  @override
  List<Object?> get props => [
    id,
    message,
    userId,
    userName,
    isPinned,
    createdAt,
    isPending,
  ];

  // Không in nội dung tin nhắn ra log
  @override
  String toString() => 'StudentLiveChatMessage(id: $id, pending: $isPending)';
}

enum StudentLiveChatEventType { pinned, unpinned, deleted }

/// Gói topic `lk-chat-event` (server phát sau khi ghim / bỏ ghim / xoá).
class StudentLiveChatEvent extends Equatable {
  const StudentLiveChatEvent({
    required this.type,
    required this.messageId,
    this.sessionId,
  });

  final StudentLiveChatEventType type;
  final String messageId;
  final String? sessionId;

  /// Loại lạ / thiếu `message_id` → null (bỏ qua, không đoán).
  static StudentLiveChatEvent? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['message_id'];
    if (id is! String || id.isEmpty) return null;
    final type = switch (raw['type']) {
      'message_pinned' => StudentLiveChatEventType.pinned,
      'message_unpinned' => StudentLiveChatEventType.unpinned,
      'message_deleted' => StudentLiveChatEventType.deleted,
      _ => null,
    };
    if (type == null) return null;
    final session = raw['session_id'];
    return StudentLiveChatEvent(
      type: type,
      messageId: id,
      sessionId: session is String && session.isNotEmpty ? session : null,
    );
  }

  @override
  List<Object?> get props => [type, messageId, sessionId];
}

class StudentLiveChatPage extends Equatable {
  const StudentLiveChatPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  /// Mới nhất trước (backend sort `created_at DESC`)
  final List<StudentLiveChatMessage> items;
  final int total;
  final int page;
  final int pageSize;

  bool get hasMore => pageSize > 0 && page * pageSize < total;

  @override
  List<Object?> get props => [items, total, page, pageSize];
}

/// Snapshot bảng trắng; `elements` để thô cho parser widget dùng chung.
class StudentLiveWhiteboardSnapshot extends Equatable {
  const StudentLiveWhiteboardSnapshot({
    required this.elements,
    required this.version,
    this.files = const {},
  });

  final List<Object?> elements;
  final int version;
  final Map<String, Object?> files;

  @override
  List<Object?> get props => [elements, version, files];
}

/// Một dòng roster `GET /livestream/:id/participants` — vai trò + tên hiển thị.
class StudentLiveRosterEntry extends Equatable {
  const StudentLiveRosterEntry({
    required this.userId,
    required this.role,
    required this.isActive,
    this.userName,
  });

  final String userId;

  /// Tên hiển thị từ hồ sơ (`user_name`, 12/2026)
  final String? userName;

  /// `teacher` | `assistant` | `student` | `viewer`
  final String role;
  final bool isActive;

  static StudentLiveRosterEntry? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final userId = raw['user_id'];
    if (userId is! String || userId.isEmpty) return null;
    final role = raw['role'];
    final userName = raw['user_name'];
    return StudentLiveRosterEntry(
      userId: userId,
      role: role is String ? role : 'viewer',
      isActive: raw['is_active'] != false && raw['is_kicked'] != true,
      userName: userName is String && userName.trim().isNotEmpty
          ? userName.trim()
          : null,
    );
  }

  @override
  List<Object?> get props => [userId, role, isActive, userName];
}
