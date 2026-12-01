import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study/widgets/cached_avatar.dart';

class AppHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  const AppHeaderBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingAvatarUrl,
    this.showLeadingAvatar = false,
    this.showBackButton = false,
    this.showSearch = false,
    this.showNotification = true,
    this.hasUnreadNotifications = false,
    this.actions,
    this.onNotificationTap,
    this.onSearchTap,
    this.backgroundColor,
    this.leadingBackgroundColor,
  });

  final String title;
  final String? subtitle;
  final String? leadingAvatarUrl;
  final bool showLeadingAvatar;
  final bool showBackButton;
  final bool showSearch;
  final bool showNotification;
  // Badge chỉ bật khi caller có unread từ server
  final bool hasUnreadNotifications;
  final List<Widget>? actions;
  final VoidCallback? onNotificationTap;
  // Nút search chỉ hiện khi caller truyền action thật
  final VoidCallback? onSearchTap;
  final Color? backgroundColor;
  final Color? leadingBackgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final titleColor = cs.onSurface;
    final subtitleColor = cs.onSurface.withValues(alpha: 0.6);
    final leadingBg = leadingBackgroundColor ?? cs.surfaceContainerHighest;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      backgroundColor: backgroundColor ?? Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      leadingWidth: showBackButton || showLeadingAvatar ? 56 : null,
      leading: showBackButton
          ? IconButton(
              icon: Icon(Icons.arrow_back, color: titleColor),
              onPressed: () => Navigator.of(context).pop(),
            )
          : showLeadingAvatar
          ? Padding(
              padding: const EdgeInsets.only(left: 16),
              child: CachedAvatar(
                url: leadingAvatarUrl,
                radius: 20,
                backgroundColor: leadingBg,
                placeholder: Icon(Icons.person, color: titleColor, size: 20),
              ),
            )
          : null,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: tt.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: titleColor,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: tt.bodySmall?.copyWith(color: subtitleColor),
            ),
        ],
      ),
      actions: [
        if (showSearch && onSearchTap != null)
          IconButton(
            key: const Key('app_header_search'),
            icon: Icon(Icons.search, color: titleColor),
            onPressed: onSearchTap,
          ),
        if (showNotification)
          IconButton(
            icon: Badge(
              isLabelVisible: hasUnreadNotifications,
              smallSize: 8,
              child: Icon(Icons.notifications_outlined, color: titleColor),
            ),
            onPressed: onNotificationTap,
          ),
        ...?actions,
        const SizedBox(width: 8),
      ],
    );
  }
}
