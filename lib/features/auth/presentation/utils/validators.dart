import 'package:study/l10n/app_localizations.dart';

/// Centralized form validators for auth screens.
class AuthValidators {
  const AuthValidators._();

  // Unicode ranges giống emailRegexString của go-playground/validator v10
  static const _u = r'\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF';
  static const _atext = "[a-zA-Z0-9!#\$%&'*+\\-/=?^_`{|}~$_u]";
  static const _alnum = '[a-zA-Z0-9$_u]';
  static const _alpha = '[a-zA-Z$_u]';
  static const _mid = '[a-zA-Z0-9\\-.~$_u]*';

  // Khớp backend validate:"email" (regex + net/mail.ParseAddress), trừ
  // local-part dạng quoted ("a b"@x.com) — mobile không hỗ trợ
  static final _emailRegex = RegExp(
    '^(?!.*\\.\\.)$_atext+(?:\\.$_atext+)*'
    '@$_alnum(?:$_mid$_alnum)?\\.$_alpha(?:$_mid$_alpha)?\$',
  );

  /// Validates email format.
  static String? email(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.authValidatorEmailRequired;
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return l10n.errorInvalidEmail;
    }
    return null;
  }

  /// Validates password (min 8 characters).
  static String? password(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) {
      return l10n.authValidatorPasswordRequired;
    }
    if (value.length < 8) {
      return l10n.authValidatorPasswordMinLength;
    }
    return null;
  }

  /// Validates password confirmation.
  static String? Function(String?) confirmPassword(
    AppLocalizations l10n,
    String password,
  ) {
    return (String? value) {
      if (value != password) {
        return l10n.errorPasswordMismatch;
      }
      return null;
    };
  }

  /// Validates username (min 3 characters, alphanumeric).
  static String? username(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.authValidatorUsernameRequired;
    }
    if (value.trim().length < 3) {
      return l10n.authValidatorUsernameMinLength;
    }
    return null;
  }

  /// Validates OTP (6 digits).
  static String? otp(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) {
      return l10n.authValidatorOtpRequired;
    }
    if (value.length != 6 || !RegExp(r'^\d{6}$').hasMatch(value)) {
      return l10n.authValidatorOtpLength;
    }
    return null;
  }

  /// Validates required field.
  static String? required(
    AppLocalizations l10n,
    String? value, [
    String? fieldName,
  ]) {
    if (value == null || value.trim().isEmpty) {
      return l10n.authValidatorFieldRequired(
        fieldName ?? l10n.authValidatorDefaultField,
      );
    }
    return null;
  }
}
