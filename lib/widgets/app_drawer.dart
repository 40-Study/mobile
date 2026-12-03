// lib/widgets/app_drawer.dart
import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Nhóm hiển thị trong drawer (thứ tự enum = thứ tự trên màn).
enum AppDrawerGroup { study, community, compete, wallet, other }

/// Mục phụ trong drawer (tính năng riêng của từng role)
class AppDrawerEntry {
  const AppDrawerEntry({
    required this.icon,
    required this.label,
    required this.onTap,
    this.leading,
    this.trailing,
    this.group,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Thay icon mặc định (vd icon kèm badge)
  final Widget? leading;

  /// Widget cuối dòng (vd [AppDrawerBadge] số chưa đọc)
  final Widget? trailing;

  /// null → vào nhóm cũ `extraSectionTitle`
  final AppDrawerGroup? group;
}

/// Drawer menu chính: đầu dải màu vai trò (avatar, tên, vai trò)
/// + các mục chia nhóm.
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.userName,
    required this.userEmail,
    this.userAvatar,
    this.userRoleLabel,
    this.role = AppRole.student,
    this.notificationCount = 0,
    required this.onNotificationsTap,
    required this.onBookmarksTap,
    required this.onSearchTap,
    required this.onSettingsTap,
    required this.onHelpTap,
    required this.onLogoutTap,
    this.extraSectionTitle,
    this.extraEntries = const [],
  });

  final String userName;
  final String userEmail;
  final String? userAvatar;

  /// Dòng phụ dưới tên; null → hiện email
  final String? userRoleLabel;
  final AppRole role;
  final int notificationCount;
  final VoidCallback onNotificationsTap;
  final VoidCallback onBookmarksTap;
  final VoidCallback onSearchTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onHelpTap;
  final VoidCallback onLogoutTap;

  /// Tiêu đề cho các mục thêm không có [AppDrawerEntry.group]
  final String? extraSectionTitle;
  final List<AppDrawerEntry> extraEntries;

  String _groupTitle(AppLocalizations l10n, AppDrawerGroup g) => switch (g) {
    AppDrawerGroup.study => l10n.drawerGroupStudy,
    AppDrawerGroup.community => l10n.drawerGroupCommunity,
    AppDrawerGroup.compete => l10n.drawerGroupCompete,
    AppDrawerGroup.wallet => l10n.drawerGroupWallet,
    AppDrawerGroup.other => l10n.drawerGroupOther,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    List<Widget> entries(Iterable<AppDrawerEntry> list) => [
      for (final e in list)
        _DrawerItem(
          icon: e.icon,
          label: e.label,
          onTap: e.onTap,
          leading: e.leading,
          trailing: e.trailing,
        ),
    ];
    Iterable<AppDrawerEntry> inGroup(AppDrawerGroup? g) =>
        extraEntries.where((e) => e.group == g);

    // Mục cố định của từng nhóm, ghép trước/sau mục thêm
    final fixedHead = <AppDrawerGroup, List<Widget>>{
      AppDrawerGroup.study: [
        _DrawerItem(
          icon: Icons.search,
          label: l10n.drawerSearch,
          onTap: onSearchTap,
        ),
        _DrawerItem(
          icon: Icons.bookmark_outline,
          label: l10n.drawerBookmarks,
          onTap: onBookmarksTap,
        ),
        _DrawerItem(
          icon: Icons.notifications_outlined,
          label: l10n.drawerNotifications,
          trailing: notificationCount > 0
              ? AppDrawerBadge(count: notificationCount)
              : null,
          onTap: onNotificationsTap,
        ),
      ],
    };
    final fixedTail = <AppDrawerGroup, List<Widget>>{
      AppDrawerGroup.other: [
        _DrawerItem(
          icon: Icons.settings_outlined,
          label: l10n.drawerSettings,
          onTap: onSettingsTap,
        ),
        _DrawerItem(
          icon: Icons.help_outline,
          label: l10n.drawerHelp,
          onTap: onHelpTap,
        ),
      ],
    };

    List<Widget> section(String? title, List<Widget> items) => [
      if (items.isNotEmpty) ...[
        if (title != null) _GroupTitle(title),
        ...items,
      ],
    ];

    final ungrouped = entries(inGroup(null));
    final body = <Widget>[
      for (final g in AppDrawerGroup.values) ...[
        // Mục cũ không có group nằm ngay trước nhóm "Khác"
        if (g == AppDrawerGroup.other) ...section(extraSectionTitle, ungrouped),
        ...section(_groupTitle(l10n, g).toUpperCase(), [
          ...?fixedHead[g],
          ...entries(inGroup(g)),
          ...?fixedTail[g],
        ]),
      ],
    ];

    return Drawer(
      width: 280,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _DrawerHeader(
            role: role,
            userName: userName,
            subtitle: userRoleLabel ?? userEmail,
            userAvatar: userAvatar,
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                children: body,
              ),
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: _DrawerItem(
                icon: Icons.logout,
                label: l10n.drawerLogout,
                iconColor: cs.error,
                labelColor: cs.error,
                onTap: onLogoutTap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Số đếm dạng pill cuối dòng drawer (thông báo, tin nhắn…).
class AppDrawerBadge extends StatelessWidget {
  const AppDrawerBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: cs.error,
        borderRadius: AppRadius.borderFull,
      ),
      child: Text(
        count.toString(),
        style: tt.labelSmall?.copyWith(
          color: cs.onError,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({
    required this.role,
    required this.userName,
    required this.subtitle,
    this.userAvatar,
  });

  final AppRole role;
  final String userName;
  final String subtitle;
  final String? userAvatar;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final onBand = tokens.onRoleBand(role, cs);
    final l10n = AppLocalizations.of(context)!;

    return DecoratedBox(
      decoration: BoxDecoration(gradient: tokens.roleBandGradient(role, cs)),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              CachedAvatar(
                url: userAvatar,
                radius: AppIconSize.avatar / 2,
                backgroundColor: tokens.roleContainer(role, cs),
                placeholder: Icon(
                  Icons.person,
                  color: tokens.roleColor(role, cs),
                ),
              ),
              AppSpacing.hGap12,
              // Expanded + ellipsis để không tràn khi text scale lớn
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: tt.titleMedium?.copyWith(
                        color: onBand,
                        fontWeight: FontWeight.w900,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: tt.bodySmall?.copyWith(
                        color: onBand.withValues(alpha: 0.85),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                color: onBand,
                tooltip: l10n.drawerCloseMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: tt.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.leading,
    this.trailing,
    this.iconColor,
    this.labelColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? leading;
  final Widget? trailing;
  final Color? iconColor;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return ListTile(
      minTileHeight: AppSpacing.xxxl,
      contentPadding: AppSpacing.paddingHorizontalLg,
      horizontalTitleGap: AppSpacing.md,
      leading:
          leading ??
          Icon(
            icon,
            size: AppIconSize.md,
            color: iconColor ?? cs.onSurfaceVariant,
          ),
      title: Text(
        label,
        style: tt.labelLarge?.copyWith(color: labelColor ?? cs.onSurface),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
