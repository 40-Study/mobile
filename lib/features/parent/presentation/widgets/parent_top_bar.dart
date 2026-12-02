import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/student/bloc/notification/notification_badge_cubit.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Thanh trên tab chính phụ huynh: ☰ · (eyebrow) tiêu đề · Tìm kiếm · chuông;
/// dưới là [ParentChildBar] trong cùng dải màu vai trò.
///
/// Tự lo status bar; đặt trên cùng thân Scaffold (không trong SafeArea top).
/// ```dart
/// ParentTopBar(title: l10n.parentLearning)                       // tab một con
/// ParentTopBar(title: greeting, eyebrow: today, allowAllChildren: true) // Trang chủ
/// ParentTopBar(title: l10n.parentNavAccount, showChildBar: false)    // Tài khoản
/// ```
/// Chấm chuông đọc [NotificationBadgeCubit] nếu có trên cây.
class ParentTopBar extends StatelessWidget {
  const ParentTopBar({
    super.key,
    required this.title,
    this.eyebrow,
    this.showChildBar = true,
    this.allowAllChildren = false,
    this.onMenuTap,
    this.onSearchTap,
    this.onNotificationTap,
  });

  final String title;

  /// Dòng nhỏ trên tiêu đề (vd thứ + ngày ở Trang chủ).
  final String? eyebrow;

  /// Hiện dòng chọn con (tự ẩn khi chưa có con).
  final bool showChildBar;

  /// Sheet chọn con có "Cả N con" (chỉ Trang chủ).
  final bool allowAllChildren;

  /// Mặc định mở drawer của Scaffold gần nhất; không có drawer → ẩn ☰.
  final VoidCallback? onMenuTap;

  /// null → ẩn nút Tìm kiếm (chưa có màn tìm kiếm phạm vi phụ huynh).
  final VoidCallback? onSearchTap;

  /// Mặc định push [NotificationScreen] rồi refresh badge.
  final VoidCallback? onNotificationTap;

  VoidCallback? _menuAction(BuildContext context) {
    if (onMenuTap != null) return onMenuTap;
    final scaffold = Scaffold.maybeOf(context);
    if (scaffold != null && scaffold.hasDrawer) return scaffold.openDrawer;
    return null;
  }

  Future<void> _openNotifications(BuildContext context) async {
    if (onNotificationTap != null) return onNotificationTap!();
    final badge = context.read<NotificationBadgeCubit?>();
    await Navigator.of(
      context,
    ).push(parentScopedRoute<void>(context, (_) => const NotificationScreen()));
    await badge?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final band = tokens.roleBand(AppRole.parent, cs);
    final onBand = tokens.onRoleBand(AppRole.parent, cs);
    final menu = _menuAction(context);
    final overlay =
        ThemeData.estimateBrightnessForColor(band) == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Material(
        color: band,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.lg),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + AppSpacing.xs,
            bottom: AppSpacing.md,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: onBand, size: AppIconSize.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: AppSpacing.paddingHorizontalSm,
                  child: Row(
                    children: [
                      if (menu != null)
                        IconButton(
                          key: const Key('parent_top_bar_menu'),
                          onPressed: menu,
                          tooltip: l10n.openMenu,
                          color: onBand,
                          icon: const Icon(Icons.menu_rounded),
                        )
                      else
                        AppSpacing.hGap8,
                      AppSpacing.hGap4,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (eyebrow != null)
                              Text(
                                eyebrow!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.labelSmall?.copyWith(
                                  color: onBand.withValues(alpha: 0.8),
                                ),
                              ),
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.titleLarge?.copyWith(
                                  color: onBand,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onSearchTap != null)
                        IconButton(
                          key: const Key('parent_top_bar_search'),
                          onPressed: onSearchTap,
                          tooltip: l10n.drawerSearch,
                          color: onBand,
                          icon: const Icon(Icons.search_rounded),
                        ),
                      _BellButton(
                        color: onBand,
                        onPressed: () => _openNotifications(context),
                      ),
                    ],
                  ),
                ),
                if (showChildBar)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      0,
                    ),
                    child: ParentChildBar(
                      tone: ParentChildBarTone.band,
                      allowAllChildren: allowAllChildren,
                      showLinkChild: true,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Chuông có chấm khi có thông báo chưa đọc ([NotificationBadgeCubit] nếu có).
class _BellButton extends StatelessWidget {
  const _BellButton({required this.color, required this.onPressed});

  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationBadgeCubit?>();
    if (cubit == null) return _build(context, 0);
    return BlocBuilder<NotificationBadgeCubit, int>(
      bloc: cubit,
      builder: _build,
    );
  }

  Widget _build(BuildContext context, int unread) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      value: unread > 0 ? l10n.studentHeaderNotificationsUnread(unread) : null,
      child: Badge(
        key: const Key('parent_top_bar_bell_badge'),
        isLabelVisible: unread > 0,
        smallSize: 8,
        offset: const Offset(-10, 10),
        child: IconButton(
          key: const Key('parent_top_bar_notifications'),
          onPressed: onPressed,
          color: color,
          tooltip: l10n.notifications,
          icon: const Icon(Icons.notifications_outlined),
        ),
      ),
    );
  }
}
