import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/notification_settings/notification_settings_cubit.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_models.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_repository.dart';

typedef _Changes = Map<NotificationPushSetting, bool>;

/// Repo giả: mỗi call trả Completer để test điều khiển thứ tự phản hồi.
class _Repo implements NotificationSettingsRepository {
  final fetches = <Completer<ApiResult<NotificationSettings>>>[];
  final updates = <(_Changes, Completer<ApiResult<NotificationSettings>>)>[];

  @override
  Future<ApiResult<NotificationSettings>> fetch() {
    final c = Completer<ApiResult<NotificationSettings>>();
    fetches.add(c);
    return c.future;
  }

  @override
  Future<ApiResult<NotificationSettings>> update(_Changes changes) {
    final c = Completer<ApiResult<NotificationSettings>>();
    updates.add((Map.of(changes), c));
    return c.future;
  }
}

const _c = NotificationPushSetting.courseUpdates;
const _p = NotificationPushSetting.promotions;
const _a = NotificationPushSetting.achievements;

NotificationSettings _settings({
  bool course = true,
  bool promotions = false,
  bool achievements = true,
}) => NotificationSettings({
  _c: course,
  NotificationPushSetting.quizReminders: true,
  _p: promotions,
  _a: achievements,
  NotificationPushSetting.streakReminders: true,
  NotificationPushSetting.childFocusAlerts: true,
});

ApiResult<NotificationSettings> _ok(NotificationSettings s) =>
    Result.success(s);

const ApiResult<NotificationSettings> _fail = Result.failure(NetworkFailure());

Future<void> _tick() => Future<void>.delayed(Duration.zero);

void main() {
  group('NotificationSettingsCubit', () {
    late _Repo repo;
    late NotificationSettingsCubit cubit;

    setUp(() {
      repo = _Repo();
      cubit = NotificationSettingsCubit(repo);
    });

    tearDown(() => cubit.close());

    Future<void> loaded([NotificationSettings? s]) async {
      final f = cubit.load();
      repo.fetches.last.complete(_ok(s ?? _settings()));
      await f;
    }

    test('should load settings and expose failure on error', () async {
      final f = cubit.load();
      expect(cubit.state.status, NotificationSettingsStatus.loading);
      repo.fetches.single.complete(_fail);
      await f;
      expect(cubit.state.status, NotificationSettingsStatus.failure);
      expect(cubit.state.loadFailure, isA<NetworkFailure>());

      await loaded();
      expect(cubit.state.status, NotificationSettingsStatus.success);
      expect(cubit.state.loadFailure, isNull);
      expect(cubit.state.settings, _settings());
    });

    test('should not start a second load while one is in flight', () async {
      unawaited(cubit.load());
      unawaited(cubit.load());
      expect(repo.fetches, hasLength(1));
    });

    test('should ignore toggles before settings are loaded', () async {
      cubit.toggle(_c, false);
      expect(repo.updates, isEmpty);
    });

    test('should apply optimistically then take server value', () async {
      await loaded();
      cubit.toggle(_p, true);
      expect(cubit.state.settings![_p], isTrue);
      expect(repo.updates.single.$1, {_p: true});

      // Server trả khác (vd. đã bị đổi ở web) → hiển thị theo server
      repo.updates.single.$2.complete(
        _ok(_settings(promotions: true, achievements: false)),
      );
      await _tick();
      expect(cubit.state.settings![_p], isTrue);
      expect(cubit.state.settings![_a], isFalse);
      expect(cubit.state.saveFailureCount, 0);
    });

    test('should revert to server value and report failure', () async {
      await loaded();
      cubit.toggle(_c, false);
      expect(cubit.state.settings![_c], isFalse);

      repo.updates.single.$2.complete(_fail);
      await _tick();

      expect(cubit.state.settings![_c], isTrue);
      expect(cubit.state.saveFailure, isA<NetworkFailure>());
      expect(cubit.state.saveFailureCount, 1);
    });

    test('should send one request at a time and merge rapid taps', () async {
      await loaded();
      cubit
        ..toggle(_c, false)
        ..toggle(_p, true)
        ..toggle(_c, true)
        ..toggle(_a, false);
      expect(repo.updates, hasLength(1));
      expect(repo.updates.first.$1, {_c: false});
      // Optimistic giữ lần bấm cuối
      expect(
        cubit.state.settings,
        _settings(promotions: true, achievements: false),
      );

      // Phản hồi cũ không được ghi đè lần bấm mới
      repo.updates.first.$2.complete(_ok(_settings(course: false)));
      await _tick();
      expect(
        cubit.state.settings,
        _settings(promotions: true, achievements: false),
      );

      expect(repo.updates, hasLength(2));
      expect(repo.updates[1].$1, {_c: true, _p: true, _a: false});
      repo.updates[1].$2.complete(
        _ok(_settings(promotions: true, achievements: false)),
      );
      await _tick();
      expect(repo.updates, hasLength(2));
      expect(
        cubit.state.settings,
        _settings(promotions: true, achievements: false),
      );
    });

    test(
      'should revert queued taps to last confirmed value on failure',
      () async {
        await loaded();
        cubit.toggle(_c, false);
        repo.updates.first.$2.complete(_ok(_settings(course: false)));
        cubit.toggle(_p, true);
        await _tick();
        repo.updates[1].$2.complete(_fail);
        await _tick();

        expect(cubit.state.settings, _settings(course: false));
        expect(cubit.state.saveFailureCount, 1);
      },
    );

    test('should not emit after close while saving', () async {
      await loaded();
      cubit.toggle(_c, false);
      await cubit.close();
      repo.updates.single.$2.complete(_ok(_settings(course: false)));
      await _tick();
      expect(cubit.isClosed, isTrue);
    });
  });
}
