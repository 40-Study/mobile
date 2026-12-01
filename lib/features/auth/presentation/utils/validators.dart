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
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập email';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Email không hợp lệ';
    }
    return null;
  }

  /// Validates password (min 8 characters).
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập mật khẩu';
    }
    if (value.length < 8) {
      return 'Mật khẩu tối thiểu 8 ký tự';
    }
    return null;
  }

  /// Validates password confirmation.
  static String? Function(String?) confirmPassword(String password) {
    return (String? value) {
      if (value != password) {
        return 'Mật khẩu không khớp';
      }
      return null;
    };
  }

  /// Validates username (min 3 characters, alphanumeric).
  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập tên đăng nhập';
    }
    if (value.trim().length < 3) {
      return 'Tên đăng nhập tối thiểu 3 ký tự';
    }
    return null;
  }

  /// Validates OTP (6 digits).
  static String? otp(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập mã OTP';
    }
    if (value.length != 6 || !RegExp(r'^\d{6}$').hasMatch(value)) {
      return 'Mã OTP phải có 6 chữ số';
    }
    return null;
  }

  /// Validates required field.
  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập ${fieldName ?? 'thông tin'}';
    }
    return null;
  }
}
