import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/presentation/utils/validators.dart';
import 'package:study/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('vi'));
  group('AuthValidators', () {
    test('email handles missing, whitespace, and malformed values', () {
      expect(AuthValidators.email(l10n, null), 'Vui lòng nhập email');
      expect(AuthValidators.email(l10n, '  '), 'Vui lòng nhập email');
      expect(AuthValidators.email(l10n, ' student@example.com '), isNull);
      for (final value in [
        'plain',
        'a@b',
        'a@@example.com',
        // TLD toàn số bị backend validate:"email" từ chối
        'a@example.123',
      ]) {
        expect(
          AuthValidators.email(l10n, value),
          'Email không hợp lệ',
          reason: value,
        );
      }
    });

    test('password accepts the exact minimum and rejects one below it', () {
      expect(AuthValidators.password(l10n, null), 'Vui lòng nhập mật khẩu');
      expect(
        AuthValidators.password(l10n, '1234567'),
        'Mật khẩu tối thiểu 8 ký tự',
      );
      expect(AuthValidators.password(l10n, '12345678'), isNull);
    });

    test('OTP requires exactly six ASCII digits', () {
      expect(AuthValidators.otp(l10n, null), 'Vui lòng nhập mã OTP');
      for (final value in ['12345', '1234567', '12a456', '１２３４５６']) {
        expect(
          AuthValidators.otp(l10n, value),
          'Mã OTP phải có 6 chữ số',
          reason: value,
        );
      }
      expect(AuthValidators.otp(l10n, '000001'), isNull);
    });

    test('required and username treat whitespace-only input as missing', () {
      expect(AuthValidators.required(l10n, '\t\n', 'Tên'), 'Vui lòng nhập Tên');
      expect(
        AuthValidators.username(l10n, '  '),
        'Vui lòng nhập tên đăng nhập',
      );
      expect(
        AuthValidators.username(l10n, 'ab'),
        'Tên đăng nhập tối thiểu 3 ký tự',
      );
      expect(AuthValidators.username(l10n, ' abc '), isNull);
      expect(
        AuthValidators.confirmPassword(l10n, 'secret')('other'),
        'Mật khẩu không khớp',
      );
      expect(AuthValidators.confirmPassword(l10n, 'secret')('secret'), isNull);
    });
  });
}
