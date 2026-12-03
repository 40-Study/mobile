import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/presentation/discussions/discussion_compose_sheet.dart';
import 'package:study/features/student/presentation/discussions/discussion_post_list.dart';
import 'package:study/features/student/presentation/discussions/discussion_widgets.dart';
import 'package:study/features/student/presentation/discussions/open_discussions.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Diễn đàn `/discussions`: lọc category, phân trang, đăng bài.
/// Cần [DiscussionListCubit] (lessonId null) ở trên cây.
class DiscussionForumScreen extends StatelessWidget {
  const DiscussionForumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<DiscussionListCubit>();
    final auth = context.read<AuthBloc?>()?.state;
    final viewer = auth is AuthAuthenticated ? auth.user : null;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentDiscussionForumTitle)),
      body: DiscussionPostList(
        emptyText: l10n.studentDiscussionForumEmpty,
        header: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ComposePrompt(
              avatarUrl: viewer?.avatarUrl,
              name: viewer?.fullName ?? viewer?.username,
              onCompose: () => showDiscussionComposeSheet(context),
            ),
            BlocSelector<DiscussionListCubit, DiscussionListState, String?>(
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
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.sm,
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
          ],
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

/// Dòng "tạo bài" kiểu Threads; chạm cả dòng hoặc nút đều mở sheet soạn bài.
class _ComposePrompt extends StatelessWidget {
  const _ComposePrompt({
    required this.avatarUrl,
    required this.name,
    required this.onCompose,
  });

  final String? avatarUrl;
  final String? name;
  final VoidCallback onCompose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onCompose,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            CachedAvatar(
              url: avatarUrl,
              name: name,
              radius: AppIconSize.xxl / 2,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                l10n.studentDiscussionNewPost,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            OutlinedButton(
              key: const ValueKey('discussion-compose-button'),
              onPressed: onCompose,
              style: OutlinedButton.styleFrom(
                shape: const StadiumBorder(),
                visualDensity: VisualDensity.compact,
              ),
              child: Text(l10n.studentDiscussionSubmit),
            ),
          ],
        ),
      ),
    );
  }
}
