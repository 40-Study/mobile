import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/notification/notification_badge_cubit.dart';
import 'package:study/features/student/presentation/messages/messages_unread_badge.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/features/student/presentation/search/search_screen.dart';
import 'package:study/features/student/presentation/widgets/student_shell_scope.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Header gọn 1 hàng cho 5 tab học sinh: ☰ · (eyebrow + tiêu đề) ·
/// Tìm kiếm / Tin nhắn / Thông báo, trên dải màu vai trò bo đáy.
///
/// Tự lo status bar (padding top), nên đặt ngoài `SafeArea(top: true)`.
/// Trong CustomScrollView: `SliverToBoxAdapter(child: StudentTabHeader(...))`.
class StudentTabHeader extends StatelessWidget {
  const StudentTabHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.bottom,
    this.onMenuTap,
    this.onSearchTap,
    this.onNotificationTap,
    this.notificationCount,
    this.showSeasonScene = false,
  });

  final String title;

  /// Dòng nhỏ trên tiêu đề; mặc định là thứ + ngày hôm nay.
  final String? eyebrow;

  /// Nội dung dưới hàng chính (StatPills, thẻ tài khoản…), full width.
  final Widget? bottom;

  /// Mặc định mở drawer của shell; không có shell/drawer thì ẩn nút ☰.
  final VoidCallback? onMenuTap;

  /// Mặc định mở [SearchScreen].
  final VoidCallback? onSearchTap;

  /// Mặc định mở Thông báo qua shell (refresh badge sau khi đóng).
  final VoidCallback? onNotificationTap;

  /// Ghi đè số chưa đọc; mặc định lấy từ [NotificationBadgeCubit].
  final int? notificationCount;

  /// Hiện cảnh chủ đề mùa + Owly (chỉ tab Trang chủ); classic bỏ qua.
  final bool showSeasonScene;

  /// Chiều cao cảnh dưới status bar (khung mockup 256 trừ lề trên).
  static const double _sceneExtent = 206;

  VoidCallback? _menuAction(BuildContext context) {
    if (onMenuTap != null) return onMenuTap;
    final scope = StudentShellScope.maybeOf(context);
    if (scope != null) return scope.openDrawer;
    final scaffold = Scaffold.maybeOf(context);
    if (scaffold != null && scaffold.hasDrawer) return scaffold.openDrawer;
    return null;
  }

  void _openSearch(BuildContext context) {
    if (onSearchTap != null) return onSearchTap!();
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
    );
  }

  void _openNotifications(BuildContext context) {
    if (onNotificationTap != null) return onNotificationTap!();
    final scope = StudentShellScope.maybeOf(context);
    if (scope != null) return scope.openNotifications();
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const NotificationScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final decor = context.seasonDecor;
    final scene = showSeasonScene && decor != null && decor.hasScene
        ? decor
        : null;
    // Có cảnh: chữ/icon theo nền trời thay vì dải màu vai trò
    final band = scene?.skyTop ?? tokens.roleBand(AppRole.student, scheme);
    final onBand = scene?.onSky ?? tokens.onRoleBand(AppRole.student, scheme);
    final tint = onBand.withValues(alpha: scene != null ? 0.1 : 0.14);
    final menu = _menuAction(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final eyebrowText =
        eyebrow ?? DateFormat('EEEE, d/M', locale).format(DateTime.now());
    final overlay =
        ThemeData.estimateBrightnessForColor(band) == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    const radius = AppRadius.xl - AppRadius.xs;

    // Chữ lớn (>1.3x): tiêu đề không còn đủ chỗ cạnh cụm nút
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          eyebrowText,
          maxLines: stacked ? null : 2,
          overflow: stacked ? null : TextOverflow.ellipsis,
          style: text.labelSmall?.copyWith(
            color: scene?.onSkyMuted ?? onBand.withValues(alpha: 0.8),
          ),
        ),
        Semantics(
          header: true,
          child: Text(
            title,
            maxLines: stacked ? null : 2,
            overflow: stacked ? null : TextOverflow.ellipsis,
            style: text.titleLarge?.copyWith(
              color: onBand,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
    final actions = _ActionGroup(
      tint: tint,
      divider: onBand.withValues(alpha: 0.22),
      children: [
        IconButton(
          onPressed: () => _openSearch(context),
          tooltip: l10n.drawerSearch,
          color: onBand,
          icon: const Icon(Icons.search_rounded),
        ),
        MessagesHeaderButton(color: onBand),
        _NotificationButton(
          color: onBand,
          count: notificationCount,
          onPressed: () => _openNotifications(context),
        ),
      ],
    );

    final content = Padding(
      padding: EdgeInsets.only(
        top: topInset + AppSpacing.xs,
        bottom: AppSpacing.md,
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: onBand, size: AppIconSize.md),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: onBand),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: AppSpacing.paddingHorizontalMd,
                child: Row(
                  children: [
                    if (menu != null) ...[
                      IconButton(
                        onPressed: menu,
                        tooltip: l10n.studentTopBarMenuTooltip,
                        icon: const Icon(Icons.menu_rounded),
                        color: onBand,
                        style: IconButton.styleFrom(
                          backgroundColor: tint,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.borderMd,
                          ),
                        ),
                      ),
                      AppSpacing.hGap8,
                    ],
                    if (stacked)
                      const Spacer()
                    else
                      Expanded(child: titleBlock),
                    AppSpacing.hGap8,
                    actions,
                  ],
                ),
              ),
              // Chữ lớn: tiêu đề xuống hàng riêng, full width
              if (stacked)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: titleBlock,
                ),
              if (bottom != null) ...[AppSpacing.vGap12, bottom!],
            ],
          ),
        ),
      ),
    );

    final background = scene != null
        ? SeasonScene(
            decor: scene,
            child: ConstrainedBox(
              // Chừa chỗ cho mặt đất và Owly dưới hàng tiêu đề
              constraints: BoxConstraints(minHeight: topInset + _sceneExtent),
              child: content,
            ),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              gradient: tokens.roleBandGradient(AppRole.student, scheme),
            ),
            child: Stack(
              children: [
                // Quầng sáng góc phải trên, chỉ trang trí
                Positioned(
                  right: -AppSpacing.section,
                  top: -AppSpacing.hero,
                  child: IgnorePointer(
                    child: Container(
                      width: AppSpacing.hero * 2.25,
                      height: AppSpacing.hero * 2.25,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            onBand.withValues(alpha: 0.22),
                            onBand.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                content,
              ],
            ),
          );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(radius),
        ),
        child: background,
      ),
    );
  }
}

/// Cụm nút chung 1 nền, ngăn bằng vạch mờ.
class _ActionGroup extends StatelessWidget {
  const _ActionGroup({
    required this.tint,
    required this.divider,
    required this.children,
  });

  final Color tint;
  final Color divider;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: tint, borderRadius: AppRadius.borderMd),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              SizedBox(
                height: AppSpacing.lg,
                child: VerticalDivider(width: 1, thickness: 1, color: divider),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Chuông có số chưa đọc; count null → đọc [NotificationBadgeCubit] nếu có.
class _NotificationButton extends StatelessWidget {
  const _NotificationButton({
    required this.color,
    required this.onPressed,
    this.count,
  });

  final Color color;
  final VoidCallback onPressed;
  final int? count;

  @override
  Widget build(BuildContext context) {
    if (count != null) return _build(context, count!);
    final cubit = context.read<NotificationBadgeCubit?>();
    if (cubit == null) return _build(context, 0);
    return BlocBuilder<NotificationBadgeCubit, int>(
      bloc: cubit,
      builder: _build,
    );
  }

  Widget _build(BuildContext context, int unread) {
    final l10n = AppLocalizations.of(context)!;
    // Badge bọc ngoài nút; số chưa đọc đọc qua Semantics value
    return Semantics(
      value: unread > 0 ? l10n.studentHeaderNotificationsUnread(unread) : null,
      child: Badge(
        // Chấm đỏ như header cũ; số chưa đọc nằm ở drawer
        isLabelVisible: unread > 0,
        smallSize: 8,
        offset: const Offset(-10, 10),
        child: IconButton(
          onPressed: onPressed,
          color: color,
          tooltip: l10n.notifications,
          icon: const Icon(Icons.notifications_outlined),
        ),
      ),
    );
  }
}
