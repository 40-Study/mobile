import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/discussions/discussion_detail_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/presentation/discussions/discussion_widgets.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/features/student/presentation/report/report_sheet.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';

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
    final ok = await showCommunityConfirmSheet<bool>(
      context,
      title: isPost
          ? l10n.studentDiscussionDeletePostTitle
          : l10n.studentDiscussionDeleteCommentTitle,
      message: isPost
          ? l10n.studentDiscussionDeletePostMessage
          : l10n.studentDiscussionDeleteCommentMessage,
      cancelLabel: l10n.cancel,
      icon: Icons.delete_outline_rounded,
      destructive: true,
      confirmBuilder: (ctx) => FilledButton(
        style: communityConfirmStyle(ctx, destructive: true),
        onPressed: () => Navigator.pop(ctx, true),
        child: Text(l10n.studentDiscussionDelete),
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
      appBar: AppBar(
        title: Text(l10n.studentDiscussionDetailTitle),
        actions: [
          // Báo cáo bài của người khác
          BlocSelector<
            DiscussionDetailCubit,
            DiscussionDetailState,
            DiscussionPost?
          >(
            selector: (state) => state.detail?.post,
            builder: (context, post) =>
                post == null || post.id.isEmpty || _isMine(post.authorId)
                ? const SizedBox.shrink()
                : ReportMenuButton(
                    key: const Key('discussion-report'),
                    type: ReportTargetType.discussion,
                    id: post.id,
                  ),
          ),
        ],
      ),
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
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (failure != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: CommunityNoteLine(
                    icon: Icons.error_outline_rounded,
                    color: cs.error,
                    text:
                        '${l10n.studentDiscussionRefreshFailed} '
                        '${discussionFailureText(l10n, failure)}',
                  ),
                ),
              Text(
                discussionCategoryLabel(l10n, post.category).toUpperCase(),
                style: tt.labelSmall?.copyWith(color: cs.primary),
              ),
              if (post.title.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(post.title, style: tt.headlineSmall),
                ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  CachedAvatar(
                    url: post.avatarUrl,
                    name:
                        post.authorName ?? l10n.studentDiscussionAuthorUnknown,
                    radius: 14,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: DiscussionAuthorLink(
                      authorId: post.authorId,
                      authorName: post.authorName,
                      date: post.createdAt,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SelectableText(
                discussionPlainText(post.content),
                style: tt.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  _UpvoteButton(
                    id: post.id,
                    voted: post.hasUpvoted,
                    count: post.upvoteCount,
                    busy: state.votingIds.contains(post.id),
                    tonal: true,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.studentDiscussionReplyCount(post.replyCount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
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
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        const CommunityRowDivider(indent: AppSpacing.lg),
        CommunitySectionTitle(
          l10n.studentDiscussionCommentsTitle(_countComments(detail.comments)),
        ),
        if (detail.comments.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Text(
              l10n.studentDiscussionCommentsEmpty,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        for (final (c, depth) in flattenDiscussionComments(
          detail.comments,
        )) ...[
          if (depth == 0 && !identical(c, detail.comments.first))
            const CommunityRowDivider(indent: 56),
          // Trả lời lùi lề theo cấp, tối đa 2 nấc cho màn hẹp
          Padding(
            padding: EdgeInsets.only(
              left: (AppSpacing.xxl + 8) * math.min(depth, 2),
            ),
            child: _buildComment(context, state, c),
          ),
        ],
      ],
    );
  }

  int _countComments(List<DiscussionComment> comments) =>
      flattenDiscussionComments(comments).length;

  Widget _buildComment(
    BuildContext context,
    DiscussionDetailState state,
    DiscussionComment comment,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      key: ValueKey('discussion-comment-${comment.id}'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.sm,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CachedAvatar(
            url: comment.avatarUrl,
            name: comment.authorName ?? l10n.studentDiscussionAuthorUnknown,
            radius: 14,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DiscussionAuthorLink(
                  authorId: comment.authorId,
                  authorName: comment.authorName,
                  date: comment.createdAt,
                ),
                Text(
                  discussionPlainText(comment.content),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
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
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: cs.error,
                        ),
                      ),
                  ],
                ),
              ],
            ),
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
    final cs = Theme.of(context).colorScheme;
    // Ô viết bình luận cố định ở đáy kiểu chat
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (failure != null)
                Text(
                  '${l10n.studentDiscussionCommentFailed} '
                  '${discussionFailureText(l10n, failure)}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: cs.error),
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
                        filled: true,
                        fillColor: cs.surfaceContainerHigh,
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.borderXl,
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadius.borderXl,
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                      ),
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _comment,
                    builder: (context, value, _) => IconButton.filled(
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
    this.tonal = false,
  });

  final String id;
  final bool voted;
  final int count;
  final bool busy;

  /// Nút hữu ích của bài: nền nhạt.
  final bool tonal;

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
        backgroundColor: tonal
            ? cs.primaryContainer.withValues(alpha: 0.5)
            : null,
        minimumSize: const Size(48, 40),
      ),
    );
  }
}
