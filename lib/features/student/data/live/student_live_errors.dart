import 'package:study/core/error/failures.dart';

/// Mã lỗi gói live, gắn vào `ServerFailure.code` để UI chọn câu l10n.
abstract final class StudentLiveErrorCodes {
  static const notStarted = 'LIVE_NOT_STARTED';
  static const ended = 'LIVE_ENDED';
  static const full = 'LIVE_FULL';
  static const notFound = 'LIVE_NOT_FOUND';
  static const connectFailed = 'LIVE_CONNECT_FAILED';
  static const duplicateIdentity = 'LIVE_DUPLICATE_IDENTITY';
  static const invalidResponse = 'LIVE_INVALID_RESPONSE';

  // Mã backend trả nguyên văn (403 `message`, 503 `code`)
  static const notMember = 'NOT_SESSION_MEMBER';
  static const kicked = 'KICKED';
  static const unavailable = 'ERR_LIVE_UNAVAILABLE';
}

enum StudentLiveErrorKind {
  network,
  sessionExpired,
  notStarted,
  ended,
  notMember,
  kicked,
  full,
  notFound,
  unavailable,
  connectFailed,
  duplicateIdentity,
  unknown,
}

/// Phân loại [Failure] để UI chọn thông điệp + có cho thử lại không.
StudentLiveErrorKind studentLiveErrorKindOf(Failure failure) {
  return switch (failure) {
    NetworkFailure() => StudentLiveErrorKind.network,
    UnauthorizedFailure() => StudentLiveErrorKind.sessionExpired,
    ServerFailure(:final code, :final statusCode) => switch (code) {
      StudentLiveErrorCodes.notStarted => StudentLiveErrorKind.notStarted,
      StudentLiveErrorCodes.ended => StudentLiveErrorKind.ended,
      StudentLiveErrorCodes.notMember => StudentLiveErrorKind.notMember,
      StudentLiveErrorCodes.kicked => StudentLiveErrorKind.kicked,
      StudentLiveErrorCodes.full => StudentLiveErrorKind.full,
      StudentLiveErrorCodes.notFound => StudentLiveErrorKind.notFound,
      StudentLiveErrorCodes.unavailable => StudentLiveErrorKind.unavailable,
      StudentLiveErrorCodes.connectFailed => StudentLiveErrorKind.connectFailed,
      StudentLiveErrorCodes.duplicateIdentity =>
        StudentLiveErrorKind.duplicateIdentity,
      _ when statusCode == 403 => StudentLiveErrorKind.notMember,
      _ when statusCode == 404 => StudentLiveErrorKind.notFound,
      _ => StudentLiveErrorKind.unknown,
    },
    _ => StudentLiveErrorKind.unknown,
  };
}
