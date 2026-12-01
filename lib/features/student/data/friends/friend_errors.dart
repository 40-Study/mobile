import 'package:study/core/error/failures.dart';

/// Code gắn cho 429 của RateLimiter (body không có `code`).
const friendRateLimitedCode = 'FRIEND_RATE_LIMITED';

/// Code riêng khi query search < 3 ký tự (backend trả ERR_VALIDATION).
const friendQueryTooShortCode = 'FRIEND_QUERY_TOO_SHORT';

/// Field trong `ServerFailure.errors` giữ `retry_after` (giây) của backend.
const friendRetryAfterField = 'retry_after';

/// Lỗi Bạn bè theo bảng mã `friendship_handler.go`.
enum FriendErrorKind {
  selfRequest,
  roleNotAllowed,
  requestNotAllowed,
  userNotFound,
  requestNotFound,
  notFriends,
  alreadyFriends,
  requestExists,
  requestNotPending,
  cooldown,
  friendLimit,
  dailyLimit,
  pendingLimit,
  rateLimited,
  queryTooShort,
  network,
  session,
  unknown,
}

/// Map Failure → loại lỗi để UI chọn câu l10n.
FriendErrorKind friendErrorOf(Failure failure) => switch (failure) {
  NetworkFailure() => FriendErrorKind.network,
  UnauthorizedFailure() => FriendErrorKind.session,
  ServerFailure(:final code, :final statusCode) => switch (code) {
    'FRIEND_SELF_REQUEST' => FriendErrorKind.selfRequest,
    'FRIEND_ROLE_NOT_ALLOWED' => FriendErrorKind.roleNotAllowed,
    'FRIEND_REQUEST_NOT_ALLOWED' => FriendErrorKind.requestNotAllowed,
    'FRIEND_USER_NOT_FOUND' => FriendErrorKind.userNotFound,
    'FRIEND_REQUEST_NOT_FOUND' => FriendErrorKind.requestNotFound,
    'FRIEND_NOT_FOUND' => FriendErrorKind.notFriends,
    'FRIEND_ALREADY_FRIENDS' => FriendErrorKind.alreadyFriends,
    'FRIEND_REQUEST_EXISTS' => FriendErrorKind.requestExists,
    'FRIEND_REQUEST_NOT_PENDING' => FriendErrorKind.requestNotPending,
    'FRIEND_REQUEST_COOLDOWN' => FriendErrorKind.cooldown,
    'FRIEND_LIMIT_REACHED' => FriendErrorKind.friendLimit,
    'FRIEND_DAILY_LIMIT_REACHED' => FriendErrorKind.dailyLimit,
    'FRIEND_PENDING_LIMIT_REACHED' => FriendErrorKind.pendingLimit,
    friendRateLimitedCode => FriendErrorKind.rateLimited,
    friendQueryTooShortCode => FriendErrorKind.queryTooShort,
    _ when statusCode == 429 => FriendErrorKind.rateLimited,
    _ => FriendErrorKind.unknown,
  },
  _ => FriendErrorKind.unknown,
};

extension FriendFailureX on Failure {
  FriendErrorKind get friendError => friendErrorOf(this);

  /// Số giây phải chờ (cooldown/429) nếu backend có trả.
  int? get friendRetryAfter {
    final self = this;
    if (self is! ServerFailure) return null;
    for (final e in self.errors ?? const <ValidationError>[]) {
      if (e.field == friendRetryAfterField) return int.tryParse(e.message);
    }
    return null;
  }

  /// Quan hệ đã đổi ở phía server → cần tải lại để đồng bộ.
  bool get isFriendStale => switch (friendError) {
    FriendErrorKind.alreadyFriends ||
    FriendErrorKind.requestExists ||
    FriendErrorKind.requestNotFound ||
    FriendErrorKind.requestNotPending ||
    FriendErrorKind.notFriends => true,
    _ => false,
  };
}
