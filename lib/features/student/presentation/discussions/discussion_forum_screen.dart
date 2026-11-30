import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/presentation/discussions/discussion_compose_sheet.dart';
import 'package:study/features/student/presentation/discussions/discussion_post_list.dart';
import 'package:study/features/student/presentation/discussions/discussion_widgets.dart';
import 'package:study/features/student/presentation/discussions/open_discussions.dart';
import 'package:study/l10n/app_localizations.dart';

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
          builder: (context, selected) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                for (final c in <String?>[null, ...discussionCategories])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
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
        onOpen: (post) async {
          await openDiscussion(context, post.slug);
          // Đồng bộ lại vote/comment/xoá sau khi quay về
          if (context.mounted) await cubit.refresh();
        },
      ),
    );
  }
}
