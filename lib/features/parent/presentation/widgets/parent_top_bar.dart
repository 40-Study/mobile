import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/student/bloc/notification/notification_badge_cubit.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Thanh trên tab chính phụ huynh: ☰ · (eyebrow) tiêu đề + chip con ·
/// Tìm kiếm · chuông. Nền surface, viền dưới 1dp, không khối màu.
///
/// Tự lo status bar; đặt trên cùng thân Scaffold (không trong SafeArea top).
/// ```dart
/// ParentTopBar(title: l10n.parentLearning)                       // tab một con
/// ParentTopBar(title: greeting, eyebrow: today, allowAllChildren: true) // Trang chủ
/// ParentTopBar(title: l10n.parentNavAccount, showChildBar: false)    // Tài khoản
/// ```
/// Chip tự ẩn khi ≤1 con. Chấm chuông đọc [NotificationBadgeCubit] nếu có.
///
/// [onHero] = biến thể trên vùng đầu teal (`ParentTabHero` tự dùng qua
/// [asHero]): nền trong suốt, không viền, nút 34×34 radius 12 nền trắng 14%,
/// chữ trắng, chip nền trắng 18%, status bar sáng.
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
    this.onAssistantTap,
    this.onHero = false,
  });

  final String title;

  /// Dòng nhỏ trên tiêu đề (vd thứ + ngày ở Trang chủ).
  final String? eyebrow;

  /// Hiện chip chọn con cạnh tiêu đề (tự ẩn khi ≤1 con).
  final bool showChildBar;

  /// Sheet chọn con có "Cả N con" (chỉ Trang chủ).
  final bool allowAllChildren;

  /// Mặc định mở drawer của Scaffold gần nhất; không có drawer → ẩn ☰.
  final VoidCallback? onMenuTap;

  /// null → ẩn nút Tìm kiếm.
  final VoidCallback? onSearchTap;

  /// Mặc định push [NotificationScreen] rồi refresh badge.
  final VoidCallback? onNotificationTap;

  /// null → ẩn nút trợ lý AI (chỉ Trang chủ).
  final VoidCallback? onAssistantTap;

  /// Biến thể trên vùng đầu teal.
  final bool onHero;

  /// Bản sao cùng tham số, biến thể [onHero].
  ParentTopBar asHero() => ParentTopBar(
    key: key,
    title: title,
    eyebrow: eyebrow,
    showChildBar: showChildBar,
    allowAllChildren: allowAllChildren,
    onMenuTap: onMenuTap,
    onSearchTap: onSearchTap,
    onNotificationTap: onNotificationTap,
    onAssistantTap: onAssistantTap,
    onHero: true,
  );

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
    final l10n = AppLocalizations.of(context)!;
    final menu = _menuAction(context);
    final hero = onHero ? ParentHeroColors.of(context) : null;
    final ink = hero?.foreground ?? cs.onSurface;
    final sky = onHero ? ParentSeasonScope.maybeOf(context) : null;
    // Hero teal: sáng như cũ; hero trên cảnh mùa: theo nền trời
    final overlay = sky != null
        ? (ThemeData.estimateBrightnessForColor(sky.skyTop) == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark)
        : hero != null ||
              ThemeData.estimateBrightnessForColor(cs.surface) ==
                  Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    // Hero (.B .top): padding 4/14/8, khoảng cách 8 giữa các phần tử
    final gap = hero != null ? 8.0 : 0.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Material(
        type: hero != null ? MaterialType.transparency : MaterialType.canvas,
        color: hero != null ? null : cs.surface,
        shape: hero != null
            ? null
            : Border(bottom: BorderSide(color: cs.outlineVariant)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            14,
            MediaQuery.paddingOf(context).top + (hero != null ? 4 : 2),
            14,
            hero != null ? 8 : 6,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: ink, size: AppIconSize.md),
            child: Row(
              children: [
                if (menu != null) ...[
                  _BarButton(
                    key: const Key('parent_top_bar_menu'),
                    width: 40,
                    onPressed: menu,
                    tooltip: l10n.openMenu,
                    icon: Icons.menu_rounded,
                    hero: hero,
                  ),
                  SizedBox(width: hero != null ? 8 : 10),
                ],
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
                            color: hero?.eyebrow ?? cs.onSurfaceVariant,
                          ),
                        ),
                      Row(
                        children: [
                          Flexible(
                            child: Semantics(
                              header: true,
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.titleLarge?.copyWith(
                                  color: ink,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ),
                          if (showChildBar)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: AppSpacing.sm,
                              ),
                              child: ParentChildChip(
                                allowAllChildren: allowAllChildren,
                                showLinkChild: true,
                                onHero: hero != null,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (onAssistantTap != null) ...[
                  SizedBox(width: gap),
                  _BarButton(
                    key: const Key('parent_top_bar_assistant'),
                    onPressed: onAssistantTap!,
                    tooltip: l10n.parentAiOpen,
                    icon: Icons.auto_awesome_outlined,
                    hero: hero,
                  ),
                ],
                if (onSearchTap != null) ...[
                  SizedBox(width: gap),
                  _BarButton(
                    key: const Key('parent_top_bar_search'),
                    onPressed: onSearchTap!,
                    tooltip: l10n.drawerSearch,
                    icon: Icons.search_rounded,
                    hero: hero,
                  ),
                ],
                SizedBox(width: gap),
                _BellButton(
                  onPressed: () => _openNotifications(context),
                  hero: hero,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Nút icon: thường 38×40 không nền, icon 20; hero 34×34 radius 12 nền
/// trắng 14%, icon 18.
class _BarButton extends StatelessWidget {
  const _BarButton({
    super.key,
    required this.onPressed,
    required this.tooltip,
    required this.icon,
    this.width = 38,
    this.hero,
  });

  final VoidCallback onPressed;
  final String tooltip;
  final IconData icon;
  final double width;
  final ParentHeroColors? hero;

  static const double heroSize = 34;

  @override
  Widget build(BuildContext context) {
    final hero = this.hero;
    final size = hero != null ? const Size.square(heroSize) : Size(width, 40);
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon),
      iconSize: hero != null ? 18 : AppIconSize.md,
      color: hero?.foreground ?? Theme.of(context).colorScheme.onSurface,
      style: IconButton.styleFrom(
        minimumSize: size,
        fixedSize: size,
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: hero?.buttonFill,
        shape: hero != null
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              )
            : null,
      ),
    );
  }
}

/// Chuông có chấm 9dp khi có thông báo chưa đọc ([NotificationBadgeCubit]).
class _BellButton extends StatelessWidget {
  const _BellButton({required this.onPressed, this.hero});

  final VoidCallback onPressed;
  final ParentHeroColors? hero;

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
        smallSize: 9,
        // Thường: chấm cách mép trên 10, phải 9 trong nút 38×40.
        // Hero: chấm cách mép trên 7, phải 7 trong nút 34×34.
        alignment: hero != null
            ? const Alignment(13 / 25, -0.5)
            : const Alignment(11 / 29, -0.5),
        child: _BarButton(
          key: const Key('parent_top_bar_notifications'),
          onPressed: onPressed,
          tooltip: l10n.notifications,
          icon: Icons.notifications_outlined,
          hero: hero,
        ),
      ),
    );
  }
}
