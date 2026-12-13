import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/bloc/account/account_cubit.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/bloc/profile/profile_cubit.dart';
import 'package:study/features/auth/bloc/profile/profile_state.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/edit_profile_screen.dart';
import 'package:study/features/auth/presentation/security_screen.dart';
import 'package:study/features/auth/presentation/utils/profile_switch_failure_text.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/presentation/profile/widgets/widgets.dart';
import 'package:study/features/student/presentation/settings/help_center_screen.dart';
import 'package:study/features/student/presentation/settings/settings_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

typedef AccountHeaderBuilder =
    Widget Function(
      BuildContext context,
      UserModel user,
      ProfileModel? activeProfile,
    );

/// Shared identity and account actions. Role wrappers supply only their own
/// optional settings; teaching, organization and learning state stay outside.
class SharedAccountContent extends StatelessWidget {
  const SharedAccountContent({
    super.key,
    this.header,
    this.roleSettings,
    this.headerBuilder,
    this.roleSections,
  });

  /// Header cố định phía trên list (không cuộn).
  final Widget? header;
  final List<SettingItem> Function(BuildContext)? roleSettings;

  /// Header cuộn cùng list, tự lo status bar; có thì thông tin hồ sơ nằm
  /// trong header nên thân màn chỉ còn nút sửa hồ sơ thay cho [ProfileCard].
  final AccountHeaderBuilder? headerBuilder;

  /// Nhóm dòng riêng của vai trò, chèn sau nhóm Tài khoản.
  final List<Widget> Function(BuildContext)? roleSections;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
    builder: (context, auth) {
      if (auth is! AuthAuthenticated) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return BlocProvider(
        create: (_) =>
            ProfileCubit(authRepository: context.read<AuthRepository>())
              ..loadProfiles(),
        child: _AccountBody(
          user: auth.user,
          activeProfile: auth.activeProfile,
          header: header,
          roleSettings: roleSettings,
          headerBuilder: headerBuilder,
          roleSections: roleSections,
        ),
      );
    },
  );
}

class _AccountBody extends StatelessWidget {
  const _AccountBody({
    required this.user,
    this.activeProfile,
    this.header,
    this.roleSettings,
    this.headerBuilder,
    this.roleSections,
  });
  final UserModel user;
  final ProfileModel? activeProfile;
  final Widget? header;
  final List<SettingItem> Function(BuildContext)? roleSettings;
  final AccountHeaderBuilder? headerBuilder;
  final List<Widget> Function(BuildContext)? roleSections;

  void _open(BuildContext context, Widget screen) => Navigator.of(
    context,
  ).push<void>(MaterialPageRoute<void>(builder: (_) => screen));

  void _edit(BuildContext context) => _open(
    context,
    BlocProvider(
      create: (_) =>
          AccountCubit(authRepository: context.read<AuthRepository>())
            ..loadAccount(),
      child: const EditProfileScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final scrollHeader = headerBuilder?.call(context, user, activeProfile);
    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        top: scrollHeader == null,
        bottom: false,
        child: Column(
          children: [
            ?header,
            Expanded(
              child: BlocConsumer<ProfileCubit, ProfileState>(
                listener: (context, state) {
                  if (state is ProfileSwitched && state.authResponse != null) {
                    context.read<AuthBloc>().add(
                      AuthProfileSwitched(state.authResponse!),
                    );
                  } else if (state is ProfileSwitchFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          profileSwitchFailureText(
                            AppLocalizations.of(context)!,
                            state,
                          ),
                        ),
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  final profiles = switch (state) {
                    ProfileLoaded(:final profiles) => profiles,
                    ProfileSwitching(:final profiles) => profiles,
                    ProfileSwitched(:final profiles) => profiles,
                    ProfileSwitchFailure(:final profiles) => profiles,
                    _ => <ProfileModel>[],
                  };
                  return RefreshIndicator(
                    onRefresh: () =>
                        context.read<ProfileCubit>().loadProfiles(),
                    child: ListView(
                      key: const PageStorageKey('shared-account'),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        top: scrollHeader == null ? AppSpacing.sm : 0,
                        bottom: AppSpacing.xxl,
                      ),
                      children: [
                        if (scrollHeader != null) ...[
                          scrollHeader,
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.lg,
                              AppSpacing.lg,
                              0,
                            ),
                            child: AppButton(
                              label: l10n.editProfile,
                              icon: Icons.edit_outlined,
                              variant: AppButtonVariant.secondary,
                              onPressed: () => _edit(context),
                            ),
                          ),
                        ] else
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            // Sửa qua dòng "Hồ sơ" bên dưới
                            child: ProfileCard(
                              user: user,
                              activeProfile: activeProfile,
                            ),
                          ),
                        if (state is ProfileLoading)
                          const Padding(
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.md,
                              AppSpacing.lg,
                              0,
                            ),
                            child: LinearProgressIndicator(),
                          ),
                        if (state is ProfileFailure)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: SettingsGroup(
                              children: [
                                AppListRow(
                                  leading: AppIconBadge(
                                    Icons.sync_problem_rounded,
                                    color: cs.onErrorContainer,
                                    background: cs.errorContainer,
                                  ),
                                  title: state.message,
                                  trailing: TextButton(
                                    onPressed: () => context
                                        .read<ProfileCubit>()
                                        .loadProfiles(),
                                    child: Text(l10n.accountRetryRoles),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (profiles.length > 1)
                          SwitchProfileSection(
                            profiles: profiles,
                            activeProfile: activeProfile,
                            isLoading: state is ProfileSwitching,
                            switchingId: state is ProfileSwitching
                                ? state.switchingProfileId
                                : null,
                            onProfileSelected: (profile) {
                              if (profile.id != activeProfile?.id) {
                                context.read<ProfileCubit>().switchProfile(
                                  profile,
                                );
                              }
                            },
                          ),
                        SettingsSection(
                          title: l10n.accountLabel,
                          items: [
                            SettingItem(
                              icon: Icons.person_outline_rounded,
                              iconColor: cs.primary,
                              title: l10n.profileTitle,
                              subtitle: l10n.updatePersonalDetails,
                              onTap: () => _edit(context),
                            ),
                            ...?roleSettings?.call(context),
                            SettingItem(
                              icon: Icons.shield_outlined,
                              iconColor: cs.primary,
                              title: l10n.passwordAndSecurity,
                              subtitle: l10n.passwordSecurityHint,
                              onTap: () =>
                                  _open(context, const SecurityScreen()),
                              showDivider: false,
                            ),
                          ],
                        ),
                        ...?roleSections?.call(context),
                        GeneralSection(
                          onSettingsTap: () =>
                              _open(context, const SettingsScreen()),
                          onHelpTap: () =>
                              _open(context, const HelpCenterScreen()),
                          onAboutTap: () => showAboutDialog(
                            context: context,
                            applicationName: 'ForteX',
                            // Ghi công tác giả linh vật (CC BY bắt buộc)
                            applicationLegalese: AppLocalizations.of(
                              context,
                            )!.aboutMascotCredit,
                          ),
                        ),
                        AppSpacing.vGap24,
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: LogoutTile(
                            onTap: () => showLogoutConfirmation(context),
                          ),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
