import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/messages/messages_unread_cubit.dart';
import 'package:study/features/student/presentation/messages/open_messages.dart';
import 'package:study/l10n/app_localizations.dart';

/// Bọc shell: tạo [MessagesUnreadCubit] (M4) cho header dùng.
class MessagesUnreadScope extends StatelessWidget {
  const MessagesUnreadScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => diContainer<MessagesUnreadCubit>()..start(),
    child: child,
  );
}

/// Icon tin nhắn có badge chưa đọc; cần [MessagesUnreadCubit] ở trên cây
/// (không có thì hiện icon không badge). Bấm → [openMessages].
class MessagesHeaderButton extends StatelessWidget {
  const MessagesHeaderButton({super.key, this.color, this.onPressed});

  final Color? color;

  /// Mặc định mở màn tin nhắn.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = _maybeCubit(context);
    void open() => (onPressed ?? () => openMessages(context))();
    if (cubit == null) {
      return IconButton(
        tooltip: l10n.studentMsgTitle,
        color: color,
        onPressed: open,
        icon: const Icon(Icons.chat_bubble_outline),
      );
    }
    return BlocSelector<MessagesUnreadCubit, MessagesUnreadState, int>(
      bloc: cubit,
      selector: (s) => s.total,
      builder: (context, total) => IconButton(
        tooltip: total > 0
            ? l10n.studentMsgUnreadBadge(total)
            : l10n.studentMsgTitle,
        color: color,
        onPressed: open,
        icon: Badge(
          isLabelVisible: total > 0,
          label: Text(total > 99 ? '99+' : '$total'),
          child: const Icon(Icons.chat_bubble_outline),
        ),
      ),
    );
  }

  static MessagesUnreadCubit? _maybeCubit(BuildContext context) =>
      context.read<MessagesUnreadCubit?>();
}
