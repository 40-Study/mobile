import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/account/bloc/privacy/privacy_settings_cubit.dart';
import 'package:study/features/account/bloc/privacy/privacy_settings_state.dart';
import 'package:study/features/account/data/models/privacy_settings.dart';
import 'package:study/features/account/repository/account_repository.dart';

class _FakeRepo implements AccountRepository {
  ApiResult<PrivacySettings> getResult = const Result.success(
    PrivacySettings(),
  );
  ApiResult<PrivacySettings>? updateResult;

  @override
  Future<ApiResult<PrivacySettings>> getPrivacySettings() async => getResult;

  @override
  Future<ApiResult<PrivacySettings>> updatePrivacySettings(
    PrivacyChange change,
  ) async =>
      updateResult ?? Result.success(change.applyTo(const PrivacySettings()));
}

void main() {
  group('PrivacySettingsCubit', () {
    late _FakeRepo repo;

    setUp(() => repo = _FakeRepo());

    blocTest<PrivacySettingsCubit, PrivacySettingsState>(
      'change should keep the saved value and bump savedCount',
      build: () => PrivacySettingsCubit(repo),
      act: (c) async {
        await c.load();
        await c.change(
          const ProfileVisibilityChange(ProfileVisibility.friends),
        );
      },
      skip: 2,
      expect: () => [
        isA<PrivacySettingsState>().having(
          (s) => s.settings?.profileVisibility,
          'optimistic',
          ProfileVisibility.friends,
        ),
        isA<PrivacySettingsState>()
            .having((s) => s.savedCount, 'savedCount', 1)
            .having(
              (s) => s.settings?.profileVisibility,
              'saved',
              ProfileVisibility.friends,
            ),
      ],
    );

    blocTest<PrivacySettingsCubit, PrivacySettingsState>(
      'change should restore previous choice when save fails',
      build: () {
        repo.updateResult = const Result.failure(NetworkFailure());
        return PrivacySettingsCubit(repo);
      },
      act: (c) async {
        await c.load();
        await c.change(
          const LeaderboardDisplayChange(LeaderboardDisplay.anonymous),
        );
      },
      verify: (c) {
        expect(c.state.settings?.leaderboardDisplay, LeaderboardDisplay.name);
        expect(c.state.saveFailedCount, 1);
        expect(c.state.savedCount, 0);
      },
    );

    blocTest<PrivacySettingsCubit, PrivacySettingsState>(
      'load should emit failure when GET fails',
      build: () {
        repo.getResult = const Result.failure(NetworkFailure());
        return PrivacySettingsCubit(repo);
      },
      act: (c) => c.load(),
      verify: (c) => expect(c.state.status, PrivacySettingsStatus.failure),
    );
  });
}
