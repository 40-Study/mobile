import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_screen.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/payment/history/payment_history_screen.dart';
import 'package:study/features/parent/presentation/payment/order_detail/parent_order_detail_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/student/bloc/messages/messages_unread_cubit.dart';
import 'package:study/features/student/bloc/notification/notification_badge_cubit.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/features/student/presentation/settings/help_center_screen.dart';
import 'package:study/features/student/presentation/settings/settings_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/app_drawer.dart' show AppDrawerBadge;
import 'package:study/widgets/cached_avatar.dart';

/// Menu ☰ phụ huynh: Theo dõi con · Liên lạc · Học phí · Khác.
///
/// Gắn vào `Scaffold.drawer` của ParentShell; ParentTopBar tự mở drawer này.
/// Các màn một con lấy con đang xem từ [ParentChildScopeCubit] và được push
/// bằng [parentScopedRoute] để đọc tiếp được cubit.
class ParentDrawer extends StatelessWidget {
  const ParentDrawer({
    super.key,
    this.onOpenTuition,
    this.onOpenNotifications,
    this.onOpenLearning,
  });

  /// Mục "Đơn & học phí"; shell truyền hàm chuyển sang tab Học phí.
  final VoidCallback? onOpenTuition;

  /// Mục "Thông báo"; shell truyền hàm mở + refresh badge.
  final VoidCallback? onOpenNotifications;

  /// Quản lý con → Chi tiết con → "Học tập": chuyển sang tab Học tập.
  final VoidCallback? onOpenLearning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Context của Scaffold sống lâu hơn drawer → dùng để push sau khi đóng menu
    final scaffold = Scaffold.maybeOf(context);
    final host = scaffold?.context ?? context;

    // Đóng drawer đồng bộ rồi mới push, tránh pop nhầm route mới
    void run(void Function(BuildContext host) action) {
      scaffold?.closeDrawer();
      action(host);
    }

    void openChildScreen(Widget Function(FamilyScopeChild child) builder) =>
        run((host) {
          final child = parentSingleChildOf(host);
          // Chưa có con → mở Quản lý con để liên kết trước
          if (child == null) {
            openManageChildren(host, onOpenLearning: onOpenLearning);
            return;
          }
          Navigator.of(
            host,
          ).push(parentScopedRoute<void>(host, (_) => builder(child)));
        });

    void push(Widget Function() page) => run(
      (host) =>
          Navigator.of(host).push(parentScopedRoute<void>(host, (_) => page())),
    );

    return Drawer(
      width: 300,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          const _DrawerHeader(),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                children: [
                  _GroupTitle(l10n.parentDrawerGroupTrack),
                  _Item(
                    key: const Key('parent_drawer_attendance'),
                    icon: Icons.fact_check_outlined,
                    label: l10n.parentDrawerAttendance,
                    onTap: () => openChildScreen(
                      (c) => ChildAttendanceScreen(
                        childId: c.id,
                        childName: c.name,
                      ),
                    ),
                  ),
                  _Item(
                    key: const Key('parent_drawer_absence'),
                    icon: Icons.edit_note_rounded,
                    label: l10n.parentDrawerAbsence,
                    onTap: () => openChildScreen(
                      (c) =>
                          ChildAbsenceScreen(childId: c.id, childName: c.name),
                    ),
                  ),
                  _Item(
                    key: const Key('parent_drawer_homework'),
                    icon: Icons.assignment_outlined,
                    label: l10n.parentHomeworkTitle,
                    onTap: () => openChildScreen(
                      (c) => ParentHomeworkScreen(initialChildId: c.id),
                    ),
                  ),
                  _Item(
                    key: const Key('parent_drawer_insights'),
                    icon: Icons.insights_outlined,
                    label: l10n.parentDrawerInsights,
                    onTap: () => run(
                      (host) => parentSingleChildOf(host) == null
                          ? openManageChildren(
                              host,
                              onOpenLearning: onOpenLearning,
                            )
                          : openParentInsights(host),
                    ),
                  ),
                  _GroupTitle(l10n.parentDrawerGroupContact),
                  _Item(
                    key: const Key('parent_drawer_messages'),
                    icon: Icons.chat_bubble_outline,
                    label: l10n.studentMsgTitle,
                    trailing: const _MessagesCount(),
                    onTap: () => run(openParentMessages),
                  ),
                  _Item(
                    key: const Key('parent_drawer_teachers'),
                    icon: Icons.people_outline,
                    label: l10n.parentDrawerTeachers,
                    onTap: () => run(openParentTeacherContacts),
                  ),
                  _Item(
                    key: const Key('parent_drawer_notifications'),
                    icon: Icons.notifications_outlined,
                    label: l10n.notifications,
                    trailing: const _NotificationCount(),
                    onTap: () => onOpenNotifications != null
                        ? run((_) => onOpenNotifications!())
                        : push(() => const NotificationScreen()),
                  ),
                  _GroupTitle(l10n.parentDrawerGroupTuition),
                  _Item(
                    key: const Key('parent_drawer_orders'),
                    icon: Icons.receipt_long_outlined,
                    label: l10n.parentDrawerOrders,
                    onTap: () => run((_) => onOpenTuition?.call()),
                  ),
                  _Item(
                    key: const Key('parent_drawer_payment_history'),
                    icon: Icons.history_rounded,
                    label: l10n.parentDrawerPaymentHistory,
                    onTap: () => run(_openPaymentHistory),
                  ),
                  _GroupTitle(l10n.drawerGroupOther),
                  _Item(
                    key: const Key('parent_drawer_children'),
                    icon: Icons.family_restroom_rounded,
                    label: l10n.parentManageChildren,
                    onTap: () => run(
                      (host) => openManageChildren(
                        host,
                        onOpenLearning: onOpenLearning,
                      ),
                    ),
                  ),
                  _Item(
                    key: const Key('parent_drawer_settings'),
                    icon: Icons.settings_outlined,
                    label: l10n.drawerSettings,
                    onTap: () => push(() => const SettingsScreen()),
                  ),
                  _Item(
                    key: const Key('parent_drawer_help'),
                    icon: Icons.help_outline,
                    label: l10n.drawerHelp,
                    onTap: () => push(() => const HelpCenterScreen()),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Lịch sử giao dịch của các con đang liên kết
  static void _openPaymentHistory(BuildContext host) {
    final repo = diContainer<ParentPaymentRepository>();
    final children =
        host.read<ParentChildScopeCubit?>()?.state.children ??
        const <FamilyScopeChild>[];
    Navigator.of(host).push(
      MaterialPageRoute<void>(
        builder: (ctx) => PaymentHistoryScreen(
          repository: repo,
          children: children,
          onOpenOrder: (order) => Navigator.of(ctx).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  ParentOrderDetailScreen(order: order, repository: repo),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final onBand = tokens.onRoleBand(AppRole.parent, cs);
    final auth = context.read<AuthBloc?>()?.state;
    final user = auth is AuthAuthenticated ? auth.user : null;
    final name = user?.fullName ?? user?.username ?? l10n.roleParent;

    return ColoredBox(
      color: tokens.roleBand(AppRole.parent, cs),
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
                url: user?.avatarUrl,
                radius: AppIconSize.avatar / 2,
                backgroundColor: tokens.roleContainer(AppRole.parent, cs),
                name: name,
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleMedium?.copyWith(
                        color: onBand,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      l10n.roleParent,
                      style: tt.bodySmall?.copyWith(
                        color: onBand.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Scaffold.maybeOf(context)?.closeDrawer(),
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
          title.toUpperCase(),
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

class _Item extends StatelessWidget {
  const _Item({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      minTileHeight: AppSpacing.xxxl,
      contentPadding: AppSpacing.paddingHorizontalLg,
      horizontalTitleGap: AppSpacing.md,
      leading: Icon(icon, size: AppIconSize.md, color: cs.onSurfaceVariant),
      title: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: cs.onSurface),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

class _NotificationCount extends StatelessWidget {
  const _NotificationCount();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationBadgeCubit?>();
    if (cubit == null) return const SizedBox.shrink();
    return BlocBuilder<NotificationBadgeCubit, int>(
      bloc: cubit,
      builder: (_, count) =>
          count > 0 ? AppDrawerBadge(count: count) : const SizedBox.shrink(),
    );
  }
}

class _MessagesCount extends StatelessWidget {
  const _MessagesCount();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MessagesUnreadCubit?>();
    if (cubit == null) return const SizedBox.shrink();
    return BlocSelector<MessagesUnreadCubit, MessagesUnreadState, int>(
      bloc: cubit,
      selector: (s) => s.total,
      builder: (_, total) =>
          total > 0 ? AppDrawerBadge(count: total) : const SizedBox.shrink(),
    );
  }
}
