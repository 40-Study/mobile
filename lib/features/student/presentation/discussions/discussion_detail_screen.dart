import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/discussions/discussion_detail_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/presentation/discussions/discussion_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

/// Chi tiết `/discussions/:slug`: nội dung, comment, vote, xoá bài của mình.
/// Cần [DiscussionDetailCubit] ở trên cây; [viewerId] null → ẩn nút xoá.
class DiscussionDetailScreen extends StatefulWidget {
  const DiscussionDetailScreen({super.key, this.viewerId});

  final String? viewerId;

  @override
  State<DiscussionDetailScreen> createState() => _DiscussionDetailScreenState();
}

class _DiscussionDetailScreenState extends State<DiscussionDetailScreen> {
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  bool _isMine(String authorId) {
    final viewer = widget.viewerId;
    return viewer != null && viewer.isNotEmpty && viewer == authorId;
  }

  Future<void> _confirmDelete(String id, {required bool isPost}) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isPost
              ? l10n.studentDiscussionDeletePostTitle
              : l10n.studentDiscussionDeleteCommentTitle,
        ),
        content: Text(
          isPost
              ? l10n.studentDiscussionDeletePostMessage
              : l10n.studentDiscussionDeleteCommentMessage,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.studentDiscussionDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<DiscussionDetailCubit>().delete(id);
  }

  void _showSnack(String text) => ScaffoldMessenger.maybeOf(
    context,
  )?.showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentDiscussionDetailTitle)),
      body: MultiBlocListener(
        listeners: [
          BlocListener<DiscussionDetailCubit, DiscussionDetailState>(
            listenWhen: (p, c) => !p.postDeleted && c.postDeleted,
            listener: (context, _) {
              _showSnack(l10n.studentDiscussionDeleted);
              Navigator.of(context).maybePop();
            },
          ),
          BlocListener<DiscussionDetailCubit, DiscussionDetailState>(
            listenWhen: (p, c) => p.actionSerial != c.actionSerial,
            listener: (context, state) {
              final failure = state.actionFailure;
              if (failure == null) return;
              _showSnack(
                '${l10n.studentDiscussionActionFailed} '
                '${discussionFailureText(l10n, failure)}',
              );
            },
          ),
          BlocListener<DiscussionDetailCubit, DiscussionDetailState>(
            listenWhen: (p, c) =>
                p.commentStatus != c.commentStatus &&
                c.commentStatus == DiscussionCommentStatus.success,
            listener: (context, _) => _comment.clear(),
          ),
        ],
        child: BlocBuilder<DiscussionDetailCubit, DiscussionDetailState>(
          builder: (context, state) {
            final cubit = context.read<DiscussionDetailCubit>();
            final detail = state.detail;
            final failure = state.failure;
            if (detail == null) {
              if (failure != null) {
                return DiscussionFailureView(
                  message: discussionFailureText(l10n, failure),
                  onRetry: cubit.load,
                );
              }
              return const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              );
            }
            return Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: cubit.refresh,
                    child: _buildBody(context, state, detail),
                  ),
                ),
                _buildComposer(context, state),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    DiscussionDetailState state,
    DiscussionDetail detail,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final post = detail.post;
    final failure = state.failure;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        if (failure != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '${l10n.studentDiscussionRefreshFailed} '
              '${discussionFailureText(l10n, failure)}',
              style: TextStyle(color: cs.error),
            ),
          ),
        Text(
          discussionCategoryLabel(l10n, post.category),
          style: tt.labelMedium?.copyWith(color: cs.primary),
        ),
        if (post.title.isNotEmpty)
          Text(
            post.title,
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        const SizedBox(height: 4),
        DiscussionAuthorLink(
          authorId: post.authorId,
          authorName: post.authorName,
          date: post.createdAt,
        ),
        const SizedBox(height: 12),
        SelectableText(discussionPlainText(post.content), style: tt.bodyLarge),
        const SizedBox(height: 8),
        Row(
          children: [
            _UpvoteButton(
              id: post.id,
              voted: post.hasUpvoted,
              count: post.upvoteCount,
              busy: state.votingIds.contains(post.id),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.studentDiscussionReplyCount(post.replyCount),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (_isMine(post.authorId))
              TextButton.icon(
                key: const ValueKey('discussion-delete-post'),
                onPressed: state.deletingIds.contains(post.id)
                    ? null
                    : () => _confirmDelete(post.id, isPost: true),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.studentDiscussionDelete),
                style: TextButton.styleFrom(foregroundColor: cs.error),
              ),
          ],
        ),
        const Divider(height: 24),
        Text(
          l10n.studentDiscussionCommentsTitle(_countComments(detail.comments)),
          style: tt.titleMedium,
        ),
        const SizedBox(height: 8),
        if (detail.comments.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              l10n.studentDiscussionCommentsEmpty,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        for (final c in detail.comments) ...[
          _buildComment(context, state, c),
          for (final r in c.replies)
            Padding(
              padding: const EdgeInsets.only(left: 24),
              child: _buildComment(context, state, r),
            ),
        ],
      ],
    );
  }

  int _countComments(List<DiscussionComment> comments) =>
      comments.fold(0, (sum, c) => sum + 1 + c.replies.length);

  Widget _buildComment(
    BuildContext context,
    DiscussionDetailState state,
    DiscussionComment comment,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      key: ValueKey('discussion-comment-${comment.id}'),
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DiscussionAuthorLink(
            authorId: comment.authorId,
            authorName: comment.authorName,
            date: comment.createdAt,
          ),
          Text(discussionPlainText(comment.content)),
          Row(
            children: [
              _UpvoteButton(
                id: comment.id,
                voted: comment.hasUpvoted,
                count: comment.upvoteCount,
                busy: state.votingIds.contains(comment.id),
              ),
              if (_isMine(comment.authorId))
                IconButton(
                  tooltip: l10n.studentDiscussionDelete,
                  onPressed: state.deletingIds.contains(comment.id)
                      ? null
                      : () => _confirmDelete(comment.id, isPost: false),
                  icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildComposer(BuildContext context, DiscussionDetailState state) {
    final l10n = AppLocalizations.of(context)!;
    final submitting =
        state.commentStatus == DiscussionCommentStatus.submitting;
    final failure = state.commentStatus == DiscussionCommentStatus.failure
        ? state.commentFailure
        : null;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (failure != null)
              Text(
                '${l10n.studentDiscussionCommentFailed} '
                '${discussionFailureText(l10n, failure)}',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('discussion-comment-field'),
                    controller: _comment,
                    enabled: !submitting,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: l10n.studentDiscussionCommentHint,
                    ),
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _comment,
                  builder: (context, value, _) => IconButton(
                    tooltip: l10n.studentDiscussionCommentSend,
                    onPressed: submitting || value.text.trim().isEmpty
                        ? null
                        : () => context
                              .read<DiscussionDetailCubit>()
                              .addComment(value.text),
                    icon: submitting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Nút upvote; [busy] chặn bấm lặp trong lúc chờ server.
class _UpvoteButton extends StatelessWidget {
  const _UpvoteButton({
    required this.id,
    required this.voted,
    required this.count,
    required this.busy,
  });

  final String id;
  final bool voted;
  final int count;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return TextButton.icon(
      key: ValueKey('discussion-upvote-$id'),
      onPressed: busy
          ? null
          : () => context.read<DiscussionDetailCubit>().toggleUpvote(id),
      icon: Icon(
        voted ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined,
        size: 18,
        semanticLabel: voted
            ? l10n.studentDiscussionRemoveUpvote
            : l10n.studentDiscussionUpvote,
      ),
      label: Text('$count'),
      style: TextButton.styleFrom(
        foregroundColor: voted ? cs.primary : cs.onSurfaceVariant,
      ),
    );
  }
}
