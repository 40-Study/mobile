import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/bloc/login/login_bloc.dart';
import 'package:study/l10n/app_localizations.dart';

// Lỗi mạng/không rõ dùng l10n; lỗi nghiệp vụ giữ message từ server
String loginFailureMessage(AppLocalizations l10n, LoginFailure state) {
  return switch (state.failure) {
    NetworkFailure(kind: NetworkFailureKind.timeout) =>
      l10n.errorNetworkTimeout,
    NetworkFailure(kind: NetworkFailureKind.badCertificate) =>
      l10n.errorNetworkBadCertificate,
    NetworkFailure() => l10n.errorNetworkError,
    UnknownFailure() => l10n.errorUnknown,
    _ => state.message,
  };
}
