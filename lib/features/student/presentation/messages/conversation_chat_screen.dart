import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/messages/conversation_chat_cubit.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_realtime.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/features/student/presentation/messages/messages_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/chat/chat.dart';
import 'package:study/widgets/empty_state.dart';

/// Push màn chat; repository/realtime/nháp lấy từ RepositoryProvider ở trên cây.
Future<void> pushConversationChat(
  BuildContext context,
  String conversationId, {
  required String viewerId,
  String viewerName = '',
}) {
  final page = conversationChatPage(
    context,
    conversationId,
    viewerId: viewerId,
    viewerName: viewerName,
  );
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => page));
}

/// Trang chat hoàn chỉnh (deps + cubit + màn), deps đọc từ [context].
Widget conversationChatPage(
  BuildContext context,
  String conversationId, {
  required String viewerId,
  String viewerName = '',
}) {
  final repository = context.read<MessagesRepository>();
  final realtime = context.read<MessagesRealtime>();
  final drafts = context.read<ChatDraftStore>();
  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: repository),
      RepositoryProvider.value(value: realtime),
      RepositoryProvider.value(value: drafts),
    ],
    child: BlocProvider(
      create: (_) => ConversationChatCubit(
        repository,
        realtime,
        conversationId: conversationId,
        viewerId: viewerId,
        viewerName: viewerName,
      )..load(),
      child: ConversationChatScreen(viewerId: viewerId),
    ),
  );
}

/// Màn chat (M2): cần [ConversationChatCubit] + [ChatDraftStore] ở trên cây.
class ConversationChatScreen extends StatefulWidget {
  const ConversationChatScreen({super.key, required this.viewerId});

  final String viewerId;

  @override
  State<ConversationChatScreen> createState() => _ConversationChatScreenState();
}

class _ConversationChatScreenState extends State<ConversationChatScreen> {
  final _composer = TextEditingController();
  // Báo cubit khi app vào nền để hoãn đánh dấu đã đọc
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => context.read<ConversationChatCubit>().appVisibilityChanged(
      foreground: true,
    ),
    onHide: () => context.read<ConversationChatCubit>().appVisibilityChanged(
      foreground: false,
    ),
  );
  String? _editingId;
  late final ChatDraftStore _drafts = context.read<ChatDraftStore>();
  late final String _conversationId = context
      .read<ConversationChatCubit>()
      .conversationId;

  @override
  void initState() {
    super.initState();
    _composer.text = _drafts.read(_conversationId);
    _lifecycle;
  }

  @override
  void dispose() {
    if (_editingId == null) _drafts.write(_conversationId, _composer.text);
    _lifecycle.dispose();
    _composer.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    if (_editingId != null) return;
    _drafts.write(_conversationId, text);
    context.read<ConversationChatCubit>().composerChanged(text);
  }

  Future<void> _onSend(String text) async {
    final cubit = context.read<ConversationChatCubit>();
    final editing = _editingId;
    if (editing != null) {
      setState(() => _editingId = null);
      _composer.text = _drafts.read(_conversationId);
      await cubit.edit(editing, text);
      if (!mounted || _editingId != null) return;
      // Sửa lỗi → quay lại chế độ sửa, giữ nguyên text vừa nhập
      final msg = _messageById(cubit.state, editing);
      if (msg != null && msg.content != text) {
        _drafts.write(_conversationId, _composer.text);
        setState(() => _editingId = editing);
        _composer.text = text;
      }
      return;
    }
    _drafts.write(_conversationId, '');
    cubit.send(text);
  }

  void _startEdit(ConversationMessage m) {
    if (_editingId == null) _drafts.write(_conversationId, _composer.text);
    setState(() => _editingId = m.id);
    _composer.text = m.content ?? '';
  }

  static ConversationMessage? _messageById(
    ConversationChatState state,
    String id,
  ) {
    for (final m in state.messages) {
      if (m.id == id && !m.isLocal) return m;
    }
    return null;
  }

  void _cancelEdit() {
    setState(() => _editingId = null);
    _composer.text = _drafts.read(_conversationId);
  }

  // Thay snackbar cũ để thông báo mới hiện ngay
  void _snack(String text) => ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _showActions(ConversationMessage m, bool blocked) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ConversationChatCubit>();
    final mine = m.senderId == widget.viewerId;
    final myReactions = {
      for (final r in m.reactions)
        if (r.userIds.contains(widget.viewerId)) r.emoji,
    };
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!blocked)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ChatReactionPickerRow(
                  selected: myReactions,
                  onPicked: (e) => Navigator.pop(ctx, 'react:$e'),
                ),
              ),
            if ((m.content ?? '').isNotEmpty)
              ListTile(
                leading: const Icon(Icons.copy),
                title: Text(l10n.studentMsgCopy),
                onTap: () => Navigator.pop(ctx, 'copy'),
              ),
            if (!blocked)
              ListTile(
                leading: Icon(
                  m.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                ),
                title: Text(
                  m.isPinned ? l10n.studentMsgUnpin : l10n.studentMsgPin,
                ),
                onTap: () => Navigator.pop(ctx, 'pin'),
              ),
            if (mine && !blocked && m.type == 'TEXT')
              ListTile(
                leading: const Icon(Icons.edit),
                title: Text(l10n.studentMsgEdit),
                onTap: () => Navigator.pop(ctx, 'edit'),
              ),
            if (mine && !blocked)
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: Theme.of(ctx).colorScheme.error,
                ),
                title: Text(l10n.studentMsgDelete),
                onTap: () => Navigator.pop(ctx, 'delete'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action.startsWith('react:')) {
      await cubit.toggleReaction(m.id, action.substring(6));
    } else if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: m.content ?? ''));
      if (mounted) _snack(l10n.studentMsgCopied);
    } else if (action == 'pin') {
      await cubit.togglePin(m.id);
    } else if (action == 'edit') {
      _startEdit(m);
    } else if (action == 'delete') {
      await _confirmDelete(m.id);
    }
  }

  Future<void> _showFailedActions(ConversationMessage m) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ConversationChatCubit>();
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.refresh),
              title: Text(l10n.studentMsgRetry),
              onTap: () => Navigator.pop(ctx, 'retry'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l10n.studentMsgDiscard),
              onTap: () => Navigator.pop(ctx, 'discard'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'retry') await cubit.retry(m.localId!);
    if (action == 'discard') cubit.discardFailed(m.localId!);
  }

  Future<void> _confirmDelete(String id) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.studentMsgDeleteTitle),
        content: Text(l10n.studentMsgDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.studentMsgDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<ConversationChatCubit>().delete(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failures = BlocListener<ConversationChatCubit, ConversationChatState>(
      listenWhen: (p, c) => p.actionSerial != c.actionSerial,
      listener: (context, state) {
        final f = state.actionFailure;
        if (f != null) _snack(messagesFailureText(l10n, f));
      },
      child: _consumer(l10n),
    );
    return failures;
  }

  Widget _consumer(AppLocalizations l10n) {
    return BlocConsumer<ConversationChatCubit, ConversationChatState>(
      listenWhen: (p, c) =>
          (!p.isBlocked && c.isBlocked) || p.messages != c.messages,
      listener: (context, state) {
        final editing = _editingId;
        if (editing != null) {
          if (state.isBlocked) {
            _cancelEdit();
          } else if (_messageById(state, editing) == null) {
            // Tin đang sửa vừa bị xoá (WS) → thoát chế độ sửa
            _cancelEdit();
            _snack(l10n.studentMsgEditTargetDeleted);
          }
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: _ChatTitle(state: state, viewerId: widget.viewerId),
        ),
        body: _buildBody(context, state),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ConversationChatState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ConversationChatCubit>();
    switch (state.status) {
      case ConversationChatStatus.initial:
      case ConversationChatStatus.loading:
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      case ConversationChatStatus.failure:
        return EmptyState(
          icon: Icons.forum_outlined,
          message: messagesFailureText(l10n, state.failure!),
          actionLabel: l10n.retry,
          onAction: cubit.load,
        );
      case ConversationChatStatus.success:
        break;
    }
    final pinned = state.pinnedMessage;
    return Column(
      children: [
        if (pinned != null) ChatPinnedBanner(text: pinned.content ?? ''),
        Expanded(child: _buildMessages(context, state)),
        ChatTypingIndicator(names: state.typingNames.values.toList()),
        ChatComposer(
          key: const Key('chat-composer'),
          controller: _composer,
          onSend: _onSend,
          onChanged: _onChanged,
          enabled: !state.isBlocked,
          disabledText: l10n.studentMsgBlocked,
          maxLength: messageMaxLength,
          editing: _editingId != null,
          onCancelEdit: _cancelEdit,
        ),
      ],
    );
  }

  Widget _buildMessages(BuildContext context, ConversationChatState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ConversationChatCubit>();
    if (state.messages.isEmpty) {
      return Center(child: Text(l10n.studentMsgNoMessagesYet));
    }
    final entries = groupChatByDay<ConversationMessage>(
      state.messages,
      timeOf: (m) => m.createdAt,
      senderOf: (m) => m.senderId,
    ).reversed.toList();
    final isGroup = state.conversation?.isGroup ?? false;
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        // List đảo ngược → gần đầu lịch sử khi extentAfter nhỏ
        if (n.metrics.extentAfter < 400) cubit.loadOlder();
        return false;
      },
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: entries.length + (state.loadingOlder ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= entries.length) {
            return const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }
          return switch (entries[i]) {
            ChatDayEntry(:final day) => ChatDaySeparator(day: day),
            ChatItemEntry(:final item, :final firstOfGroup) => _bubble(
              item,
              showSender: isGroup && firstOfGroup,
              blocked: state.isBlocked,
            ),
          };
        },
      ),
    );
  }

  Widget _bubble(
    ConversationMessage m, {
    required bool showSender,
    required bool blocked,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ConversationChatCubit>();
    final mine = m.senderId == widget.viewerId;
    final content = (m.content ?? '').trim();
    final failed = m.sendState == MessageSendState.failed;
    return ChatBubble(
      key: Key('message-${m.localId ?? m.id}'),
      text: content.isNotEmpty ? content : l10n.studentMsgAttachment,
      isMine: mine,
      senderName: m.senderDisplayName,
      avatarUrl: m.senderAvatar,
      showSender: showSender && !mine,
      time: m.createdAt,
      status: switch (m.sendState) {
        MessageSendState.sending => ChatBubbleStatus.sending,
        MessageSendState.failed => ChatBubbleStatus.failed,
        MessageSendState.sent => ChatBubbleStatus.sent,
      },
      edited: m.isEdited,
      pinned: m.isPinned,
      quote: m.replyToContent,
      reactions: [
        for (final r in m.reactions)
          ChatReactionChip(
            emoji: r.emoji,
            count: r.count,
            mine: r.userIds.contains(widget.viewerId),
          ),
      ],
      onReactionTap: m.isLocal || blocked
          ? null
          : (e) => cubit.toggleReaction(m.id, e),
      onRetry: failed ? () => _showFailedActions(m) : null,
      onLongPress: m.isLocal
          ? (failed ? () => _showFailedActions(m) : null)
          : () => _showActions(m, blocked),
    );
  }
}

class _ChatTitle extends StatelessWidget {
  const _ChatTitle({required this.state, required this.viewerId});

  final ConversationChatState state;
  final String viewerId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final conv = state.conversation;
    if (conv == null) return Text(l10n.studentMsgTitle);
    final name = conv.displayName(viewerId);
    final peer = conv.peer(viewerId);
    final subtitle = conv.isGroup
        ? l10n.studentMsgMembers(conv.participants.length)
        : (peer?.isOnline ?? false)
        ? l10n.studentMsgOnline
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name.isEmpty ? l10n.studentMsgUnknownUser : name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null)
          Text(subtitle, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
