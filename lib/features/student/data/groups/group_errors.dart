import 'package:study/core/error/failures.dart';

/// Lỗi Nhóm theo `code` (contract §2) hoặc câu tiếng Anh cố định của backend.
enum GroupErrorKind {
  notFound,
  forbidden,
  notMember,
  alreadyMember,
  banned,
  full,
  requestExists,
  ownerCannotLeave,
  requestGone,
  memberGone,
  cannotTargetOwner,
  validation,
  inviteNotAllowed,
  network,
  session,
  unknown,
}

// Backend chưa gắn `code` → khớp theo câu (như web error-messages.ts)
const _messageKinds = <String, GroupErrorKind>{
  'group not found': GroupErrorKind.notFound,
  'not a member of this group': GroupErrorKind.notMember,
  'insufficient permissions': GroupErrorKind.forbidden,
  'owner cannot leave the group, transfer ownership first':
      GroupErrorKind.ownerCannotLeave,
  'already a member of this group': GroupErrorKind.alreadyMember,
  'you are banned from this group': GroupErrorKind.banned,
  'group is full': GroupErrorKind.full,
  'you already have a pending join request': GroupErrorKind.requestExists,
  'request not found': GroupErrorKind.requestGone,
  'request is not pending': GroupErrorKind.requestGone,
  'request does not belong to this group': GroupErrorKind.requestGone,
  'member not found': GroupErrorKind.memberGone,
  'cannot remove the owner': GroupErrorKind.cannotTargetOwner,
  'cannot ban the owner': GroupErrorKind.cannotTargetOwner,
  'cannot change owner role': GroupErrorKind.cannotTargetOwner,
  'member is not banned': GroupErrorKind.memberGone,
  'validation failed': GroupErrorKind.validation,
};

GroupErrorKind groupErrorOf(Failure failure) => switch (failure) {
  NetworkFailure() => GroupErrorKind.network,
  UnauthorizedFailure() => GroupErrorKind.session,
  ServerFailure(:final code, :final statusCode, :final message) =>
    switch (code) {
      'GROUP_ALREADY_MEMBER' => GroupErrorKind.alreadyMember,
      'GROUP_BANNED' => GroupErrorKind.banned,
      'GROUP_FULL' => GroupErrorKind.full,
      'GROUP_JOIN_REQUEST_EXISTS' => GroupErrorKind.requestExists,
      'ERR_FORBIDDEN' => GroupErrorKind.forbidden,
      'ERR_VALIDATION' => GroupErrorKind.validation,
      'GROUP_INVITE_NOT_ALLOWED' => GroupErrorKind.inviteNotAllowed,
      _ =>
        _messageKinds[message?.trim().toLowerCase()] ??
            switch (statusCode) {
              404 => GroupErrorKind.notFound,
              403 => GroupErrorKind.forbidden,
              _ => GroupErrorKind.unknown,
            },
    },
  _ => GroupErrorKind.unknown,
};

extension GroupFailureX on Failure {
  GroupErrorKind get groupError => groupErrorOf(this);

  /// Trạng thái thành viên/yêu cầu đã đổi ở server → cần tải lại.
  bool get isGroupStale => switch (groupError) {
    GroupErrorKind.alreadyMember ||
    GroupErrorKind.requestExists ||
    GroupErrorKind.notMember ||
    GroupErrorKind.requestGone ||
    GroupErrorKind.memberGone => true,
    _ => false,
  };

  /// Item (thành viên / yêu cầu) không còn ở server → bỏ khỏi list.
  bool get isGroupItemGone => switch (groupError) {
    GroupErrorKind.requestGone || GroupErrorKind.memberGone => true,
    _ => false,
  };
}
