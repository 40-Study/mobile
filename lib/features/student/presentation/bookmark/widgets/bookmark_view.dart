import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_bloc.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_event.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_state.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_failure_message.dart';
import 'package:study/theme/theme.dart';
import 'package:study/l10n/app_localizations.dart';

import 'bookmark_empty_view.dart';
import 'bookmark_error_view.dart';
import 'bookmark_item.dart';

class BookmarkView extends StatelessWidget {
  const BookmarkView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.studentBookmarkTitle),
        centerTitle: false,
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
            BookmarkInitial() || BookmarkInProgress() => const Center(
              child: CircularProgressIndicator(strokeWidth: 2.5),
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
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        AppSpacing.sm,
                        AppSpacing.screenPadding,
                        32,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: BookmarkItem(item: items[index]),
                      ),
                    ),
            ),
          };
        },
      ),
    );
  }
}
