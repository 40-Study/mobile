import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';

/// Route chưa có/tạm tắt (404/501/503) → hiện "chưa có", không báo lỗi đỏ.
bool isParentReportUnavailable(Failure? failure) =>
    failure is ServerFailure &&
    const {404, 501, 503}.contains(failure.statusCode);

/// Map [Failure] của `/focus`, `/ai-report` sang câu l10n.
String parentReportFailureText(AppLocalizations l10n, Failure failure) {
  return switch (failure) {
    NetworkFailure() => l10n.parentNetworkErrorRetry,
    UnauthorizedFailure() => l10n.parentSessionExpired,
    ServerFailure(code: 'ERR_CHILD_NOT_LINKED') => l10n.parentApiNotLinked,
    ServerFailure(statusCode: 403) => l10n.parentApiForbidden,
    ServerFailure(statusCode: 429) => l10n.parentP3RateLimited,
    _ when isParentReportUnavailable(failure) => l10n.parentP3Unavailable,
    _ => l10n.parentApiLoadFailed,
  };
}
