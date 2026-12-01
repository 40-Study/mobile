import 'package:study/features/auth/bloc/profile/profile_state.dart';
import 'package:study/l10n/app_localizations.dart';

// Lỗi client map sang l10n; lỗi server giữ message từ backend
String profileSwitchFailureText(
  AppLocalizations l10n,
  ProfileSwitchFailure state,
) {
  return switch (state.reason) {
    ProfileSwitchFailureReason.server => state.message,
    ProfileSwitchFailureReason.missingRole => l10n.authSwitchRoleMissingInfo,
    ProfileSwitchFailureReason.unexpected => l10n.errorGeneric(
      state.detail ?? '',
    ),
  };
}
