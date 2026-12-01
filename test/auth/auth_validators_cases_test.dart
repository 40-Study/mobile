// T1 — AuthValidators: biên email/mật khẩu/tên đăng nhập/OTP (UT).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/presentation/utils/validators.dart';
import 'package:study/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('vi'));
  group('AuthValidators', () {
    test('email should accept demo accounts and trim spaces', () {
      expect(AuthValidators.email(l10n, 'student1@demo.com'), isNull);
      expect(AuthValidators.email(l10n, '  student1@demo.com  '), isNull);
      expect(
        AuthValidators.email(l10n, 'hs.nguyen-van_a@truong.edu.vn'),
        isNull,
      );
    });

    test('email should reject missing domain, spaces and script input', () {
      for (final bad in [
        'student1',
        'student1@',
        '@demo.com',
        'student 1@demo.com',
        '<script>@x.com',
        'a@example.123',
      ]) {
        expect(
          AuthValidators.email(l10n, bad),
          'Email không hợp lệ',
          reason: bad,
        );
      }
    });

    test('email should accept valid plus-address and long TLD', () {
      expect(AuthValidators.email(l10n, 'student+qa@gmail.com'), isNull);
      expect(AuthValidators.email(l10n, 'hs@school.academy'), isNull);
    });

    // Bảng đối chiếu sinh từ go-playground/validator v10.30.1 (isEmail:
    // regex + net/mail.ParseAddress) để mobile không lệch backend
    test('email should match backend validate:"email" both ways', () {
      const backendValid = [
        'student1@demo.com',
        'hs.nguyen-van_a@truong.edu.vn',
        'student+qa@gmail.com',
        'hs@school.academy',
        'o\'connor@example.com',
        'a!#\$%&*/=?^_`{|}~@example.com',
        'a@b.c',
        'a@example.c',
        'a@example.toolong',
        'a@sub-.example.com',
        'a@1example.com',
        'a@ex~ample.com',
        'nguyễn@example.com',
        'a@trường.vn',
        'a@example.c0m',
        'a@sub.-x.com',
        'a@x.y-.com',
        'a@x.~y.com',
        'a@ex.c~m',
        '#a@example.com',
      ];
      const backendInvalid = [
        'a@example.com.',
        'a@-sub.example.com',
        '.a@example.com',
        'a.@example.com',
        'a..b@example.com',
        'a@example.123',
        'a@example..com',
        'a@.example.com',
        'a@example',
        'a@b',
        'plain',
        'student1@',
        '@demo.com',
        'student 1@demo.com',
        '<script>@x.com',
        'a@@example.com',
        'a(b)@example.com',
        'a,b@example.com',
        'a@exa_mple.com',
        'Name <a@example.com>',
        'a@example.co-',
        'a@[1.2.3.4]',
        'a\\b@example.com',
      ];
      for (final ok in backendValid) {
        expect(AuthValidators.email(l10n, ok), isNull, reason: ok);
      }
      for (final bad in backendInvalid) {
        expect(
          AuthValidators.email(l10n, bad),
          'Email không hợp lệ',
          reason: bad,
        );
      }
    });

    test('confirmPassword should require exact match including case', () {
      final validate = AuthValidators.confirmPassword(l10n, 'Secret123!');
      expect(validate('Secret123!'), isNull);
      expect(validate('secret123!'), 'Mật khẩu không khớp');
      expect(validate(''), 'Mật khẩu không khớp');
      expect(validate(null), 'Mật khẩu không khớp');
    });

    test('username should require 3 trimmed characters', () {
      expect(
        AuthValidators.username(l10n, 'ab'),
        'Tên đăng nhập tối thiểu 3 ký tự',
      );
      expect(
        AuthValidators.username(l10n, '  ab  '),
        'Tên đăng nhập tối thiểu 3 ký tự',
      );
      expect(AuthValidators.username(l10n, 'abc'), isNull);
      expect(AuthValidators.username(l10n, 'Nguyễn Văn Á'), isNull);
    });

    test('password should accept very long value and emoji', () {
      expect(AuthValidators.password(l10n, 'a' * 72), isNull);
      expect(AuthValidators.password(l10n, '🔒🔒🔒🔒'), isNull);
    });

    test('otp should reject letters, spaces and full-width digits', () {
      expect(AuthValidators.otp(l10n, '12345a'), 'Mã OTP phải có 6 chữ số');
      expect(AuthValidators.otp(l10n, '123 456'), 'Mã OTP phải có 6 chữ số');
      expect(AuthValidators.otp(l10n, '１２３４５６'), 'Mã OTP phải có 6 chữ số');
      expect(AuthValidators.otp(l10n, '000000'), isNull);
    });
  });
}
