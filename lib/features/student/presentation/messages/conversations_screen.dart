import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/messages/conversation_list_cubit.dart';
import 'package:study/features/student/bloc/messages/message_search_cubit.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/presentation/messages/conversation_chat_screen.dart';
import 'package:study/features/student/presentation/messages/messages_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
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
              minTileHeight: 52,
              leading: Icon(
                c.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
              ),
              title: Text(
                c.isPinned ? l10n.studentMsgUnpin : l10n.studentMsgPin,
              ),
              onTap: () => Navigator.pop(ctx, 'pin'),
            ),
            ListTile(
              minTileHeight: 52,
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
            ListTile(
              minTileHeight: 52,
              leading: const Icon(Icons.close_rounded),
              title: Text(l10n.cancel),
              onTap: () => Navigator.pop(ctx),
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
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(l10n.studentMsgTitle),
        centerTitle: false,
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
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
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: TextField(
                controller: _search,
                onChanged: _onQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.studentMsgSearchHint,
                  prefixIcon: Icon(Icons.search, color: cs.onSurfaceVariant),
                  isDense: true,
                  filled: true,
                  fillColor: cs.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.borderFull,
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.borderFull,
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadius.borderFull,
                    borderSide: BorderSide(color: cs.primary, width: 1.5),
                  ),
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
        if (state.conversations.isEmpty) return const _ListSkeleton();
      case ConversationListStatus.failure:
        return SingleChildScrollView(
          child: EmptyState(
            style: EmptyStateStyle.inline,
            icon: Icons.wifi_off_rounded,
            message: messagesFailureText(l10n, state.failure!),
            actionLabel: l10n.retry,
            onAction: cubit.load,
          ),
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
              style: EmptyStateStyle.inline,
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
        child: ListView.separated(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          itemCount: visible.length + (state.loadingMore ? 1 : 0),
          separatorBuilder: (_, _) => const _RowDivider(),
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
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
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
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.lg,
      AppSpacing.lg,
      AppSpacing.xs,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
  );
}

/// Kẻ mảnh giữa các dòng hội thoại (thụt theo avatar).
class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: AppSpacing.lg + 48 + AppSpacing.md,
    endIndent: AppSpacing.lg,
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}

/// Skeleton danh sách khi tải lần đầu.
class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) => ListView.builder(
    physics: const NeverScrollableScrollPhysics(),
    itemCount: 6,
    itemBuilder: (_, _) => const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          AppSkeleton(width: 48, height: 48, radius: AppRadius.full),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSkeleton(width: 140, height: 12),
                AppSpacing.vGap8,
                AppSkeleton(height: 10),
              ],
            ),
          ),
        ],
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
    final success = context.tokens.success;
    final avatar = c.isGroup
        ? CircleAvatar(
            radius: 24,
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
              CachedAvatar(url: peer?.avatarUrl, name: name, radius: 24),
              if (peer?.isOnline ?? false)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: success,
                      shape: BoxShape.circle,
                      border: Border.all(color: cs.surface, width: 2),
                    ),
                  ),
                ),
            ],
          );
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              avatar,
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name.isEmpty ? l10n.studentMsgUnknownUser : name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.titleSmall?.copyWith(
                              fontWeight: unread
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        if (c.isPinned)
                          Padding(
                            padding: const EdgeInsets.only(left: AppSpacing.xs),
                            child: Icon(
                              Icons.push_pin,
                              size: AppIconSize.xs,
                              color: cs.primary,
                              semanticLabel: l10n.studentMsgPinnedConversation,
                            ),
                          ),
                        if (c.isMuted)
                          Padding(
                            padding: const EdgeInsets.only(left: AppSpacing.xs),
                            child: Icon(
                              Icons.notifications_off,
                              size: AppIconSize.xs,
                              color: cs.onSurfaceVariant,
                              semanticLabel: l10n.studentMsgMuted,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      conversationPreview(l10n, c, viewerId),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodySmall?.copyWith(
                        color: unread ? cs.onSurface : cs.onSurfaceVariant,
                        fontWeight: unread ? FontWeight.w600 : null,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.hGap8,
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (time != null)
                    Text(
                      time,
                      style: tt.labelSmall?.copyWith(
                        color: unread ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                  if (unread) ...[
                    AppSpacing.vGap4,
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      constraints: const BoxConstraints(minWidth: 20),
                      decoration: BoxDecoration(
                        color: c.isMuted ? cs.outline : cs.primary,
                        borderRadius: AppRadius.borderFull,
                      ),
                      child: Text(
                        c.unreadCount > 99 ? '99+' : '${c.unreadCount}',
                        textAlign: TextAlign.center,
                        style: tt.labelSmall?.copyWith(
                          color: c.isMuted ? cs.surface : cs.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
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
