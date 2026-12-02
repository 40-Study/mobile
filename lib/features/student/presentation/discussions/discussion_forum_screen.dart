import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/presentation/discussions/discussion_compose_sheet.dart';
import 'package:study/features/student/presentation/discussions/discussion_post_list.dart';
import 'package:study/features/student/presentation/discussions/discussion_widgets.dart';
import 'package:study/features/student/presentation/discussions/open_discussions.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Diễn đàn `/discussions`: lọc category, phân trang, đăng bài.
/// Cần [DiscussionListCubit] (lessonId null) ở trên cây.
class DiscussionForumScreen extends StatelessWidget {
  const DiscussionForumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<DiscussionListCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentDiscussionForumTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDiscussionComposeSheet(context),
        icon: const Icon(Icons.edit_outlined),
        label: Text(l10n.studentDiscussionNewPost),
      ),
      body: DiscussionPostList(
        emptyText: l10n.studentDiscussionForumEmpty,
        header: BlocSelector<DiscussionListCubit, DiscussionListState, String?>(
          selector: (s) => s.category,
          // Chip chủ đề tách khỏi list nên luôn dính trên
          builder: (context, selected) => DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  for (final c in <String?>[null, ...discussionCategories])
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ChoiceChip(
                        label: Text(
                          c == null
                              ? l10n.studentDiscussionCategoryAll
                              : discussionCategoryLabel(l10n, c),
                        ),
                        selected: selected == c,
                        onSelected: (_) => cubit.selectCategory(c),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        onOpen: (post) async {
          await openDiscussion(context, post.slug);
          // Đồng bộ lại vote/comment/xoá sau khi quay về
          if (context.mounted) await cubit.refresh();
        },
      ),
    );
  }
}
