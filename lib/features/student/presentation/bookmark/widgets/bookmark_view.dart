import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_bloc.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_event.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_state.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_failure_message.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_list_parts.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'bookmark_empty_view.dart';
import 'bookmark_error_view.dart';
import 'bookmark_item.dart';

class BookmarkView extends StatelessWidget {
  const BookmarkView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.studentBookmarkTitle),
      ),
      body: BlocConsumer<BookmarkBloc, BookmarkState>(
        listenWhen: (prev, curr) =>
            curr is BookmarkSuccess && curr.failure != null,
        listener: (context, state) {
          final message = (state as BookmarkSuccess).failure;
          if (message == null) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(learningFailureMessage(context, message))),
            );
        },
        builder: (context, state) {
          return switch (state) {
            BookmarkInitial() ||
            BookmarkInProgress() => const SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: LearningRowsSkeleton(count: 6),
            ),
            BookmarkFailure(:final failure) => BookmarkErrorView(
              message: learningFailureMessage(context, failure),
              onRetry: () =>
                  context.read<BookmarkBloc>().add(const BookmarkStarted()),
            ),
            BookmarkSuccess(:final items) => RefreshIndicator(
              onRefresh: () async {
                context.read<BookmarkBloc>().add(const BookmarkStarted());
                await Future<void>.delayed(const Duration(milliseconds: 500));
              },
              child: items.isEmpty
                  ? const CustomScrollView(
                      physics: AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: BookmarkEmptyView(),
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(
                        top: AppSpacing.xs,
                        bottom: AppSpacing.xxl,
                      ),
                      // +1 cho dòng gợi ý vuốt cuối danh sách
                      itemCount: items.length + 1,
                      separatorBuilder: (_, index) => index < items.length - 1
                          ? const LearningRowDivider(indent: 80)
                          : const SizedBox.shrink(),
                      itemBuilder: (context, index) => index < items.length
                          ? BookmarkItem(item: items[index])
                          : const _SwipeHint(),
                    ),
            ),
          };
        },
      ),
    );
  }
}

class _SwipeHint extends StatelessWidget {
  const _SwipeHint();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: Text(
        AppLocalizations.of(context)!.studentBookmarkSwipeHint,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
