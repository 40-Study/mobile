import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/account/bloc/privacy/privacy_settings_cubit.dart';
import 'package:study/features/account/bloc/privacy/privacy_settings_state.dart';
import 'package:study/features/account/data/models/privacy_settings.dart';
import 'package:study/features/account/repository/account_repository.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở màn quyền riêng tư kèm cubit
void openPrivacySettings(BuildContext context) {
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) =>
            PrivacySettingsCubit(diContainer<AccountRepository>())..load(),
        child: const PrivacySettingsScreen(),
      ),
    ),
  );
}

/// Quyền riêng tư (GET/PUT /api/preferences/privacy): chọn là lưu ngay.
class PrivacySettingsScreen extends StatelessWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final auth = context.select<AuthBloc, AuthState>((b) => b.state);
    final user = auth is AuthAuthenticated ? auth.user : null;
    // Phụ huynh không có bảng xếp hạng/trạng thái học (giống web)
    final parent =
        auth is AuthAuthenticated &&
        (auth.roleName?.contains('PARENT') ?? false);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(l10n.privacySettings),
        centerTitle: false,
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<PrivacySettingsCubit, PrivacySettingsState>(
            listenWhen: (a, b) => a.savedCount != b.savedCount,
            listener: (context, _) => _toast(context, l10n.privacySaved),
          ),
          BlocListener<PrivacySettingsCubit, PrivacySettingsState>(
            listenWhen: (a, b) => a.saveFailedCount != b.saveFailedCount,
            listener: (context, _) => _toast(context, l10n.privacySaveFailed),
          ),
        ],
        child: BlocBuilder<PrivacySettingsCubit, PrivacySettingsState>(
          builder: (context, state) {
            final settings = state.settings;
            if (state.status == PrivacySettingsStatus.failure) {
              return AppStateView(
                icon: Icons.sync_problem_rounded,
                isError: true,
                title: l10n.privacyLoadFailed,
                actionLabel: l10n.tryAgainButton,
                onAction: () => context.read<PrivacySettingsCubit>().load(),
              );
            }
            if (settings == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final cubit = context.read<PrivacySettingsCubit>();
            final username = user?.username;
            final fullName = user?.fullName;
            return ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
              children: [
                _Group<ProfileVisibility>(
                  title: l10n.privacyProfileSection,
                  selected: settings.profileVisibility,
                  onSelected: (v) => cubit.change(ProfileVisibilityChange(v)),
                  options: [
                    (
                      ProfileVisibility.public,
                      l10n.privacyProfilePublic,
                      l10n.privacyProfilePublicHint,
                    ),
                    (
                      ProfileVisibility.friends,
                      l10n.privacyProfileFriends,
                      l10n.privacyProfileFriendsHint,
                    ),
                    (
                      ProfileVisibility.private,
                      l10n.privacyProfilePrivate,
                      l10n.privacyProfilePrivateHint,
                    ),
                    (
                      ProfileVisibility.hidden,
                      l10n.privacyProfileHidden,
                      l10n.privacyProfileHiddenHint,
                    ),
                  ],
                ),
                if (!parent) ...[
                  _Group<ActivityStatus>(
                    title: l10n.privacyActivitySection,
                    selected: settings.activityStatus,
                    onSelected: (v) => cubit.change(ActivityStatusChange(v)),
                    options: [
                      (
                        ActivityStatus.everyone,
                        l10n.privacyActivityEveryone,
                        null,
                      ),
                      (
                        ActivityStatus.friends,
                        l10n.privacyActivityFriends,
                        null,
                      ),
                      (ActivityStatus.none, l10n.privacyActivityNone, null),
                    ],
                  ),
                  _Group<LeaderboardDisplay>(
                    title: l10n.privacyLeaderboardSection,
                    selected: settings.leaderboardDisplay,
                    onSelected: (v) =>
                        cubit.change(LeaderboardDisplayChange(v)),
                    options: [
                      (
                        LeaderboardDisplay.name,
                        l10n.privacyLeaderboardName,
                        (fullName == null || fullName.isEmpty)
                            ? null
                            : fullName,
                      ),
                      (
                        LeaderboardDisplay.username,
                        l10n.privacyLeaderboardUsername,
                        (username == null || username.isEmpty)
                            ? null
                            : '@$username',
                      ),
                      (
                        LeaderboardDisplay.anonymous,
                        l10n.privacyLeaderboardAnonymous,
                        l10n.privacyLeaderboardAnonymousHint,
                      ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(duration: const Duration(seconds: 2), content: Text(message)),
      );
  }
}

/// Nhóm chọn một: tiêu đề + dòng phẳng có radio, ngăn bằng Divider mảnh.
class _Group<T> extends StatelessWidget {
  const _Group({
    required this.title,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  final String title;
  final T selected;
  final List<(T, String, String?)> options;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: tt.titleSmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        RadioGroup<T>(
          groupValue: selected,
          onChanged: (v) {
            if (v != null) onSelected(v);
          },
          child: AppRowGroup(
            surface: false,
            children: [
              for (final (value, label, hint) in options)
                AppListRow(
                  key: ValueKey(
                    'privacy_${value is Enum ? value.name : value}',
                  ),
                  title: label,
                  subtitle: hint,
                  onTap: () => onSelected(value),
                  showChevron: false,
                  trailing: Radio<T>(value: value),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
