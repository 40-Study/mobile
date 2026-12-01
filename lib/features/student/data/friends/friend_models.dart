import 'package:equatable/equatable.dart';

/// Hạn mức tìm kiếm của backend (`constants/friend_limits.go`).
const friendSearchMinChars = 3;
const friendPageSize = 20;

/// Giới hạn an toàn khi duyệt hết trang.
const friendMaxPages = 50;

String? _text(Object? raw) {
  if (raw is! String) return null;
  final value = raw.trim();
  return value.isEmpty ? null : value;
}

int _toInt(Object? raw) => switch (raw) {
  num v => v.toInt(),
  String v => int.tryParse(v) ?? 0,
  _ => 0,
};

DateTime? _date(Object? raw) =>
    raw is String ? DateTime.tryParse(raw)?.toLocal() : null;

List<T> _list<T>(Object? raw, T? Function(Object?) parse) {
  if (raw is! List) return const [];
  return [for (final item in raw) ?parse(item)];
}

/// `RelationStatus` của `GET /friends/relationship/:userId` và kết quả tìm kiếm.
enum FriendRelationStatus {
  none,
  friends,
  pendingOut,
  pendingIn,
  blockedByMe,
  self;

  static FriendRelationStatus? tryParse(Object? raw) => switch (raw) {
    'NONE' => none,
    'FRIENDS' => friends,
    'PENDING_OUT' => pendingOut,
    'PENDING_IN' => pendingIn,
    'BLOCKED_BY_ME' => blockedByMe,
    'SELF' => self,
    _ => null,
  };
}

/// `FriendUserDTO`: thông tin công khai tối thiểu, không có email/phone.
class FriendUser extends Equatable {
  const FriendUser({
    required this.id,
    required this.userName,
    this.fullName,
    this.avatarUrl,
  });

  final String id;
  final String userName;
  final String? fullName;
  final String? avatarUrl;

  String get displayName => fullName ?? userName;

  static FriendUser? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['user_id']);
    if (id == null) return null;
    return FriendUser(
      id: id,
      userName: _text(raw['user_name']) ?? '',
      fullName: _text(raw['full_name']),
      avatarUrl: _text(raw['avatar_url']),
    );
  }

  @override
  List<Object?> get props => [id, userName, fullName, avatarUrl];
}

class FriendItem extends Equatable {
  const FriendItem({
    required this.friendshipId,
    required this.user,
    this.since,
  });

  final String friendshipId;
  final FriendUser user;
  final DateTime? since;

  static FriendItem? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final user = FriendUser.tryParse(raw['user']);
    if (user == null) return null;
    return FriendItem(
      friendshipId: _text(raw['friendship_id']) ?? '',
      user: user,
      since: _date(raw['since']),
    );
  }

  @override
  List<Object?> get props => [friendshipId, user, since];
}

enum FriendRequestDirection {
  incoming('incoming'),
  outgoing('outgoing');

  const FriendRequestDirection(this.apiValue);

  final String apiValue;
}

class FriendRequest extends Equatable {
  const FriendRequest({required this.id, required this.user, this.createdAt});

  final String id;
  final FriendUser user;
  final DateTime? createdAt;

  /// Thiếu id thì không chấp nhận/huỷ được → bỏ item.
  static FriendRequest? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final user = FriendUser.tryParse(raw['user']);
    if (id == null || user == null) return null;
    return FriendRequest(
      id: id,
      user: user,
      createdAt: _date(raw['created_at']),
    );
  }

  @override
  List<Object?> get props => [id, user, createdAt];
}

class FriendBlock extends Equatable {
  const FriendBlock({required this.user, this.createdAt});

  final FriendUser user;
  final DateTime? createdAt;

  static FriendBlock? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final user = FriendUser.tryParse(raw['user']);
    if (user == null) return null;
    return FriendBlock(user: user, createdAt: _date(raw['created_at']));
  }

  @override
  List<Object?> get props => [user, createdAt];
}

/// Trang list chung cho friends/requests/blocks.
class FriendPage<T> extends Equatable {
  const FriendPage({
    required this.items,
    required this.total,
    required this.page,
  });

  final List<T> items;
  final int total;
  final int page;

  static FriendPage<T>? tryParse<T>(
    Object? raw,
    String key,
    T? Function(Object?) parse,
  ) {
    if (raw is! Map || raw[key] is! List) return null;
    final items = _list(raw[key], parse);
    return FriendPage<T>(
      items: items,
      total: _toInt(raw['total_count']),
      page: _toInt(raw['page']),
    );
  }

  @override
  List<Object?> get props => [items, total, page];
}

class FriendSummary extends Equatable {
  const FriendSummary({
    this.friendsCount = 0,
    this.incomingRequests = 0,
    this.outgoingRequests = 0,
  });

  final int friendsCount;
  final int incomingRequests;
  final int outgoingRequests;

  static FriendSummary? tryParse(Object? raw) {
    if (raw is! Map) return null;
    return FriendSummary(
      friendsCount: _toInt(raw['friends_count']),
      incomingRequests: _toInt(raw['incoming_requests']),
      outgoingRequests: _toInt(raw['outgoing_requests']),
    );
  }

  @override
  List<Object?> get props => [friendsCount, incomingRequests, outgoingRequests];
}

/// Quan hệ với một người; [requestId] chỉ có khi PENDING_*.
class FriendRelationship extends Equatable {
  const FriendRelationship({required this.status, this.requestId});

  final FriendRelationStatus status;
  final String? requestId;

  static FriendRelationship? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final status = FriendRelationStatus.tryParse(raw['status']);
    if (status == null) return null;
    return FriendRelationship(
      status: status,
      requestId: _text(raw['request_id']),
    );
  }

  @override
  List<Object?> get props => [status, requestId];
}

class FriendSearchUser extends Equatable {
  const FriendSearchUser({required this.user, required this.relationship});

  final FriendUser user;
  final FriendRelationship relationship;

  /// JSON phẳng: FriendUser + relationship + request_id.
  static FriendSearchUser? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final user = FriendUser.tryParse(raw);
    final status = FriendRelationStatus.tryParse(raw['relationship']);
    if (user == null || status == null) return null;
    return FriendSearchUser(
      user: user,
      relationship: FriendRelationship(
        status: status,
        requestId: _text(raw['request_id']),
      ),
    );
  }

  static List<FriendSearchUser>? tryParseList(Object? raw) {
    if (raw is! Map || raw['users'] is! List) return null;
    return _list(raw['users'], tryParse);
  }

  @override
  List<Object?> get props => [user, relationship];
}

/// Gửi lời mời: 201 PENDING, 200 ACCEPTED khi đối phương đã mời trước.
class FriendSendResult extends Equatable {
  const FriendSendResult({required this.requestId, required this.accepted});

  final String requestId;
  final bool accepted;

  static FriendSendResult? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    if (id == null) return null;
    return FriendSendResult(
      requestId: id,
      accepted: raw['status'] == 'ACCEPTED',
    );
  }

  @override
  List<Object?> get props => [requestId, accepted];
}
