import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/bloc/locale/locale_cubit.dart';
import 'package:study/bloc/theme/theme_cubit.dart';
import 'package:study/core/error/result.dart';
import 'package:study/data/locale_storage.dart';
import 'package:study/data/theme_storage.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/student/bloc/notification/notification_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_event.dart';
import 'package:study/features/student/presentation/notification/widgets/widgets.dart';
import 'package:study/features/student/presentation/settings/settings_screen.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/repository/theme_repository.dart';

import '../../integration/student/support/student_it_harness.dart';

class _Repo extends Mock implements StudentRepository {}

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

_AuthBloc _authAs(String role) {
  final auth = _AuthBloc();
  when(() => auth.state).thenReturn(
    AuthAuthenticated(
      user: const UserModel(id: 'u'),
      activeProfile: ProfileModel(id: 'p', roleName: role),
    ),
  );
  return auth;
}

// Khung card viền của nhóm cài đặt (kiểu học sinh/phụ huynh)
final _borderedGroup = find.byWidgetPredicate(
  (w) =>
      w is DecoratedBox &&
      w.decoration is BoxDecoration &&
      (w.decoration as BoxDecoration).border is Border &&
      // Khung 4 cạnh, không tính đường kẻ dưới tiêu đề
      ((w.decoration as BoxDecoration).border! as Border).isUniform &&
      ((w.decoration as BoxDecoration).border! as Border).top.style !=
          BorderStyle.none,
);

void main() {
  group('NotificationView', () {
    late _Repo repo;
    setUp(() {
      repo = _Repo();
      when(() => repo.getNotifications(page: any(named: 'page'))).thenAnswer(
        (_) async =>
            Result.success((items: const [], hasMore: false, unreadCount: 0)),
      );
      when(
        () => repo.getUnreadNotificationCount(),
      ).thenAnswer((_) async => const Result.success(0));
    });

    Future<void> pump(WidgetTester tester, VoidCallback? onSettings) async {
      await tester.pumpWidget(
        studentApp(
          BlocProvider(
            create: (_) =>
                NotificationBloc(repo)..add(const NotificationStarted()),
            child: NotificationView(onSettings: onSettings),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should show settings gear only when a handler is given', (
      tester,
    ) async {
      await pump(tester, null);
      expect(find.byKey(const Key('notification_settings')), findsNothing);

      var opened = 0;
      await pump(tester, () => opened++);
      await tester.tap(find.byKey(const Key('notification_settings')));
      expect(opened, 1);
    });
  });

  group('SettingsScreen', () {
    late LocaleCubit locale;
    late ThemeCubit theme;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'app_locale': 'vi'});
      PackageInfo.setMockInitialValues(
        appName: '40Study',
        packageName: 'com.example.study',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '',
      );
      final prefs = await SharedPreferences.getInstance();
      locale = LocaleCubit(SharedPreferencesLocaleStorage(prefs));
      theme = ThemeCubit(
        ThemeRepositoryImpl(SharedPreferencesThemeStorage(prefs)),
      );
    });

    tearDown(() async {
      await locale.close();
      await theme.close();
    });

    Future<void> pump(WidgetTester tester, String role) async {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: locale),
            BlocProvider.value(value: theme),
            BlocProvider<AuthBloc>.value(value: _authAs(role)),
          ],
          child: studentApp(const SettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should render flat rows with reminders for teachers', (
      tester,
    ) async {
      await pump(tester, 'TEACHER');
      expect(_borderedGroup, findsNothing);
      expect(
        find.byKey(const Key('settings_teacher_reminders')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('should keep bordered groups for students', (tester) async {
      await pump(tester, 'STUDENT');
      expect(_borderedGroup, findsWidgets);
      expect(find.byKey(const Key('settings_teacher_reminders')), findsNothing);
    });
  });
}
