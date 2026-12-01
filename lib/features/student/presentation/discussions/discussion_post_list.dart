import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/presentation/discussions/discussion_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

/// List bài dùng chung cho diễn đàn và tab hỏi đáp (cần [DiscussionListCubit]).
class DiscussionPostList extends StatelessWidget {
  const DiscussionPostList({
    super.key,
    required this.emptyText,
    required this.onOpen,
    this.lesson = false,
    this.header,
  });

  final String emptyText;
  final ValueChanged<DiscussionPost> onOpen;

  /// Hỏi đáp theo bài: ẩn category, lỗi 403/404 nói về bài học.
  final bool lesson;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<DiscussionListCubit>();
    return BlocBuilder<DiscussionListCubit, DiscussionListState>(
      builder: (context, state) {
        final failure = state.failure;
        final Widget body;
        if (state.posts.isEmpty &&
            (state.status == DiscussionListStatus.loading ||
                state.status == DiscussionListStatus.initial)) {
          body = const Center(child: CircularProgressIndicator(strokeWidth: 2));
        } else if (state.posts.isEmpty && failure != null) {
          body = DiscussionFailureView(
            message: discussionFailureText(l10n, failure, lesson: lesson),
            onRetry: cubit.load,
          );
        } else if (state.posts.isEmpty) {
          body = ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            children: [
              Icon(
                Icons.forum_outlined,
                size: 40,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(emptyText, textAlign: TextAlign.center),
            ],
          );
        } else {
          body = _buildList(context, state);
        }
        return Column(
          children: [
            ?header,
            Expanded(
              child: RefreshIndicator(onRefresh: cubit.refresh, child: body),
            ),
          ],
        );
      },
    );
  }

  Widget _buildList(BuildContext context, DiscussionListState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<DiscussionListCubit>();
    final failure = state.failure;
    final loadMoreFailure = state.loadMoreFailure;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        // Làm mới lỗi nhưng còn data cũ
        if (failure != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '${l10n.studentDiscussionRefreshFailed} '
              '${discussionFailureText(l10n, failure, lesson: lesson)}',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        for (final post in state.posts)
          DiscussionPostCard(
            key: ValueKey('discussion-${post.id}'),
            post: post,
            showCategory: !lesson,
            onTap: () => onOpen(post),
          ),
        if (state.isLoadingMore)
          const Center(child: CircularProgressIndicator(strokeWidth: 2))
        else if (loadMoreFailure != null) ...[
          Text(
            '${l10n.studentDiscussionLoadMoreFailed} '
            '${discussionFailureText(l10n, loadMoreFailure, lesson: lesson)}',
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: cubit.loadMore,
            child: Text(l10n.tryAgainButton),
          ),
        ] else if (state.hasMore)
          TextButton(
            onPressed: cubit.loadMore,
            child: Text(l10n.studentDiscussionLoadMore),
          ),
      ],
    );
  }
}
