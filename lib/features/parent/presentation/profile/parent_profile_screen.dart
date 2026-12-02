import 'dart:async';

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
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/manage_children/manage_children_cubit.dart';
import 'package:study/features/parent/bloc/manage_children/manage_children_state.dart';
import 'package:study/features/parent/presentation/children/add_child_screen.dart';
import 'package:study/features/parent/presentation/children/child_detail_screen.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/children/widgets/parent_flat_section.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/profile/widgets/logout_tile.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_sheet.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/student/bloc/messages/messages_unread_cubit.dart';
import 'package:study/features/student/presentation/settings/help_center_screen.dart';
import 'package:study/features/student/presentation/settings/settings_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Tab Tài khoản phụ huynh: hồ sơ, con của bạn, mục chung.
///
/// v7: vùng đầu teal (avatar + tên + số con) · tấm trắng chứa các mục.
/// Tab này không có chip chọn con.
class ParentProfileScreen extends StatelessWidget {
  const ParentProfileScreen({super.key, this.onOpenLearning});

  /// Chuyển sang tab Học tập (Chi tiết con → Học tập).
  final VoidCallback? onOpenLearning;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
    builder: (context, auth) {
      if (auth is! AuthAuthenticated) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final repo = context.read<AuthRepository>();
      return MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => ProfileCubit(authRepository: repo)..loadProfiles(),
          ),
          BlocProvider(
            create: (_) => ManageChildrenCubit(repo)..loadChildren(),
          ),
        ],
        child: _AccountView(
          user: auth.user,
          activeProfile: auth.activeProfile,
          onOpenLearning: onOpenLearning,
        ),
      );
    },
  );
}

class _AccountView extends StatelessWidget {
  const _AccountView({
    required this.user,
    required this.activeProfile,
    required this.onOpenLearning,
  });

  final UserModel user;
  final ProfileModel? activeProfile;
  final VoidCallback? onOpenLearning;

  void _open(BuildContext context, Widget screen) => Navigator.of(
    context,
  ).push<void>(parentScopedRoute<void>(context, (_) => screen));

  void _editProfile(BuildContext context) => _open(
    context,
    BlocProvider(
      create: (_) =>
          AccountCubit(authRepository: context.read<AuthRepository>())
            ..loadAccount(),
      child: const EditProfileScreen(),
    ),
  );

  Future<void> _openManage(BuildContext context) async {
    final changed = await openManageChildren(
      context,
      onOpenLearning: onOpenLearning,
    );
    if (changed && context.mounted) {
      unawaited(context.read<ManageChildrenCubit>().refresh());
    }
  }

  Future<void> _openChild(BuildContext context, UserModel child) async {
    final unlinked = await ChildDetailScreen.open(
      context,
      child,
      onOpenLearning: onOpenLearning,
    );
    if (!unlinked || !context.mounted) return;
    unawaited(context.read<ManageChildrenCubit>().refresh());
    // Báo tab shell bỏ con vừa huỷ liên kết
    syncParentChildrenTabs(context, changed: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = user.fullName ?? user.username ?? l10n.roleParent;
    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileSwitched && state.authResponse != null) {
          context.read<AuthBloc>().add(
            AuthProfileSwitched(state.authResponse!),
          );
        } else if (state is ProfileSwitchFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(profileSwitchFailureText(l10n, state))),
          );
        }
      },
      // Scaffold cho SnackBar/sheet; nội dung trong khung tab v7
      child: Scaffold(
        body: ParentTabScaffold(
          hero: ParentTabHero(
            child: BlocBuilder<ManageChildrenCubit, ManageChildrenState>(
              builder: (context, state) => _AccountHeroRow(
                name: name,
                avatarUrl: user.avatarUrl,
                subtitle: switch (state) {
                  ManageChildrenSuccess(:final children) =>
                    l10n.parentAccountLinkedChildren(children.length),
                  _ => l10n.roleParent,
                },
                onTap: () => _editProfile(context),
              ),
            ),
          ),
          onRefresh: () => Future.wait([
            context.read<ProfileCubit>().loadProfiles(),
            context.read<ManageChildrenCubit>().refresh(),
          ]),
          sheetChildren: [
            BlocBuilder<ManageChildrenCubit, ManageChildrenState>(
              builder: (context, state) => ParentFlatSection(
                title: l10n.parentAccountChildrenTitle,
                actionLabel: l10n.parentAccountManage,
                actionKey: const Key('parent_account_manage_children'),
                onAction: () => _openManage(context),
                children: [
                  ..._childRows(context, l10n, state),
                  ParentActionRow(
                    key: const Key('parent_account_link_child'),
                    icon: Icons.add_rounded,
                    label: l10n.parentChildLinkMore,
                    onTap: () => _open(context, const AddChildScreen()),
                  ),
                ],
              ),
            ),
            BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, profileState) => ParentFlatSection(
                title: l10n.general,
                children: [
                  AppListRow(
                    key: const Key('parent_account_messages'),
                    title: l10n.studentMsgTitle,
                    trailing: const _UnreadCount(),
                    showChevron: true,
                    onTap: () => openParentMessages(context),
                  ),
                  AppListRow(
                    key: const Key('parent_account_settings'),
                    title: l10n.settingsTitle,
                    onTap: () => _open(context, const SettingsScreen()),
                  ),
                  AppListRow(
                    key: const Key('parent_account_security'),
                    title: l10n.passwordAndSecurity,
                    onTap: () => _open(context, const SecurityScreen()),
                  ),
                  AppListRow(
                    key: const Key('parent_account_help'),
                    title: l10n.drawerHelp,
                    onTap: () => _open(context, const HelpCenterScreen()),
                  ),
                  ..._switchProfileRow(context, l10n, profileState),
                  ParentActionRow(
                    key: const Key('logout_tile'),
                    label: l10n.logout,
                    destructive: true,
                    onTap: () => showLogoutConfirmation(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _childRows(
    BuildContext context,
    AppLocalizations l10n,
    ManageChildrenState state,
  ) {
    final scope = context.read<ParentChildScopeCubit?>()?.state;
    return switch (state) {
      ManageChildrenInitial() || ManageChildrenLoading() => const [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              AppSkeleton(
                width: AppIconSize.avatar,
                height: AppIconSize.avatar,
                radius: AppRadius.full,
              ),
              AppSpacing.hGap12,
              Expanded(child: AppSkeleton(height: AppIconSize.sm)),
            ],
          ),
        ),
      ],
      ManageChildrenFailure(:final message, :final isUnexpected) => [
        AppListRow(
          key: const Key('parent_account_children_error'),
          title: isUnexpected
              ? l10n.parentManageChildrenError(message)
              : message,
          subtitleColor: Theme.of(context).colorScheme.error,
          trailing: TextButton(
            onPressed: () => context.read<ManageChildrenCubit>().refresh(),
            child: Text(l10n.tryAgainButton),
          ),
        ),
      ],
      ManageChildrenSuccess(:final children) => [
        for (final child in children)
          AppListRow(
            key: Key('parent_account_child_${child.id}'),
            leading: ParentRowAvatar(
              name: child.fullName ?? child.username ?? '?',
              url: child.avatarUrl,
            ),
            title: child.fullName ?? child.username ?? l10n.parentChildNoName,
            subtitle: scope?.childById(child.id)?.className ?? child.email,
            onTap: () => _openChild(context, child),
          ),
      ],
    };
  }

  // Chỉ hiện khi có từ 2 hồ sơ để chuyển
  List<Widget> _switchProfileRow(
    BuildContext context,
    AppLocalizations l10n,
    ProfileState state,
  ) {
    final profiles = switch (state) {
      ProfileLoaded(:final profiles) => profiles,
      ProfileSwitching(:final profiles) => profiles,
      ProfileSwitched(:final profiles) => profiles,
      ProfileSwitchFailure(:final profiles) => profiles,
      _ => const <ProfileModel>[],
    };
    if (profiles.length < 2) return const [];
    return [
      AppListRow(
        key: const Key('parent_account_switch_profile'),
        title: l10n.switchProfile,
        subtitle: activeProfile?.displayName ?? activeProfile?.roleName,
        trailing: state is ProfileSwitching
            ? const SizedBox.square(
                dimension: AppIconSize.md,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : null,
        showChevron: state is! ProfileSwitching,
        onTap: state is ProfileSwitching
            ? null
            : () => _showProfileSheet(context, profiles),
      ),
    ];
  }

  Future<void> _showProfileSheet(
    BuildContext context,
    List<ProfileModel> profiles,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showModalBottomSheet<ProfileModel>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.switchProfile,
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              AppSpacing.vGap8,
              AppRowGroup(
                surface: false,
                children: [
                  for (final p in profiles)
                    AppListRow(
                      key: Key('parent_account_profile_${p.id}'),
                      title: p.displayName ?? p.roleName,
                      subtitle: p.organizationName,
                      trailing: p.id == activeProfile?.id
                          ? Icon(
                              Icons.check_rounded,
                              color: Theme.of(ctx).colorScheme.primary,
                            )
                          : null,
                      onTap: () => Navigator.pop(ctx, p),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked.id == activeProfile?.id) return;
    if (!context.mounted) return;
    await context.read<ProfileCubit>().switchProfile(picked);
  }
}

/// Hàng hồ sơ trong vùng đầu teal: avatar 56 · tên · "N con đã liên kết".
/// Chạm → Sửa hồ sơ.
class _AccountHeroRow extends StatelessWidget {
  const _AccountHeroRow({
    required this.name,
    required this.subtitle,
    required this.onTap,
    this.avatarUrl,
  });

  final String name;
  final String subtitle;
  final String? avatarUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ParentHeroColors.of(context);
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
      child: Semantics(
        button: true,
        hint: l10n.editProfile,
        child: InkWell(
          key: const Key('parent_account_edit_profile'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                CachedAvatar(
                  url: avatarUrl,
                  radius: 28,
                  // Nền mint để chữ viết tắt teal đọc rõ trên vùng teal
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  name: name,
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleLarge?.copyWith(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                          color: colors.foreground,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.label,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: colors.foreground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Số tin nhắn chưa đọc (chữ nhạt), ẩn khi 0 / không có cubit.
class _UnreadCount extends StatelessWidget {
  const _UnreadCount();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MessagesUnreadCubit?>();
    if (cubit == null) return const SizedBox.shrink();
    return BlocSelector<MessagesUnreadCubit, MessagesUnreadState, int>(
      bloc: cubit,
      selector: (s) => s.total,
      builder: (context, total) => total > 0
          ? Text(
              '$total',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
