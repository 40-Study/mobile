import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/presentation/discussions/discussion_compose_sheet.dart';
import 'package:study/features/student/presentation/discussions/discussion_post_list.dart';
import 'package:study/features/student/presentation/discussions/open_discussions.dart';
import 'package:study/l10n/app_localizations.dart';

/// Tab "Hỏi đáp" của bài học; cần [DiscussionListCubit] có lessonId.
class LessonQnaSection extends StatelessWidget {
  const LessonQnaSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<DiscussionListCubit>();
    return DiscussionPostList(
      lesson: true,
      emptyText: l10n.studentDiscussionLessonEmpty,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Align(
          alignment: Alignment.centerRight,
          child: FilledButton.tonalIcon(
            onPressed: () => showDiscussionComposeSheet(context, lesson: true),
            icon: const Icon(Icons.help_outline_rounded, size: 18),
            label: Text(l10n.studentDiscussionAskQuestion),
          ),
        ),
      ),
      onOpen: (post) async {
        await openDiscussion(context, post.slug);
        if (context.mounted) await cubit.refresh();
      },
    );
  }
}
