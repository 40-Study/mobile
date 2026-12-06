import 'dart:async';

import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/l10n/app_localizations.dart';

/// Banner trong app cho push tới lúc app đang mở (foreground).
///
/// Dùng ScaffoldMessenger gốc ([messengerKey]); l10n đọc từ context của
/// navigator ([navigatorKey]) vì messenger nằm trên Localizations. Luôn chỉ có
/// tối đa 1 banner push; SnackBar khác của app (dùng chung messenger gốc) không
/// bị xoá.
class PushForegroundBanner {
  PushForegroundBanner({
    required this.navigatorKey,
    required this.messengerKey,
    required this.onView,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final GlobalKey<ScaffoldMessengerState> messengerKey;

  /// Bấm "Xem": mở đích của thông báo (cùng logic bấm push).
  final void Function(NotificationModel notification) onView;

  static const displayDuration = Duration(seconds: 5);

  _BannerEntry? _entry;

  void show(NotificationModel notification) {
    final messenger = messengerKey.currentState;
    final context = navigatorKey.currentContext;
    if (messenger == null || context == null) return;
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;

    final previous = _entry;
    if (previous != null && !previous.visible) {
      // Banner cũ chưa hiện xong (xếp hàng sau SnackBar của app hoặc đang
      // trượt vào): đổi nội dung sang push mới thay vì xếp thêm banner —
      // hiện push mới nhất, không dồn hàng, không động tới hàng chờ của app.
      previous.notification.value = notification;
      return;
    }
    // Banner cũ đang hiện (chắc chắn là SnackBar hiện tại): chỉ ẩn nó, giữ
    // nguyên SnackBar của app đang chờ.
    if (previous != null) messenger.hideCurrentSnackBar();

    final entry = _BannerEntry(ValueNotifier(notification));
    entry.controller = messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: displayDuration,
        // Có action thì SnackBar mặc định không tự ẩn; banner push phải tự ẩn
        persist: false,
        onVisible: () => entry.visible = true,
        content: ValueListenableBuilder<NotificationModel>(
          valueListenable: entry.notification,
          builder: (_, n, _) => _BannerContent(
            title: n.title.trim().isNotEmpty
                ? n.title.trim()
                : l10n.pushForegroundFallbackTitle,
            body: n.body.trim(),
          ),
        ),
        action: SnackBarAction(
          label: l10n.pushForegroundView,
          onPressed: () => onView(entry.notification.value),
        ),
      ),
    );
    _entry = entry;
    unawaited(
      entry.controller!.closed.then((_) {
        if (identical(_entry, entry)) _entry = null;
      }),
    );
  }

  /// Đăng xuất / đổi tài khoản: ẩn banner của tài khoản cũ (xoá cả hàng chờ:
  /// SnackBar của phiên cũ không còn ý nghĩa).
  void hide() {
    if (_entry == null) return;
    _entry = null;
    messengerKey.currentState?.clearSnackBars();
  }
}

class _BannerEntry {
  _BannerEntry(this.notification);

  /// Nội dung đang/ sẽ hiện; banner còn chờ thì đổi sang push mới nhất.
  final ValueNotifier<NotificationModel> notification;
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? controller;

  /// SnackBar đã hiện xong (onVisible): chắc chắn là SnackBar hiện tại.
  bool visible = false;
}

class _BannerContent extends StatelessWidget {
  const _BannerContent({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      if (body.isNotEmpty)
        Text(body, maxLines: 2, overflow: TextOverflow.ellipsis),
    ],
  );
}
