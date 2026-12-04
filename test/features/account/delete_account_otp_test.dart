import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/account/bloc/delete_account/delete_account_cubit.dart';
import 'package:study/features/account/bloc/delete_account/delete_account_state.dart';
import 'package:study/features/account/presentation/delete_account_screen.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _AuthRepository extends Mock implements AuthRepository {}

DioException _dioError(int status, Map<String, dynamic> body) {
  final options = RequestOptions(path: '/api/auth/me');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

void main() {
  group('DeleteAccountCubit OTP', () {
    late _AuthRepository repo;

    setUp(() => repo = _AuthRepository());

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'requestOtp should keep expires_in_seconds, not the code',
      setUp: () => when(
        () => repo.requestDeleteAccountOtp(),
      ).thenAnswer((_) async => 300),
      build: () => DeleteAccountCubit(authRepository: repo),
      act: (c) => c.requestOtp(),
      expect: () => const [
        DeleteAccountState(otpStatus: DeleteOtpStatus.sending),
        DeleteAccountState(
          otpStatus: DeleteOtpStatus.sent,
          otpExpiresInSeconds: 300,
        ),
      ],
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'submitOtp should send otp and succeed',
      setUp: () => when(
        () => repo.deleteAccount(otp: '123456'),
      ).thenAnswer((_) async {}),
      build: () => DeleteAccountCubit(authRepository: repo),
      act: (c) => c.submitOtp('123456'),
      expect: () => const [
        DeleteAccountState(status: DeleteAccountStatus.submitting),
        DeleteAccountState(status: DeleteAccountStatus.success),
      ],
      verify: (_) => verify(() => repo.deleteAccount(otp: '123456')).called(1),
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'submitOtp should ignore code that is not 6 digits',
      build: () => DeleteAccountCubit(authRepository: repo),
      act: (c) => c.submitOtp('12a4'),
      expect: () => const <DeleteAccountState>[],
    );

    blocTest<DeleteAccountCubit, DeleteAccountState>(
      'ERR_HAS_PASSWORD should switch to password method',
      setUp: () => when(
        () => repo.requestDeleteAccountOtp(),
      ).thenThrow(_dioError(400, {'code': 'ERR_HAS_PASSWORD', 'message': 'x'})),
      build: () => DeleteAccountCubit(authRepository: repo),
      act: (c) => c.requestOtp(),
      skip: 1,
      expect: () => const [
        DeleteAccountState(
          status: DeleteAccountStatus.failure,
          error: DeleteAccountError.hasPassword,
          method: DeleteAccountMethod.password,
        ),
      ],
    );

    test('should map backend OTP codes', () {
      DeleteAccountError map(int status, String? code) => mapDeleteAccountError(
        _dioError(status, {'code': ?code, 'message': 'x'}),
        requestingOtp: true,
      );
      expect(map(400, 'ERR_OTP_REQUIRED'), DeleteAccountError.otpRequired);
      expect(map(400, 'ERR_INVALID_OTP'), DeleteAccountError.invalidOtp);
      expect(map(400, 'ERR_OTP_EXPIRED'), DeleteAccountError.otpExpired);
      expect(
        map(429, 'ERR_OTP_TOO_MANY_ATTEMPTS'),
        DeleteAccountError.otpTooManyAttempts,
      );
      expect(
        map(400, 'ERR_PASSWORD_REQUIRED'),
        DeleteAccountError.passwordRequired,
      );
      expect(
        map(503, 'ERR_OTP_UNAVAILABLE'),
        DeleteAccountError.otpUnavailable,
      );
      expect(map(429, null), DeleteAccountError.otpRateLimited);
    });
  });

  group('DeleteAccountScreen OAuth account', () {
    late _AuthBloc authBloc;
    late _AuthRepository repo;

    setUpAll(() => registerFallbackValue(AuthLoggedOut()));

    setUp(() {
      authBloc = _AuthBloc();
      repo = _AuthRepository();
      when(() => authBloc.state).thenReturn(
        const AuthAuthenticated(
          user: UserModel(
            id: 'u1',
            email: 'an@example.com',
            fullName: 'Nguyễn An',
            hasPassword: false,
          ),
        ),
      );
    });

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: BlocProvider(
              create: (_) => DeleteAccountCubit(authRepository: repo),
              child: const DeleteAccountScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should ask for OTP instead of password', (tester) async {
      await pump(tester);

      expect(find.byKey(const Key('delete_account_password')), findsNothing);
      expect(find.byKey(const Key('delete_account_otp')), findsOneWidget);
      expect(find.textContaining('Quên mật khẩu'), findsNothing);
    });

    testWidgets('should send code, then delete with OTP and log out', (
      tester,
    ) async {
      when(() => repo.requestDeleteAccountOtp()).thenAnswer((_) async => 300);
      when(() => repo.deleteAccount(otp: '654321')).thenAnswer((_) async {});
      await pump(tester);

      await tester.ensureVisible(
        find.byKey(const Key('delete_account_send_otp')),
      );
      await tester.tap(find.byKey(const Key('delete_account_send_otp')));
      await tester.pumpAndSettle();
      expect(
        find.text('Đã gửi mã tới email, hiệu lực 5 phút.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('delete_account_otp')),
        '654321',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('delete_account_submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete_account_confirm')));
      await tester.pumpAndSettle();

      verify(() => repo.deleteAccount(otp: '654321')).called(1);
      verify(() => authBloc.add(any(that: isA<AuthLoggedOut>()))).called(1);
    });

    testWidgets('should show invalid OTP under the field', (tester) async {
      when(
        () => repo.deleteAccount(otp: '111111'),
      ).thenThrow(_dioError(400, {'code': 'ERR_INVALID_OTP', 'message': 'x'}));
      await pump(tester);

      await tester.enterText(
        find.byKey(const Key('delete_account_otp')),
        '111111',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('delete_account_submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete_account_confirm')));
      await tester.pumpAndSettle();

      expect(find.text('Mã xác nhận không đúng'), findsOneWidget);
      verifyNever(() => authBloc.add(any()));
    });
  });
}
