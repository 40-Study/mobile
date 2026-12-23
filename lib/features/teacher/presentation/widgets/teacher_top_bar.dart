import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/messages/messages_unread_cubit.dart';
import 'package:study/features/student/bloc/notification/notification_badge_cubit.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Thanh trên tab chính giáo viên: dải màu nhấn · ☰ · (eyebrow) tiêu đề +
/// dòng nơi làm việc ▾ · (trợ lý AI) · Tin nhắn (chấm) · chuông (số chưa đọc).
///
/// Tự lo status bar; đặt trên cùng thân Scaffold (không trong SafeArea top).
class TeacherTopBar extends StatelessWidget {
  const TeacherTopBar({
    super.key,
    required this.title,
    this.eyebrow,
    this.workplaceLabel,
    this.onWorkplaceTap,
    this.onMenuTap,
    required this.onMessagesTap,
    required this.onNotificationsTap,
    this.onAssistantTap,
    this.showSeasonScene = false,
  });

  final String title;
  final String? eyebrow;

  /// null → ẩn dòng nơi làm việc (tab không phụ thuộc phạm vi).
  final String? workplaceLabel;
  final VoidCallback? onWorkplaceTap;
  final VoidCallback? onMenuTap;
  final VoidCallback onMessagesTap;
  final VoidCallback onNotificationsTap;

  /// null → ẩn nút trợ lý AI (chỉ tab Hôm nay).
  final VoidCallback? onAssistantTap;

  /// Hiện cảnh chủ đề mùa + Owly (chỉ tab Hôm nay); classic bỏ qua.
  final bool showSeasonScene;

  /// Chiều cao cảnh dưới status bar (giống `StudentTabHeader`).
  static const double _sceneExtent = 206;

  static const _radius = BorderRadius.vertical(bottom: Radius.circular(20));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final decor = context.seasonDecor;
    final scene = showSeasonScene && decor != null && decor.hasScene
        ? decor
        : null;
    // Dark: nền container cho dịu mắt, giống bản xem trước.
    // Có cảnh: chữ/icon theo nền trời thay vì màu nhấn
    final bg = scene?.skyTop ?? (dark ? cs.primaryContainer : cs.primary);
    final fg = scene?.onSky ?? (dark ? cs.onPrimaryContainer : cs.onPrimary);
    final muted = scene?.onSkyMuted ?? fg.withValues(alpha: .8);
    final fill = fg.withValues(alpha: scene != null ? .1 : .14);
    final topInset = MediaQuery.paddingOf(context).top;

    final bar = Padding(
      padding: EdgeInsets.fromLTRB(12, topInset + 4, 12, 12),
      child: IconTheme.merge(
        data: IconThemeData(color: fg, size: 20),
        child: Row(
          // Có cảnh: nút bám mép trên để Owly bên dưới không che
          crossAxisAlignment: scene != null
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            if (onMenuTap != null) ...[
              _SquareButton(
                key: const Key('teacher_top_bar_menu'),
                fill: fill,
                tooltip: l10n.openMenu,
                onPressed: onMenuTap!,
                child: const Icon(Icons.menu_rounded),
              ),
              const SizedBox(width: 10),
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
                        color: muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleLarge?.copyWith(
                        color: fg,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                    ),
                  ),
                  if (workplaceLabel != null)
                    _WorkplaceLine(
                      label: workplaceLabel!,
                      color: fg,
                      onTap: onWorkplaceTap,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Nhóm 2 nút trong 1 khối nền nhạt
            DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onAssistantTap != null)
                    IconButton(
                      key: const Key('teacher_top_bar_assistant'),
                      tooltip: l10n.teacherAiOpen,
                      onPressed: onAssistantTap,
                      style: IconButton.styleFrom(
                        fixedSize: const Size(40, 44),
                      ),
                      icon: const Icon(Icons.auto_awesome_outlined),
                    ),
                  _MessagesButton(onPressed: onMessagesTap),
                  _BellButton(onPressed: onNotificationsTap),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Không cảnh: giữ status bar sáng như cũ; có cảnh: theo nền trời
      value:
          scene != null &&
              ThemeData.estimateBrightnessForColor(bg) == Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: scene == null
          ? Material(
              color: bg,
              shape: const RoundedRectangleBorder(borderRadius: _radius),
              child: bar,
            )
          : ClipRRect(
              borderRadius: _radius,
              child: Material(
                type: MaterialType.transparency,
                child: SeasonScene(
                  decor: scene,
                  child: ConstrainedBox(
                    // Chừa chỗ cho mặt đất và Owly dưới hàng tiêu đề
                    constraints: BoxConstraints(
                      minHeight: topInset + _sceneExtent,
                    ),
                    // Hàng tiêu đề nằm trên cùng để Owly không che nút
                    child: Align(alignment: Alignment.topCenter, child: bar),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Dòng phụ "Trung tâm Ánh Dương ▾" — chạm mở sheet nơi làm việc.
class _WorkplaceLine extends StatelessWidget {
  const _WorkplaceLine({required this.label, required this.color, this.onTap});
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context)!.teacherWorkplaceWithLabel(label),
    excludeSemantics: true,
    child: InkWell(
      key: const Key('teacher_top_bar_workplace'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        // Vùng chạm đủ cao dù chữ nhỏ
        constraints: const BoxConstraints(minHeight: 28),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color.withValues(alpha: .9),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: color),
          ],
        ),
      ),
    ),
  );
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({
    super.key,
    required this.fill,
    required this.tooltip,
    required this.onPressed,
    required this.child,
  });
  final Color fill;
  final String tooltip;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: child,
    style: IconButton.styleFrom(
      backgroundColor: fill,
      fixedSize: const Size.square(44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

/// Tin nhắn: chỉ chấm khi có tin chưa đọc (chấm = có mới).
class _MessagesButton extends StatelessWidget {
  const _MessagesButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MessagesUnreadCubit?>();
    if (cubit == null) return _build(context, 0);
    return BlocSelector<MessagesUnreadCubit, MessagesUnreadState, int>(
      bloc: cubit,
      selector: (s) => s.total,
      builder: _build,
    );
  }

  Widget _build(BuildContext context, int unread) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      key: const Key('teacher_top_bar_messages'),
      tooltip: unread > 0
          ? l10n.studentMsgUnreadBadge(unread)
          : l10n.studentMsgTitle,
      onPressed: onPressed,
      style: IconButton.styleFrom(fixedSize: const Size(40, 44)),
      icon: Badge(
        isLabelVisible: unread > 0,
        smallSize: 9,
        backgroundColor: context.tokens.errorLip,
        child: const Icon(Icons.chat_bubble_outline_rounded),
      ),
    );
  }
}

/// Chuông: số thông báo chưa đọc (số = cần đếm).
class _BellButton extends StatelessWidget {
  const _BellButton({required this.onPressed});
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
      child: IconButton(
        key: const Key('teacher_top_bar_notifications'),
        tooltip: l10n.notifications,
        onPressed: onPressed,
        style: IconButton.styleFrom(fixedSize: const Size(40, 44)),
        icon: Badge(
          isLabelVisible: unread > 0,
          label: Text(unread > 99 ? '99+' : '$unread'),
          child: const Icon(Icons.notifications_outlined),
        ),
      ),
    );
  }
}
