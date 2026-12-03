import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/account/bloc/delete_account/delete_account_cubit.dart';
import 'package:study/features/account/bloc/privacy/privacy_settings_cubit.dart';
import 'package:study/features/account/data/models/privacy_settings.dart';
import 'package:study/features/account/presentation/delete_account_screen.dart';
import 'package:study/features/account/presentation/privacy_settings_screen.dart';
import 'package:study/features/account/repository/account_repository.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _AuthRepository extends Mock implements AuthRepository {}

class _AccountRepository implements AccountRepository {
  bool failSave = false;
  final changes = <PrivacyChange>[];

  @override
  Future<ApiResult<PrivacySettings>> getPrivacySettings() async =>
      const Result.success(PrivacySettings());

  @override
  Future<ApiResult<PrivacySettings>> updatePrivacySettings(
    PrivacyChange change,
  ) async {
    changes.add(change);
    if (failSave) return const Result.failure(NetworkFailure());
    return Result.success(change.applyTo(const PrivacySettings()));
  }
}

void main() {
  late _AuthBloc authBloc;

  setUpAll(() => registerFallbackValue(AuthLoggedOut()));

  setUp(() {
    authBloc = _AuthBloc();
    when(() => authBloc.state).thenReturn(
      const AuthAuthenticated(
        user: UserModel(
          id: 'u1',
          email: 'an@example.com',
          username: 'an',
          fullName: 'Nguyễn An',
        ),
      ),
    );
  });

  Widget app(Widget child) => BlocProvider<AuthBloc>.value(
    value: authBloc,
    child: MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: child,
    ),
  );

  group('DeleteAccountScreen', () {
    late _AuthRepository repo;

    setUp(() => repo = _AuthRepository());

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        app(
          BlocProvider(
            create: (_) => DeleteAccountCubit(authRepository: repo),
            child: const DeleteAccountScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> submit(WidgetTester tester, String password) async {
      await tester.enterText(
        find.byKey(const Key('delete_account_password')),
        password,
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('delete_account_submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete_account_confirm')));
      await tester.pumpAndSettle();
    }

    testWidgets('should not ask to confirm before a password is typed', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('delete_account_submit')));
      await tester.pumpAndSettle();

      expect(find.text('Xoá tài khoản ngay?'), findsNothing);
    });

    testWidgets('should show wrong password under the field', (tester) async {
      final options = RequestOptions(path: '/api/auth/me');
      when(() => repo.deleteAccount(password: 'bad')).thenThrow(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: options,
            statusCode: 400,
            data: {'code': 'ERR_INVALID_PASSWORD', 'message': 'x'},
          ),
        ),
      );
      await pump(tester);

      await submit(tester, 'bad');

      expect(find.text('Mật khẩu không đúng'), findsOneWidget);
      verifyNever(() => authBloc.add(any()));
    });

    testWidgets('should log out after deleting', (tester) async {
      when(
        () => repo.deleteAccount(password: 'secret'),
      ).thenAnswer((_) async {});
      await pump(tester);

      await submit(tester, 'secret');

      verify(() => authBloc.add(any(that: isA<AuthLoggedOut>()))).called(1);
    });
  });

  group('PrivacySettingsScreen', () {
    late _AccountRepository repo;

    setUp(() => repo = _AccountRepository());

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        app(
          BlocProvider(
            create: (_) => PrivacySettingsCubit(repo)..load(),
            child: const PrivacySettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    bool selected(WidgetTester tester, String key) {
      final radio = tester.widget<Radio<Object?>>(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byWidgetPredicate((w) => w is Radio),
        ),
      );
      final group = tester.widget<RadioGroup<Object?>>(
        find.ancestor(
          of: find.byKey(ValueKey(key)),
          matching: find.byWidgetPredicate((w) => w is RadioGroup),
        ),
      );
      return group.groupValue == radio.value;
    }

    testWidgets('should save immediately when an option is chosen', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.byKey(const ValueKey('privacy_hidden')));
      await tester.pumpAndSettle();

      expect(repo.changes.single.toJson(), {'profile_visibility': 'hidden'});
      expect(find.text('Đã lưu'), findsOneWidget);
      expect(selected(tester, 'privacy_hidden'), isTrue);
    });

    testWidgets('should restore previous choice when saving fails', (
      tester,
    ) async {
      repo.failSave = true;
      await pump(tester);

      await tester.tap(find.byKey(const ValueKey('privacy_friends')).first);
      await tester.pumpAndSettle();

      expect(
        find.text('Chưa lưu được, đã trả lại lựa chọn cũ'),
        findsOneWidget,
      );
      expect(selected(tester, 'privacy_public'), isTrue);
    });
  });
}
