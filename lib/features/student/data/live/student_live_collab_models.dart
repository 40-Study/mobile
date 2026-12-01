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

  /// Push của backend topic `lk-chat-message`: `{id, timestamp(ms), message}`.
  static StudentLiveChatMessage? tryParseServerPush(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final message = raw['message'];
    if (id is! String || id.isEmpty || message is! String) return null;
    final ts = raw['timestamp'];
    return StudentLiveChatMessage(
      id: id,
      message: message,
      createdAt: ts is num
          ? DateTime.fromMillisecondsSinceEpoch(ts.toInt()).toLocal()
          : null,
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
  });

  final List<Object?> elements;
  final int version;

  @override
  List<Object?> get props => [elements, version];
}

/// Một dòng roster `GET /livestream/:id/participants` — chỉ giữ vai trò.
class StudentLiveRosterEntry extends Equatable {
  const StudentLiveRosterEntry({
    required this.userId,
    required this.role,
    required this.isActive,
  });

  final String userId;

  /// `teacher` | `assistant` | `student` | `viewer`
  final String role;
  final bool isActive;

  static StudentLiveRosterEntry? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final userId = raw['user_id'];
    if (userId is! String || userId.isEmpty) return null;
    final role = raw['role'];
    return StudentLiveRosterEntry(
      userId: userId,
      role: role is String ? role : 'viewer',
      isActive: raw['is_active'] != false && raw['is_kicked'] != true,
    );
  }

  @override
  List<Object?> get props => [userId, role, isActive];
}
