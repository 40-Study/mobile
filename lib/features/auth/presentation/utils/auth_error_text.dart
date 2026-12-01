import 'package:study/features/auth/bloc/auth_error_reason.dart';
import 'package:study/l10n/app_localizations.dart';

String authErrorText(AppLocalizations l10n, AuthErrorReason reason) {
  return switch (reason) {
    AuthErrorReason.sessionExpired => l10n.notificationSessionExpired,
    AuthErrorReason.network => l10n.errorNetworkError,
    AuthErrorReason.wrongOldPassword => l10n.authWrongOldPassword,
    AuthErrorReason.unknown => l10n.authErrorTryAgain,
  };
}
