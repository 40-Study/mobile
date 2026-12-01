import 'package:study/core/error/failures.dart';

/// Mã lỗi gói AI, gắn vào `ServerFailure.code` để UI chọn câu l10n.
abstract final class AiErrorCodes {
  /// Backend trả nguyên văn ở 503 (`code`/`error`) và event SSE `{"error"}`.
  static const unavailable = 'ai_unavailable';
  static const rateLimited = 'AI_RATE_LIMITED';
  static const interrupted = 'AI_STREAM_INTERRUPTED';
  static const invalidResponse = 'AI_INVALID_RESPONSE';
  static const cancelled = 'AI_CANCELLED';
}

/// Field giả trong `ServerFailure.errors` chứa số giây Retry-After
/// (Failure là sealed nên không subclass được).
const _retryAfterField = 'retry_after';

Failure aiRateLimitedFailure(int? retryAfterSeconds) => ServerFailure(
  statusCode: 429,
  code: AiErrorCodes.rateLimited,
  errors: retryAfterSeconds == null || retryAfterSeconds <= 0
      ? null
      : [
          ValidationError(
            field: _retryAfterField,
            message: '$retryAfterSeconds',
          ),
        ],
);

const aiUnavailableFailure = ServerFailure(
  statusCode: 503,
  code: AiErrorCodes.unavailable,
);

const aiInterruptedFailure = ServerFailure(code: AiErrorCodes.interrupted);

const aiInvalidResponseFailure = ServerFailure(
  code: AiErrorCodes.invalidResponse,
);

const aiCancelledFailure = UnknownFailure(AiErrorCodes.cancelled);

enum AiErrorKind {
  network,
  sessionExpired,
  rateLimited,
  unavailable,
  interrupted,
  invalidRequest,
  cancelled,
  unknown,
}

AiErrorKind aiErrorKindOf(Failure failure) {
  return switch (failure) {
    NetworkFailure() => AiErrorKind.network,
    UnauthorizedFailure() => AiErrorKind.sessionExpired,
    UnknownFailure(:final message) when message == AiErrorCodes.cancelled =>
      AiErrorKind.cancelled,
    ServerFailure(:final code, :final statusCode) => switch (code) {
      AiErrorCodes.rateLimited => AiErrorKind.rateLimited,
      AiErrorCodes.unavailable => AiErrorKind.unavailable,
      AiErrorCodes.interrupted ||
      AiErrorCodes.invalidResponse => AiErrorKind.interrupted,
      _ when statusCode == 429 => AiErrorKind.rateLimited,
      _ when statusCode == 503 => AiErrorKind.unavailable,
      _ when statusCode == 400 || statusCode == 422 =>
        AiErrorKind.invalidRequest,
      _ => AiErrorKind.unknown,
    },
    _ => AiErrorKind.unknown,
  };
}

/// Số giây chờ khi bị 429; null khi server không gửi.
int? aiRetryAfterSeconds(Failure failure) {
  if (failure is! ServerFailure) return null;
  for (final e in failure.errors ?? const <ValidationError>[]) {
    if (e.field == _retryAfterField) return int.tryParse(e.message);
  }
  return null;
}

/// Lỗi trước khi có chữ nào thì thử lại bằng `/ai/chat`; lỗi do người dùng
/// (429, 4xx, hết phiên, huỷ) không fallback vì `/ai/chat` cũng sẽ trả y vậy.
bool aiShouldFallback(Failure failure) {
  return switch (aiErrorKindOf(failure)) {
    AiErrorKind.network ||
    AiErrorKind.unavailable ||
    AiErrorKind.interrupted ||
    AiErrorKind.unknown => true,
    AiErrorKind.sessionExpired ||
    AiErrorKind.rateLimited ||
    AiErrorKind.invalidRequest ||
    AiErrorKind.cancelled => false,
  };
}
