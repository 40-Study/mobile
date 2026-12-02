import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/presentation/discussions/discussion_widgets.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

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
          body = CommunityEmptyView(
            icon: Icons.forum_outlined,
            message: emptyText,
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
      // Chừa chỗ cho FAB "Tạo bài viết"
      padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: 88),
      children: [
        // Làm mới lỗi nhưng còn data cũ
        if (failure != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: CommunityNoteLine(
              icon: Icons.error_outline_rounded,
              color: Theme.of(context).colorScheme.error,
              text:
                  '${l10n.studentDiscussionRefreshFailed} '
                  '${discussionFailureText(l10n, failure, lesson: lesson)}',
            ),
          ),
        for (final (i, post) in state.posts.indexed) ...[
          if (i > 0) const CommunityRowDivider(),
          DiscussionPostCard(
            key: ValueKey('discussion-${post.id}'),
            post: post,
            showCategory: !lesson,
            onTap: () => onOpen(post),
          ),
        ],
        if (state.isLoadingMore)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          )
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
