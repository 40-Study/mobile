import 'package:flutter/material.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/widgets/role_app_header.dart';

/// Parent defaults for the shared role header (kèm icon Tin nhắn có badge).
class ParentAppHeader extends RoleAppHeader {
  const ParentAppHeader({
    super.key,
    super.icon = Icons.family_restroom_rounded,
    super.categoryLabel = 'PHỤ HUYNH 40STUDY',
    required super.title,
    super.trailing = const ParentMessagesButton(),
    super.onNotificationTap,
    super.hasUnreadNotifications,
    super.onAvatarTap,
    super.backgroundColor,
  });
}
