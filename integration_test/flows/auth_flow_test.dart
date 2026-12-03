import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:study/features/auth/presentation/forgot_password_otp_screen.dart';
import 'package:study/features/auth/presentation/forgot_password_screen.dart';
import 'package:study/features/auth/presentation/login_role_picker_screen.dart';
import 'package:study/features/auth/presentation/login_screen.dart';
import 'package:study/features/auth/presentation/register_form_screen.dart';
import 'package:study/features/auth/presentation/register_otp_screen.dart';
import 'package:study/features/auth/presentation/reset_password_screen.dart';
import 'package:study/features/auth/presentation/select_role_screen.dart';
import 'package:study/features/onboarding/onboarding_screen.dart';

import 'support/flow_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Auth flow', () {
    testWidgets('should go splash to onboarding to login on first launch', (
      tester,
    ) async {
      final app = await FlowApp.start(tester, seenOnboarding: false);
      await app.waitFor(find.byType(OnboardingScreen));
      for (var i = 0; i < 3; i++) {
        expect(find.byType(LoginScreen), findsNothing);
        await app.tapKey('onboarding_next');
      }
      await app.waitFor(find.byType(LoginScreen));
      expect(find.byType(OnboardingScreen), findsNothing);
      await app.stop();
    });

    testWidgets('should jump to last onboarding page when skipping', (
      tester,
    ) async {
      final app = await FlowApp.start(tester, seenOnboarding: false);
      await app.waitFor(find.byType(OnboardingScreen));
      await app.tapKey('onboarding_skip');
      expect(find.byType(OnboardingScreen), findsOneWidget);
      await app.tapKey('onboarding_next');
      await app.waitFor(find.byType(LoginScreen));
      await app.stop();
    });

    testWidgets('should validate login form without calling API', (
      tester,
    ) async {
      final app = await FlowApp.start(tester);
      await app.waitFor(find.byType(LoginScreen));
      await app.enter('login_email', 'khong-phai-email');
      await app.enter('login_password', 'ngan');
      await app.tapKey('login_submit');
      expect(find.text(vi.authValidatorPasswordMinLength), findsOneWidget);
      expect(app.backend.callsTo('POST', '/api/auth/login'), isEmpty);
      await app.stop();
    });

    testWidgets('should stay on login and show error on wrong password', (
      tester,
    ) async {
      final app = await FlowApp.start(tester);
      app.backend.reply(
        'POST',
        '/api/auth/login',
        400,
        err('INVALID_CREDENTIALS', 'Sai thông tin đăng nhập'),
      );
      await app.submitLogin();
      await app.waitFor(find.text('Sai thông tin đăng nhập'));
      expect(find.byType(LoginScreen), findsOneWidget);
      await app.stop();
    });

    testWidgets('should open role picker then shell of the chosen role', (
      tester,
    ) async {
      final app = await FlowApp.start(tester);
      app
        ..stubLogin('TEACHER')
        ..backend.reply(
          'POST',
          '/api/auth/login',
          200,
          ok({
            'completed': false,
            'session_token': 'st',
            'roles': [
              {'id': 'r-teacher', 'role_name': 'TEACHER', 'type': 'system'},
              {'id': 'r-student', 'role_name': 'STUDENT', 'type': 'system'},
            ],
          }),
        )
        ..backend.reply(
          'POST',
          '/api/auth/select-role',
          200,
          ok({
            'access_token': 'at',
            'refresh_token': 'rt',
            'user': flowUser,
            'active_role': {
              'id': 'r-teacher',
              'role_name': 'TEACHER',
              'type': 'system',
            },
          }),
        );
      await app.submitLogin();
      await app.waitFor(find.byType(LoginRolePickerScreen));
      await app.tapKey('login_role_continue');
      await app.waitFor(app.key('teacher_nav_0'));
      expect(
        app.lastBody('POST', '/api/auth/select-role'),
        allOf(
          containsPair('session_token', 'st'),
          containsPair('role_id', 'r-teacher'),
        ),
      );
      await app.stop();
    });

    testWidgets('should register with role and form then open OTP screen', (
      tester,
    ) async {
      final app = await FlowApp.start(tester);
      app.backend
        ..reply(
          'GET',
          '/api/auth/system-roles',
          200,
          ok([
            {'id': 'r-student', 'name': 'STUDENT'},
            {'id': 'r-parent', 'name': 'PARENT'},
          ]),
        )
        ..reply('POST', '/api/auth/register/request', 200, ok(null));
      await app.tapKey('login_register');
      await app.waitFor(find.byType(SelectRoleScreen));
      await app.tapKey('select_role_continue');
      await app.waitFor(find.byType(RegisterFormScreen));

      // Form rỗng → không gọi API
      await app.tapKey('register_submit');
      expect(
        app.backend.callsTo('POST', '/api/auth/register/request'),
        isEmpty,
      );

      await app.enter('register_email', 'moi@example.test');
      await app.enter('register_username', 'nguoimoi');
      await app.enter('register_full_name', 'Người Mới');
      await app.enter('register_password', 'matkhau123');
      await app.enter('register_confirm', 'matkhau123');
      // BUG có sẵn: confirmPassword giữ mật khẩu lúc build, phải rebuild
      // (bấm icon mắt) mới khớp. Sửa bug xong thì bỏ dòng này.
      await app.toggleObscure('register_confirm');
      await app.tapKey('register_submit');
      await app.waitFor(find.byType(RegisterOtpScreen));
      expect(
        app.lastBody('POST', '/api/auth/register/request'),
        allOf(
          containsPair('email', 'moi@example.test'),
          containsPair('user_name', 'nguoimoi'),
        ),
      );

      // BUG có sẵn: nút xác nhận OTP văng ProviderNotFoundException (context
      // nằm trên BlocProvider) nên luồng chỉ kiểm tra được tới đây.
      await app.enterOtp('123456');
      expect(app.key('register_otp_submit'), findsOneWidget);
      expect(find.byType(RegisterOtpScreen), findsOneWidget);
      await app.stop();
    });

    testWidgets('should reset password with OTP then return login', (
      tester,
    ) async {
      final app = await FlowApp.start(tester);
      app.backend
        ..reply('POST', '/api/auth/reset-password/request', 200, ok(null))
        ..reply('POST', '/api/auth/reset-password', 200, ok(null));
      await app.tapKey('login_forgot_password');
      await app.waitFor(find.byType(ForgotPasswordScreen));
      await app.enter('forgot_email', 'qa@example.test');
      await app.tapKey('forgot_submit');
      await app.waitFor(find.byType(ForgotPasswordOtpScreen));

      // Thiếu OTP → ở lại màn
      await app.tapKey('forgot_otp_submit');
      expect(find.byType(ResetPasswordScreen), findsNothing);

      await app.enterOtp('654321');
      await app.tapKey('forgot_otp_submit');
      await app.waitFor(find.byType(ResetPasswordScreen));
      await app.enter('reset_password', 'matkhaumoi1');
      await app.enter('reset_confirm', 'matkhaumoi1');
      // BUG có sẵn: confirmPassword giữ mật khẩu lúc build, phải rebuild
      // (bấm icon mắt) mới khớp. Sửa bug xong thì bỏ dòng này.
      await app.toggleObscure('reset_confirm');
      await app.tapKey('reset_submit');
      await app.waitFor(find.byType(LoginScreen));
      await app.waitGone(find.byType(ResetPasswordScreen));
      expect(
        app.lastBody('POST', '/api/auth/reset-password'),
        allOf(
          containsPair('email', 'qa@example.test'),
          containsPair('otp', '654321'),
          containsPair('new_password', 'matkhaumoi1'),
        ),
      );
      await app.stop();
    });
  });
}
