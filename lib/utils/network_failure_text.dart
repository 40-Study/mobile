import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';

/// Map loại [NetworkFailure] sang câu l10n, giữ nguyên nhân timeout/SSL.
String networkFailureText(AppLocalizations l10n, NetworkFailure failure) {
  return switch (failure.kind) {
    NetworkFailureKind.connection => l10n.errorNetworkError,
    NetworkFailureKind.timeout => l10n.errorNetworkTimeout,
    NetworkFailureKind.badCertificate => l10n.errorNetworkBadCertificate,
  };
}
