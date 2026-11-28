import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/role_registration_screen.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/routes/router.dart';

class _AuthRepository extends Mock implements AuthRepository {}

const _student = RoleModel(id: 'sr-student', name: 'STUDENT');
const _parent = RoleModel(id: 'sr-parent', name: 'PARENT');
const _applicant = RoleModel(id: 'sr-applicant', name: 'TEACHER_APPLICANT');
const _owner = RoleModel(id: 'sr-owner', name: 'ORG_OWNER');
const _admin = RoleModel(id: 'sr-admin', name: 'SYSTEM_ADMIN');

AuthResponse _responseFor(String roleName) => AuthResponse(
  accessToken: 'at',
  refreshToken: 'rt',
  user: const UserModel(id: 'u1'),
  activeProfile: ProfileModel(id: 'usr-1', roleName: roleName),
);

void main() {
  group('RoleRegistrationScreen', () {
    late _AuthRepository repo;
    late AuthBloc authBloc;

    setUp(() {
      repo = _AuthRepository();
      authBloc = AuthBloc(repo);
    });

    tearDown(() => authBloc.close());

    void stubSelect(Future<AuthResponse> Function() answer) {
      when(
        () => repo.selectRole(
          sessionToken: any(named: 'sessionToken'),
          roleId: any(named: 'roleId'),
          roleType: any(named: 'roleType'),
          organizationId: any(named: 'organizationId'),
        ),
      ).thenAnswer((_) => answer());
    }

    // Repo thật lưu session trong selectRole → AuthBloc đọc lại từ storage
    void stubSavedSession(AuthResponse response) {
      when(() => repo.isLoggedIn()).thenAnswer((_) async => true);
      when(() => repo.getSavedUser()).thenAnswer((_) async => response.user);
      when(
        () => repo.getSavedProfile(),
      ).thenAnswer((_) async => response.activeProfile);
    }

    Future<void> pump(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
    }) async {
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AuthRepository>.value(value: repo),
            RepositoryProvider<NavigationService>.value(
              value: NavigationService(navigatorKey: key),
            ),
          ],
          child: BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: MaterialApp(
              navigatorKey: key,
              locale: locale,
              supportedLocales: appSupportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              home: const RoleRegistrationScreen(sessionToken: 'sess-1'),
              // Stub route để assert đích điều hướng
              onGenerateRoute: (settings) => MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => Scaffold(body: Text('route:${settings.name}')),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should list only self-service roles returned by backend', (
      tester,
    ) async {
      when(() => repo.getSystemRoles()).thenAnswer(
        (_) async => [_admin, _owner, _applicant, _parent, _student],
      );
      await pump(tester);

      expect(find.byKey(const Key('role-option-STUDENT')), findsOneWidget);
      expect(find.byKey(const Key('role-option-PARENT')), findsOneWidget);
      expect(
        find.byKey(const Key('role-option-TEACHER_APPLICANT')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('role-option-ORG_OWNER')), findsNothing);
      expect(find.byKey(const Key('role-option-SYSTEM_ADMIN')), findsNothing);
      // Chưa chọn role thì chưa cho submit
      final button = tester.widget<FilledButton>(
        find.byKey(const Key('role-registration-submit')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('should render English copy when locale is en', (tester) async {
      when(
        () => repo.getSystemRoles(),
      ).thenAnswer((_) async => [_applicant, _student]);
      await pump(tester, locale: const Locale('en'));

      expect(find.text('Choose your role'), findsOneWidget);
      expect(find.text('Apply to become a teacher'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Sign in with another account'), findsOneWidget);
      expect(find.text('Chọn vai trò của bạn'), findsNothing);
    });

    testWidgets('should show English load error when roles fail on en', (
      tester,
    ) async {
      when(() => repo.getSystemRoles()).thenThrow(Exception('offline'));
      await pump(tester, locale: const Locale('en'));

      expect(find.text("Couldn't load the list of roles"), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('should show l10n network error on en for connectionError', (
      tester,
    ) async {
      when(() => repo.getSystemRoles()).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/roles/system'),
          type: DioExceptionType.connectionError,
        ),
      );
      await pump(tester, locale: const Locale('en'));

      expect(find.text('Network connection error'), findsOneWidget);
      expect(find.text('Đã có lỗi xảy ra'), findsNothing);
    });

    testWidgets('should show l10n timeout on en when select-role times out', (
      tester,
    ) async {
      when(() => repo.getSystemRoles()).thenAnswer((_) async => [_student]);
      stubSelect(
        () => Future.error(
          DioException(
            requestOptions: RequestOptions(path: '/api/auth/select-role'),
            type: DioExceptionType.receiveTimeout,
          ),
        ),
      );
      await pump(tester, locale: const Locale('en'));

      await tester.tap(find.byKey(const Key('role-registration-submit')));
      await tester.pump();

      expect(
        find.text('The connection is too slow, please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('should fall back to l10n on en when 5xx body has no message', (
      tester,
    ) async {
      final options = RequestOptions(path: '/api/roles/system');
      when(() => repo.getSystemRoles()).thenThrow(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(requestOptions: options, statusCode: 502),
        ),
      );
      await pump(tester, locale: const Locale('en'));

      expect(find.text("Couldn't load the list of roles"), findsOneWidget);
    });

    testWidgets('should enable submit right away when only one role exists', (
      tester,
    ) async {
      when(() => repo.getSystemRoles()).thenAnswer((_) async => [_student]);
      await pump(tester);

      final button = tester.widget<FilledButton>(
        find.byKey(const Key('role-registration-submit')),
      );
      expect(button.onPressed, isNotNull);
    });

    testWidgets('should show retry when roles fail to load', (tester) async {
      var calls = 0;
      when(() => repo.getSystemRoles()).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw Exception('offline');
        return [_student];
      });
      await pump(tester);

      expect(find.text('Không tải được danh sách vai trò'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('role-option-STUDENT')), findsOneWidget);
    });

    testWidgets(
      'should log in with selected role and open app shell for that role',
      (tester) async {
        when(
          () => repo.getSystemRoles(),
        ).thenAnswer((_) async => [_student, _parent]);
        stubSelect(() async => _responseFor('PARENT'));
        stubSavedSession(_responseFor('PARENT'));
        await pump(tester);

        await tester.tap(find.byKey(const Key('role-option-PARENT')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('role-registration-submit')));
        await tester.pumpAndSettle();

        verify(
          () => repo.selectRole(
            sessionToken: 'sess-1',
            roleId: 'sr-parent',
            roleType: 'system',
            organizationId: null,
          ),
        ).called(1);
        expect(find.text('route:${Routes.app}'), findsOneWidget);
        // AuthBloc tạo ngoài fake zone → chờ event loop thật
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        final state = authBloc.state;
        expect(state, isA<AuthAuthenticated>());
        expect((state as AuthAuthenticated).activeProfile?.roleName, 'PARENT');
      },
    );

    testWidgets('should send one request when submit is tapped repeatedly', (
      tester,
    ) async {
      final completer = Completer<AuthResponse>();
      when(() => repo.getSystemRoles()).thenAnswer((_) async => [_applicant]);
      stubSelect(() => completer.future);
      await pump(tester);

      final submit = find.byKey(const Key('role-registration-submit'));
      await tester.tap(submit);
      await tester.pump();
      await tester.tap(submit, warnIfMissed: false);
      await tester.pump();
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);

      stubSavedSession(_responseFor('TEACHER_APPLICANT'));
      completer.complete(_responseFor('TEACHER_APPLICANT'));
      await tester.pumpAndSettle();

      verify(
        () => repo.selectRole(
          sessionToken: any(named: 'sessionToken'),
          roleId: any(named: 'roleId'),
          roleType: any(named: 'roleType'),
          organizationId: any(named: 'organizationId'),
        ),
      ).called(1);
      expect(find.text('route:${Routes.app}'), findsOneWidget);
    });

    testWidgets('should return to login with message when session expired', (
      tester,
    ) async {
      final options = RequestOptions(path: '/api/auth/select-role');
      when(() => repo.getSystemRoles()).thenAnswer((_) async => [_student]);
      stubSelect(
        () => Future.error(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: options,
              statusCode: 400,
              data: {
                'message': 'Select role failed',
                'error': 'session expired or invalid, please login again',
              },
            ),
          ),
        ),
      );
      await pump(tester);

      await tester.tap(find.byKey(const Key('role-registration-submit')));
      await tester.pumpAndSettle();

      expect(find.text('route:${Routes.login}'), findsOneWidget);
      expect(
        find.text(
          'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại để chọn vai trò.',
        ),
        findsOneWidget,
      );
      expect(authBloc.state, isNot(isA<AuthAuthenticated>()));
    });
    testWidgets(
      'should block leaving the screen while select-role is pending',
      (tester) async {
        final completer = Completer<AuthResponse>();
        when(() => repo.getSystemRoles()).thenAnswer((_) async => [_student]);
        stubSelect(() => completer.future);
        await pump(tester);

        final switchAccount = find.byKey(
          const Key('role-registration-switch-account'),
        );
        expect(tester.widget<TextButton>(switchAccount).onPressed, isNotNull);

        await tester.tap(find.byKey(const Key('role-registration-submit')));
        await tester.pump();

        expect(tester.widget<TextButton>(switchAccount).onPressed, isNull);
        final popScope = tester.widget<PopScope<Object?>>(
          find.byWidgetPredicate((w) => w is PopScope),
        );
        expect(popScope.canPop, isFalse);

        stubSavedSession(_responseFor('STUDENT'));
        completer.complete(_responseFor('STUDENT'));
        await tester.pumpAndSettle();
        expect(find.text('route:${Routes.app}'), findsOneWidget);
      },
    );
  });
}
