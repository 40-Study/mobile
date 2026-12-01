import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/messages/conversation_list_cubit.dart';
import 'package:study/features/student/bloc/messages/message_search_cubit.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/presentation/messages/conversation_chat_screen.dart';
import 'package:study/features/student/presentation/messages/messages_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/cached_avatar.dart';
import 'package:study/widgets/empty_state.dart';

/// Danh sách hội thoại (M1) + tìm kiếm.
/// Cần [ConversationListCubit], [MessageSearchCubit] và repository/realtime (RepositoryProvider) ở trên cây.
class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({
    super.key,
    required this.viewerId,
    this.viewerName = '',
    this.actions = const [],
  });

  final String viewerId;
  final String viewerName;

  /// Action phụ trên AppBar (vd phụ huynh: nhắn giáo viên của con).
  final List<Widget> actions;

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    setState(() => _query = value.trim());
    context.read<MessageSearchCubit>().queryChanged(value);
  }

  void _open(String conversationId) => pushConversationChat(
    context,
    conversationId,
    viewerId: widget.viewerId,
    viewerName: widget.viewerName,
  );

  Future<void> _showActions(Conversation c) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ConversationListCubit>();
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                c.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
              ),
              title: Text(
                c.isPinned ? l10n.studentMsgUnpin : l10n.studentMsgPin,
              ),
              onTap: () => Navigator.pop(ctx, 'pin'),
            ),
            ListTile(
              leading: Icon(
                c.isMuted
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
              ),
              title: Text(
                c.isMuted ? l10n.studentMsgUnmute : l10n.studentMsgMute,
              ),
              onTap: () => Navigator.pop(ctx, 'mute'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'pin') await cubit.togglePinned(c.id);
    if (action == 'mute') await cubit.toggleMuted(c.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.studentMsgTitle),
        actions: widget.actions,
      ),
      body: BlocListener<ConversationListCubit, ConversationListState>(
        listenWhen: (p, c) => p.actionSerial != c.actionSerial,
        listener: (context, state) {
          final f = state.actionFailure;
          if (f == null) return;
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            SnackBar(content: Text(messagesFailureText(l10n, f))),
          );
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: _onQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.studentMsgSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.cancel,
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _search.clear();
                            _onQuery('');
                          },
                        ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<ConversationListCubit, ConversationListState>(
                builder: _buildBody,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ConversationListState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ConversationListCubit>();
    switch (state.status) {
      case ConversationListStatus.initial:
      case ConversationListStatus.loading:
        if (state.conversations.isEmpty) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
      case ConversationListStatus.failure:
        return EmptyState(
          icon: Icons.cloud_off,
          message: messagesFailureText(l10n, state.failure!),
          actionLabel: l10n.retry,
          onAction: cubit.load,
        );
      case ConversationListStatus.success:
        break;
    }
    final q = _query.toLowerCase();
    final visible = q.isEmpty
        ? state.conversations
        : state.conversations
              .where(
                (c) => c.displayName(widget.viewerId).toLowerCase().contains(q),
              )
              .toList();
    if (q.isNotEmpty) return _buildSearch(context, visible);
    if (visible.isEmpty) {
      return RefreshIndicator(
        onRefresh: cubit.refresh,
        child: ListView(
          children: [
            const SizedBox(height: 48),
            EmptyState(
              icon: Icons.forum_outlined,
              message: l10n.studentMsgEmpty,
            ),
          ],
        ),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 300) cubit.loadMore();
        return false;
      },
      child: RefreshIndicator(
        onRefresh: cubit.refresh,
        child: ListView.builder(
          itemCount: visible.length + (state.loadingMore ? 1 : 0),
          itemBuilder: (context, i) {
            if (i >= visible.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              );
            }
            final c = visible[i];
            return ConversationTile(
              key: Key('conversation-${c.id}'),
              conversation: c,
              viewerId: widget.viewerId,
              onTap: () => _open(c.id),
              onLongPress: () => _showActions(c),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearch(BuildContext context, List<Conversation> matches) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    return BlocBuilder<MessageSearchCubit, MessageSearchState>(
      builder: (context, search) {
        final byId = {
          for (final c
              in context.read<ConversationListCubit>().state.conversations)
            c.id: c,
        };
        return ListView(
          children: [
            _SectionTitle(l10n.studentMsgSearchConversationsSection),
            if (matches.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(l10n.studentMsgNoMatch, style: tt.bodySmall),
              ),
            for (final c in matches)
              ConversationTile(
                conversation: c,
                viewerId: widget.viewerId,
                onTap: () => _open(c.id),
                onLongPress: () => _showActions(c),
              ),
            if (search.query.length >= messageSearchMinLength) ...[
              _SectionTitle(l10n.studentMsgSearchMessagesSection),
              switch (search.status) {
                MessageSearchStatus.loading ||
                MessageSearchStatus.idle => const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                MessageSearchStatus.failure => ListTile(
                  title: Text(messagesFailureText(l10n, search.failure!)),
                  trailing: TextButton(
                    onPressed: context.read<MessageSearchCubit>().retry,
                    child: Text(l10n.retry),
                  ),
                ),
                MessageSearchStatus.success when search.results.isEmpty =>
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      l10n.studentMsgSearchNoResult,
                      style: tt.bodySmall,
                    ),
                  ),
                MessageSearchStatus.success => Column(
                  children: [
                    for (final m in search.results)
                      ListTile(
                        key: Key('search-result-${m.id}'),
                        leading: CachedAvatar(
                          url: m.senderAvatar,
                          name: m.senderDisplayName,
                          radius: 18,
                        ),
                        title: Text(
                          byId[m.conversationId]?.displayName(
                                widget.viewerId,
                              ) ??
                              m.senderDisplayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          m.content ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => _open(m.conversationId),
                      ),
                  ],
                ),
              },
            ],
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}

/// Một dòng hội thoại: avatar, tên, tin cuối, giờ, chưa đọc, ghim, tắt tiếng.
class ConversationTile extends StatelessWidget {
  const ConversationTile({
    super.key,
    required this.conversation,
    required this.viewerId,
    this.onTap,
    this.onLongPress,
  });

  final Conversation conversation;
  final String viewerId;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final c = conversation;
    final peer = c.peer(viewerId);
    final name = c.displayName(viewerId);
    final unread = c.unreadCount > 0;
    final time = _timeLabel(l10n, c.lastMessage?.createdAt ?? c.lastMessageAt);
    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      leading: c.isGroup
          ? CircleAvatar(
              backgroundColor: cs.secondaryContainer,
              child: Icon(
                Icons.groups,
                color: cs.onSecondaryContainer,
                semanticLabel: l10n.studentMsgGroup,
              ),
            )
          : Stack(
              clipBehavior: Clip.none,
              children: [
                CachedAvatar(url: peer?.avatarUrl, name: name, radius: 22),
                if (peer?.isOnline ?? false)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: cs.surface, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              name.isEmpty ? l10n.studentMsgUnknownUser : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.titleSmall?.copyWith(
                fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (c.isPinned)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(
                Icons.push_pin,
                size: 14,
                color: cs.primary,
                semanticLabel: l10n.studentMsgPinnedConversation,
              ),
            ),
          if (c.isMuted)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(
                Icons.notifications_off,
                size: 14,
                color: cs.onSurfaceVariant,
                semanticLabel: l10n.studentMsgMuted,
              ),
            ),
          if (time != null)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                time,
                style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
        ],
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              conversationPreview(l10n, c, viewerId),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.bodySmall?.copyWith(
                color: unread ? cs.onSurface : cs.onSurfaceVariant,
                fontWeight: unread ? FontWeight.w600 : null,
              ),
            ),
          ),
          if (unread)
            Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              constraints: const BoxConstraints(minWidth: 20),
              decoration: BoxDecoration(
                color: c.isMuted ? cs.outline : cs.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                c.unreadCount > 99 ? '99+' : '${c.unreadCount}',
                textAlign: TextAlign.center,
                style: tt.labelSmall?.copyWith(color: cs.onPrimary),
              ),
            ),
        ],
      ),
    );
  }
}

/// Nội dung dòng phụ của hội thoại (theo web `conversationPreviewText`).
String conversationPreview(
  AppLocalizations l10n,
  Conversation c,
  String viewerId,
) {
  final last = c.lastMessage;
  if (last == null) {
    return c.messageCount > 0 || c.lastMessageAt != null
        ? l10n.studentMsgPreviewFallback
        : l10n.studentMsgNoMessagesYet;
  }
  final content = last.content?.trim() ?? '';
  final text = content.isNotEmpty
      ? content
      : last.isImageOnly
      ? l10n.studentMsgPreviewImage
      : last.attachmentCount > 0 || last.type == 'FILE'
      ? l10n.studentMsgPreviewFile
      : last.type != 'TEXT'
      ? l10n.studentMsgAttachment
      : l10n.studentMsgPreviewFallback;
  return last.senderId == viewerId ? l10n.studentMsgYou(text) : text;
}

String? _timeLabel(AppLocalizations l10n, DateTime? at) {
  if (at == null) return null;
  final local = at.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  if (day == today) return DateFormat.Hm().format(local);
  if (day == today.subtract(const Duration(days: 1))) {
    return l10n.studentMsgYesterday;
  }
  return DateFormat('dd/MM').format(local);
}
