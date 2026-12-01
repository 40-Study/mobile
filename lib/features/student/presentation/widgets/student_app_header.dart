import 'package:flutter/material.dart';
import 'package:study/features/student/presentation/messages/messages_unread_badge.dart';
import 'package:study/widgets/role_app_header.dart';

/// Student defaults for the shared role header.
class StudentAppHeader extends RoleAppHeader {
  const StudentAppHeader({
    super.key,
    super.icon,
    super.leading,
    super.onLeadingTap,
    super.onDrawerTap,
    super.categoryLabel = 'HỌC VIÊN 40STUDY',
    required super.title,
    super.trailing,
    super.onNotificationTap,
    super.onAvatarTap,
    super.backgroundColor,
    super.showNotification,
    super.hasUnreadNotifications,
    super.showAvatar,
    super.iconBackgroundColor,
    super.iconColor,
    super.iconBorderColor,
  });

  // Luôn có nút tin nhắn (badge) cạnh trailing riêng của màn
  @override
  Widget? get trailing {
    final own = super.trailing;
    if (own == null) return const MessagesHeaderButton();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [const MessagesHeaderButton(), own],
    );
  }
}
