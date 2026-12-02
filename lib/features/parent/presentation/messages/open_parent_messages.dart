import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/teacher_contacts/parent_teacher_contacts_cubit.dart';
import 'package:study/features/parent/presentation/messages/parent_teacher_contacts_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/parent_teacher_contacts_repository.dart';
import 'package:study/features/student/bloc/messages/messages_unread_cubit.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/features/student/presentation/messages/messages_failure_text.dart';
import 'package:study/features/student/presentation/messages/messages_unread_badge.dart';
import 'package:study/features/student/presentation/messages/open_messages.dart';
import 'package:study/l10n/app_localizations.dart';

/// Mở danh sách hội thoại của phụ huynh (dùng lại màn tin nhắn học sinh)
/// kèm action "Nhắn giáo viên".
Future<void> openParentMessages(BuildContext context) =>
    openMessages(context, appBarActions: [const _MessageTeacherAction()]);

/// Mở danh bạ giáo viên của con; chọn → chat 1-1.
Future<void> openParentTeacherContacts(BuildContext context) {
  return Navigator.of(context).push(
    parentScopedRoute<void>(
      context,
      (_) => BlocProvider(
        create: (_) => ParentTeacherContactsCubit(
          diContainer<ParentTeacherContactsRepository>(),
        )..load(),
        child: Builder(
          builder: (ctx) => ParentTeacherContactsScreen(
            onContactTap: (c) => openParentTeacherChat(ctx, c.id),
          ),
        ),
      ),
    ),
  );
}

final _openingTeacher = <String>{};

/// Nhắn thẳng giáo viên [instructorId] (vd nút chi tiết lớp/khoá của con).
/// Backend chỉ cho khi liên kết active + `can_contact_teachers`;
/// lỗi → snackbar với câu riêng cho phụ huynh.
Future<void> openParentTeacherChat(
  BuildContext context,
  String instructorId,
) async {
  final target = instructorId.trim();
  if (!isUuid(target)) return;
  // Prevent duplicate tap khi đang tạo hội thoại
  if (!_openingTeacher.add(target)) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context)!;
  try {
    final result = await diContainer<MessagesRepository>().openDirect(target);
    if (!context.mounted) return;
    final failure = result.errorOrNull;
    if (failure != null) {
      messenger?.showSnackBar(
        SnackBar(content: Text(parentMessagesFailureText(l10n, failure))),
      );
      return;
    }
    await openConversation(context, result.valueOrNull!.id);
  } finally {
    _openingTeacher.remove(target);
  }
}

/// Map lỗi tạo DM cho phụ huynh; not-allowed dùng câu riêng.
String parentMessagesFailureText(AppLocalizations l10n, Failure failure) =>
    failure is ServerFailure && failure.code == conversationNotAllowedCode
    ? l10n.parentP5MsgNotAllowed
    : messagesFailureText(l10n, failure);

/// Bọc shell phụ huynh: cấp [MessagesUnreadCubit] cho badge header.
class ParentMessagesScope extends StatelessWidget {
  const ParentMessagesScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      diContainer.isRegistered<MessagesUnreadCubit>()
      ? MessagesUnreadScope(child: child)
      : child;
}

/// Icon Tin nhắn có badge chưa đọc cho header phụ huynh.
class ParentMessagesButton extends StatelessWidget {
  const ParentMessagesButton({super.key, this.color, this.onPressed});

  final Color? color;

  /// Mặc định [openParentMessages]; inject cho test.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => MessagesHeaderButton(
    key: const Key('parent_messages_button'),
    color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
    onPressed: onPressed ?? () => openParentMessages(context),
  );
}

class _MessageTeacherAction extends StatelessWidget {
  const _MessageTeacherAction();

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('parent_message_teacher_action'),
    tooltip: AppLocalizations.of(context)!.parentP5MessageTeacher,
    icon: const Icon(Icons.edit_square),
    onPressed: () => openParentTeacherContacts(context),
  );
}
