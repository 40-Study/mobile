import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/messages/conversation_list_cubit.dart';
import 'package:study/features/student/bloc/messages/message_search_cubit.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_realtime.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/features/student/presentation/messages/conversation_chat_screen.dart';
import 'package:study/features/student/presentation/messages/conversations_screen.dart';
import 'package:study/features/student/presentation/messages/messages_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/chat/chat_draft_store.dart';

({String id, String name})? _viewer(BuildContext context) {
  final auth = context.read<AuthBloc?>()?.state;
  if (auth is! AuthAuthenticated || auth.user.id.isEmpty) return null;
  final user = auth.user;
  return (id: user.id, name: user.fullName ?? user.username ?? '');
}

Widget _withDeps(Widget child) => MultiRepositoryProvider(
  providers: [
    RepositoryProvider.value(value: diContainer<MessagesRepository>()),
    RepositoryProvider.value(value: diContainer<MessagesRealtime>()),
    RepositoryProvider.value(value: diContainer<ChatDraftStore>()),
  ],
  child: child,
);

/// Mở danh sách hội thoại (M1); [appBarActions] cho vai khác (vd phụ huynh).
Future<void> openMessages(
  BuildContext context, {
  List<Widget> appBarActions = const [],
}) {
  final viewer = _viewer(context);
  if (viewer == null) return Future.value();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _withDeps(
        MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => ConversationListCubit(
                diContainer<MessagesRepository>(),
                diContainer<MessagesRealtime>(),
                viewerId: viewer.id,
              )..load(),
            ),
            BlocProvider(
              create: (_) =>
                  MessageSearchCubit(diContainer<MessagesRepository>()),
            ),
          ],
          child: ConversationsScreen(
            viewerId: viewer.id,
            viewerName: viewer.name,
            actions: appBarActions,
          ),
        ),
      ),
    ),
  );
}

/// Mở thẳng 1 hội thoại (vd từ thông báo, nhóm).
Future<void> openConversation(BuildContext context, String conversationId) {
  final viewer = _viewer(context);
  if (viewer == null || !isUuid(conversationId)) return Future.value();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _withDeps(
        _ChatLauncher(
          conversationId: conversationId.trim(),
          viewerId: viewer.id,
          viewerName: viewer.name,
        ),
      ),
    ),
  );
}

// Đọc deps từ RepositoryProvider vừa bọc ở trên
class _ChatLauncher extends StatelessWidget {
  const _ChatLauncher({
    required this.conversationId,
    required this.viewerId,
    required this.viewerName,
  });

  final String conversationId;
  final String viewerId;
  final String viewerName;

  @override
  Widget build(BuildContext context) => conversationChatPage(
    context,
    conversationId,
    viewerId: viewerId,
    viewerName: viewerName,
  );
}

final _openingDirect = <String>{};

/// Bắt đầu chat 1-1 với [userId] (M3): POST /conversations/direct rồi mở chat.
/// Lỗi (vd không có quan hệ hợp lệ) → snackbar.
Future<void> openDirectConversation(BuildContext context, String userId) async {
  final viewer = _viewer(context);
  final target = userId.trim();
  if (viewer == null || !isUuid(target) || target == viewer.id) return;
  // Prevent duplicate tap khi đang tạo
  if (!_openingDirect.add(target)) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context)!;
  try {
    final result = await diContainer<MessagesRepository>().openDirect(target);
    if (!context.mounted) return;
    final failure = result.errorOrNull;
    if (failure != null) {
      messenger?.showSnackBar(
        SnackBar(content: Text(messagesFailureText(l10n, failure))),
      );
      return;
    }
    await openConversation(context, result.valueOrNull!.id);
  } finally {
    _openingDirect.remove(target);
  }
}
