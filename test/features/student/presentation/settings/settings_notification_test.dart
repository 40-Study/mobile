import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/bloc/locale/locale_cubit.dart';
import 'package:study/bloc/theme/theme_cubit.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/data/locale_storage.dart';
import 'package:study/data/theme_storage.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/student/bloc/notification_settings/notification_settings_cubit.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_models.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_repository.dart';
import 'package:study/features/student/presentation/settings/settings_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/repository/theme_repository.dart';

import '../../../../integration/student/support/student_it_harness.dart';

/// Repo giả: kết quả fetch/update theo hàng đợi; ghi lại body PUT.
class _Repo implements NotificationSettingsRepository {
  final fetchResults = <ApiResult<NotificationSettings>>[];
  final updateResults = <ApiResult<NotificationSettings>>[];
  final updates = <Map<NotificationPushSetting, bool>>[];
  var fetchCount = 0;

  @override
  Future<ApiResult<NotificationSettings>> fetch() async {
    fetchCount++;
    return fetchResults.removeAt(0);
  }

  @override
  Future<ApiResult<NotificationSettings>> update(
    Map<NotificationPushSetting, bool> changes,
  ) async {
    updates.add(Map.of(changes));
    return updateResults.removeAt(0);
  }
}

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

/// Học viên không có cảnh báo con mất tập trung (chỉ phụ huynh).
final _learnerSettings = [
  for (final s in NotificationPushSetting.values)
    if (s != NotificationPushSetting.childFocusAlerts) s,
];

NotificationSettings _settings({bool promotions = false}) =>
    NotificationSettings({
      for (final s in NotificationPushSetting.values)
        s: s == NotificationPushSetting.promotions ? promotions : true,
    });

void main() {
  group('SettingsScreen notifications', () {
    late SharedPreferences prefs;
    late _Repo repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'app_locale': 'vi'});
      PackageInfo.setMockInitialValues(
        appName: 'ForteX',
        packageName: 'com.example.study',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '',
      );
      prefs = await SharedPreferences.getInstance();
      repo = _Repo();
      diContainer.registerFactory<NotificationSettingsCubit>(
        () => NotificationSettingsCubit(repo),
      );
    });

    tearDown(() => diContainer.unregister<NotificationSettingsCubit>());

    Future<AppLocalizations> pump(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
      String? role,
    }) async {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            if (role != null)
              BlocProvider<AuthBloc>.value(value: _authAs(role)),
            BlocProvider(
              create: (_) => LocaleCubit(SharedPreferencesLocaleStorage(prefs)),
            ),
            BlocProvider(
              create: (_) => ThemeCubit(
                ThemeRepositoryImpl(SharedPreferencesThemeStorage(prefs)),
              ),
            ),
          ],
          child: studentApp(const SettingsScreen(), locale: locale),
        ),
      );
      await tester.pumpAndSettle();
      return AppLocalizations.of(tester.element(find.byType(SettingsScreen)))!;
    }

    Switch switchOf(WidgetTester tester, NotificationPushSetting s) =>
        tester.widget<Switch>(
          find.descendant(
            of: find.byKey(Key('settings_notif_${s.apiKey}')),
            matching: find.byType(Switch),
          ),
        );

    testWidgets('should show five push switches with server values', (
      tester,
    ) async {
      repo.fetchResults.add(Result.success(_settings()));
      final l10n = await pump(tester);

      expect(find.text(l10n.settingsNotifications), findsOneWidget);
      for (final s in _learnerSettings) {
        expect(
          switchOf(tester, s).value,
          s != NotificationPushSetting.promotions,
          reason: s.name,
        );
      }
      expect(find.text(l10n.settingsNotifNote), findsOneWidget);
      expect(
        find.byKey(const Key('settings_notif_push_child_focus_alerts')),
        findsNothing,
      );
      // email_* chưa có nơi gửi → không hiện
      expect(find.text(l10n.settingsEmailNotifications), findsNothing);
      expectNoRenderErrors(tester);
    });

    testWidgets('parent: shows child focus alert switch with hint and saves', (
      tester,
    ) async {
      repo.fetchResults.add(Result.success(_settings()));
      repo.updateResults.add(
        Result.success(
          _settings().withValue(
            NotificationPushSetting.childFocusAlerts,
            false,
          ),
        ),
      );
      final l10n = await pump(tester, role: 'PARENT');

      const key = Key('settings_notif_push_child_focus_alerts');
      await tester.scrollUntilVisible(find.byKey(key), 200);
      expect(find.text(l10n.settingsNotifChildFocusAlerts), findsOneWidget);
      expect(find.text(l10n.settingsNotifChildFocusAlertsHint), findsOneWidget);
      expect(
        switchOf(tester, NotificationPushSetting.childFocusAlerts).value,
        isTrue,
      );

      // Cuộn hẳn vào giữa: switch có thể nằm sát mép dưới sau scrollUntilVisible
      await tester.ensureVisible(find.byKey(key));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
      expect(repo.updates, [
        {NotificationPushSetting.childFocusAlerts: false},
      ]);
      expect(
        switchOf(tester, NotificationPushSetting.childFocusAlerts).value,
        isFalse,
      );
      expectNoRenderErrors(tester);
    });

    testWidgets('should save toggle and keep server value', (tester) async {
      repo.fetchResults.add(Result.success(_settings()));
      repo.updateResults.add(Result.success(_settings(promotions: true)));
      await pump(tester);

      await tester.tap(find.byKey(const Key('settings_notif_push_promotions')));
      await tester.pumpAndSettle();

      expect(repo.updates, [
        {NotificationPushSetting.promotions: true},
      ]);
      expect(
        switchOf(tester, NotificationPushSetting.promotions).value,
        isTrue,
      );
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('should revert switch and show snackbar when save fails', (
      tester,
    ) async {
      repo.fetchResults.add(Result.success(_settings()));
      repo.updateResults.add(const Result.failure(NetworkFailure()));
      final l10n = await pump(tester);

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('settings_notif_push_course_updates')),
          matching: find.byType(Switch),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        switchOf(tester, NotificationPushSetting.courseUpdates).value,
        isTrue,
      );
      expect(find.text(l10n.settingsNotifSaveFailed), findsOneWidget);
    });

    testWidgets('should show load error and retry', (tester) async {
      repo.fetchResults
        ..add(const Result.failure(NetworkFailure()))
        ..add(Result.success(_settings()));
      final l10n = await pump(tester, locale: const Locale('en'));

      expect(find.byKey(const Key('settings_notif_error')), findsOneWidget);
      expect(
        find.text(l10n.settingsNotifLoadFailed(l10n.errorNetworkError)),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('settings_notif_retry')));
      await tester.pumpAndSettle();

      expect(repo.fetchCount, 2);
      expect(find.byKey(const Key('settings_notif_error')), findsNothing);
      expect(find.byType(Switch), findsNWidgets(5));
    });

    testWidgets('should show loading indicator while fetching', (tester) async {
      final pending = Completer<ApiResult<NotificationSettings>>();
      diContainer.unregister<NotificationSettingsCubit>();
      diContainer.registerFactory<NotificationSettingsCubit>(
        () => NotificationSettingsCubit(_PendingRepo(pending.future)),
      );
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => LocaleCubit(SharedPreferencesLocaleStorage(prefs)),
            ),
            BlocProvider(
              create: (_) => ThemeCubit(
                ThemeRepositoryImpl(SharedPreferencesThemeStorage(prefs)),
              ),
            ),
          ],
          child: studentApp(const SettingsScreen()),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('settings_notif_loading')), findsOneWidget);
      pending.complete(Result.success(_settings()));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings_notif_loading')), findsNothing);
    });

    for (final language in ['vi', 'en']) {
      for (final entry in kStudentViewports.entries) {
        testWidgets(
          'should render $language at ${entry.key} x2.0 without overflow',
          (tester) async {
            setViewport(tester, entry.value, textScale: 2);
            repo.fetchResults.add(Result.success(_settings()));
            await pump(tester, locale: Locale(language));
            expectNoRenderErrors(tester);
          },
        );
      }
    }
  });
}

class _PendingRepo implements NotificationSettingsRepository {
  _PendingRepo(this._fetch);

  final Future<ApiResult<NotificationSettings>> _fetch;

  @override
  Future<ApiResult<NotificationSettings>> fetch() => _fetch;

  @override
  Future<ApiResult<NotificationSettings>> update(
    Map<NotificationPushSetting, bool> changes,
  ) => throw UnimplementedError();
}
