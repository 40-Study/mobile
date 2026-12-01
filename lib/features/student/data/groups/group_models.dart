import 'package:equatable/equatable.dart';

/// Page size mặc định của backend `/groups*` (tối đa 100).
const groupPageSize = 20;

/// Giới hạn an toàn khi duyệt hết trang.
const groupMaxPages = 50;

/// Ràng buộc của `CreateGroupRequest` / web `group-settings-form`.
const groupNameMin = 2;
const groupNameMax = 200;
const groupMaxMembersMin = 2;
const groupMaxMembersMax = 1000;
const groupMaxMembersDefault = 100;

/// Tối đa người mỗi lần mời (`InviteMembersRequest` max=50).
const groupInviteMax = 50;

/// Độ dài lời nhắn xin vào nhóm (backend không giới hạn, chặn ở client).
const groupJoinMessageMaxLength = 500;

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

/// `privacy` của nhóm; SECRET không bao giờ có trong `GET /groups`.
enum GroupPrivacy {
  public('PUBLIC'),
  private('PRIVATE'),
  secret('SECRET');

  const GroupPrivacy(this.apiValue);

  final String apiValue;

  static GroupPrivacy? tryParse(Object? raw) {
    for (final p in values) {
      if (p.apiValue == raw) return p;
    }
    return null;
  }
}

/// Vai trong nhóm (`GroupMemberRole`).
enum GroupRole {
  owner('OWNER'),
  admin('ADMIN'),
  moderator('MODERATOR'),
  member('MEMBER');

  const GroupRole(this.apiValue);

  final String apiValue;

  static GroupRole? tryParse(Object? raw) {
    for (final r in values) {
      if (r.apiValue == raw) return r;
    }
    return null;
  }

  /// Duyệt yêu cầu xin vào (web `canReviewRequests`).
  bool get canReviewRequests =>
      this == owner || this == admin || this == moderator;

  /// Gỡ / cấm thành viên (web `canAdminister`).
  bool get canAdminister => this == owner || this == admin;
}

/// `type` của nhóm.
enum GroupType {
  study('STUDY_GROUP'),
  classGroup('CLASS_GROUP'),
  course('COURSE_GROUP'),
  custom('CUSTOM');

  const GroupType(this.apiValue);

  final String apiValue;

  static GroupType tryParse(Object? raw) {
    for (final t in values) {
      if (t.apiValue == raw) return t;
    }
    return custom;
  }
}

/// `GroupResponse` của backend.
class StudyGroup extends Equatable {
  const StudyGroup({
    required this.id,
    required this.name,
    required this.slug,
    required this.privacy,
    this.description,
    this.avatarUrl,
    this.type = GroupType.custom,
    this.maxMembers = 0,
    this.memberCount = 0,
    this.myRole,
    this.conversationId,
    this.pendingRequestId,
  });

  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? avatarUrl;
  final GroupType type;
  final GroupPrivacy privacy;
  final int maxMembers;
  final int memberCount;

  /// Null = người xem chưa là thành viên.
  final GroupRole? myRole;

  /// Chỉ backend trả cho thành viên còn hiệu lực.
  final String? conversationId;

  /// Yêu cầu xin vào đang chờ của người xem.
  final String? pendingRequestId;

  bool get isMember => myRole != null;

  bool get hasPendingRequest => !isMember && pendingRequestId != null;

  bool get isFull => maxMembers > 0 && memberCount >= maxMembers;

  /// Người ngoài chỉ xem thành viên nhóm PUBLIC (backend 403 với PRIVATE).
  bool get canSeeMembers => isMember || privacy == GroupPrivacy.public;

  bool get canOpenChat => isMember && conversationId != null;

  static StudyGroup? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final slug = _text(raw['slug']);
    final privacy = GroupPrivacy.tryParse(raw['privacy']);
    if (id == null || slug == null || privacy == null) return null;
    final conversation = raw['conversation'];
    final request = raw['my_join_request'];
    return StudyGroup(
      id: id,
      name: _text(raw['name']) ?? slug,
      slug: slug,
      description: _text(raw['description']),
      avatarUrl: _text(raw['avatar_url']),
      type: GroupType.tryParse(raw['type']),
      privacy: privacy,
      maxMembers: _toInt(raw['max_members']),
      memberCount: _toInt(raw['member_count']),
      myRole: GroupRole.tryParse(raw['my_role']),
      conversationId: conversation is Map ? _text(conversation['id']) : null,
      pendingRequestId: request is Map && request['status'] == 'PENDING'
          ? _text(request['id'])
          : null,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    slug,
    description,
    avatarUrl,
    type,
    privacy,
    maxMembers,
    memberCount,
    myRole,
    conversationId,
    pendingRequestId,
  ];
}

/// `GroupMemberResponse`; thành viên hồ sơ ẩn có `user_name` rỗng.
class GroupMember extends Equatable {
  const GroupMember({
    required this.userId,
    required this.role,
    this.userName = '',
    this.fullName,
    this.avatarUrl,
    this.nickname,
    this.joinedAt,
  });

  final String userId;
  final String userName;
  final String? fullName;
  final String? avatarUrl;
  final String? nickname;
  final GroupRole role;
  final DateTime? joinedAt;

  GroupMember withRole(GroupRole value) => GroupMember(
    userId: userId,
    role: value,
    userName: userName,
    fullName: fullName,
    avatarUrl: avatarUrl,
    nickname: nickname,
    joinedAt: joinedAt,
  );

  /// Hồ sơ ẩn với người ngoài → không mở trang cá nhân.
  bool get isAnonymous => userName.isEmpty;

  String get displayName => nickname ?? fullName ?? userName;

  static GroupMember? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final userId = _text(raw['user_id']);
    if (userId == null) return null;
    return GroupMember(
      userId: userId,
      userName: _text(raw['user_name']) ?? '',
      fullName: _text(raw['full_name']),
      avatarUrl: _text(raw['avatar_url']),
      nickname: _text(raw['nickname']),
      role: GroupRole.tryParse(raw['role']) ?? GroupRole.member,
      joinedAt: _date(raw['joined_at']),
    );
  }

  @override
  List<Object?> get props => [
    userId,
    userName,
    fullName,
    avatarUrl,
    nickname,
    role,
    joinedAt,
  ];
}

/// `JoinRequestResponse` (chỉ yêu cầu đang chờ).
class GroupJoinRequest extends Equatable {
  const GroupJoinRequest({
    required this.id,
    required this.userId,
    this.userName = '',
    this.avatarUrl,
    this.message,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String? avatarUrl;
  final String? message;
  final DateTime? createdAt;

  static GroupJoinRequest? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final userId = _text(raw['user_id']);
    if (id == null || userId == null) return null;
    return GroupJoinRequest(
      id: id,
      userId: userId,
      userName: _text(raw['user_name']) ?? '',
      avatarUrl: _text(raw['avatar_url']),
      message: _text(raw['message']),
      createdAt: _date(raw['created_at']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    userName,
    avatarUrl,
    message,
    createdAt,
  ];
}

/// Kết quả `POST /groups/:id/join`.
enum GroupJoinOutcome {
  joined,
  pending;

  static GroupJoinOutcome? tryParse(Object? raw) {
    if (raw is! Map) return null;
    return switch (raw['status']) {
      'joined' => joined,
      'pending' => pending,
      _ => null,
    };
  }
}

/// Trang dữ liệu `{<key>: [...], total_count, page}`.
class GroupPage<T> extends Equatable {
  const GroupPage({required this.items, required this.total});

  final List<T> items;
  final int total;

  static GroupPage<T>? tryParse<T>(
    Object? raw,
    String key,
    T? Function(Object?) parse,
  ) {
    if (raw is! Map) return null;
    // Go slice rỗng có thể encode thành null
    final list = raw[key];
    if (list != null && list is! List) return null;
    return GroupPage<T>(
      items: _list(list, parse),
      total: _toInt(raw['total_count']),
    );
  }

  @override
  List<Object?> get props => [items, total];
}

/// Dữ liệu form tạo / sửa nhóm.
class GroupDraft extends Equatable {
  const GroupDraft({
    required this.name,
    this.description = '',
    this.privacy = GroupPrivacy.public,
    this.type = GroupType.study,
    this.maxMembers = groupMaxMembersDefault,
  });

  final String name;
  final String description;
  final GroupPrivacy privacy;
  final GroupType type;
  final int maxMembers;

  Map<String, dynamic> toCreateJson() => {
    'name': name.trim(),
    if (description.trim().isNotEmpty) 'description': description.trim(),
    'privacy': privacy.apiValue,
    'type': type.apiValue,
    'max_members': maxMembers,
  };

  /// Chỉ field đã đổi so với [group] để không ghi đè sửa đổi của người khác.
  Map<String, dynamic> toUpdateJson(StudyGroup group) => {
    if (name.trim() != group.name) 'name': name.trim(),
    if (description.trim() != (group.description ?? ''))
      'description': description.trim(),
    if (privacy != group.privacy) 'privacy': privacy.apiValue,
    if (maxMembers != group.maxMembers) 'max_members': maxMembers,
  };

  @override
  List<Object?> get props => [name, description, privacy, type, maxMembers];
}

/// Kết quả mời: ai đã vào, ai bị từ chối kèm `code`.
class GroupInviteResult extends Equatable {
  const GroupInviteResult({this.invited = const [], this.rejected = const {}});

  final List<String> invited;

  /// userId → code (`GROUP_ALREADY_MEMBER`, `GROUP_INVITE_NOT_ALLOWED`...).
  final Map<String, String> rejected;

  static GroupInviteResult? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final invited = raw['invited'];
    final rejected = raw['rejected'];
    return GroupInviteResult(
      invited: [
        if (invited is List)
          for (final id in invited) ?_text(id),
      ],
      rejected: {
        if (rejected is List)
          for (final r in rejected)
            if (r is Map && _text(r['user_id']) != null)
              _text(r['user_id'])!: _text(r['code']) ?? '',
      },
    );
  }

  @override
  List<Object?> get props => [invited, rejected];
}
