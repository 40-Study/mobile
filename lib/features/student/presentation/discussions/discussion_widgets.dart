import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/features/student/presentation/public_profile/open_public_profile.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/utils/network_failure_text.dart';
import 'package:study/widgets/cached_avatar.dart';

final _blockTags = RegExp(
  r'<(script|style)[^>]*>[\s\S]*?</\1\s*>',
  caseSensitive: false,
);
final _lineBreakTags = RegExp(
  r'<\s*(br\s*/?|/p|/div|/li|/h[1-6])\s*>',
  caseSensitive: false,
);
final _anyTag = RegExp(r'<[^>]*>');
final _manyNewlines = RegExp(r'\n{3,}');

// HTML từ Tiptap web luôn mở bằng tag khối
final _htmlStart = RegExp(
  r'^<(p|div|ul|ol|li|h[1-6]|blockquote|pre|table|figure|hr|br)\b[^>]*>',
  caseSensitive: false,
);

/// Bài từ editor web là HTML, từ mobile/lesson Q&A là text thô.
/// Chỉ strip khi chắc là HTML; còn lại giữ nguyên văn (vd `List<String>`).
String discussionPlainText(String raw) {
  final trimmed = raw.trim();
  if (!_htmlStart.hasMatch(trimmed)) return trimmed;
  var text = trimmed
      .replaceAll(_blockTags, '')
      .replaceAll(_lineBreakTags, '\n')
      .replaceAll(_anyTag, '');
  // Decode entity phổ biến; `&amp;` cuối cùng để không decode 2 lần
  text = text
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&');
  return text.replaceAll(_manyNewlines, '\n\n').trim();
}

/// Map Failure → câu l10n; [lesson] để 403/404 nói về bài học.
String discussionFailureText(
  AppLocalizations l10n,
  Failure failure, {
  bool lesson = false,
}) => switch (failure) {
  NetworkFailure() => networkFailureText(l10n, failure),
  UnauthorizedFailure() => l10n.studentSessionExpired,
  ServerFailure(statusCode: 403) =>
    lesson
        ? l10n.studentDiscussionNotEnrolled
        : l10n.studentDiscussionForbidden,
  ServerFailure(statusCode: 404) =>
    lesson
        ? l10n.studentDiscussionLessonNotFound
        : l10n.studentDiscussionNotFound,
  _ => l10n.errorUnknown,
};

String discussionCategoryLabel(AppLocalizations l10n, String? category) =>
    switch (category) {
      'programming' => l10n.studentDiscussionCategoryProgramming,
      'design' => l10n.studentDiscussionCategoryDesign,
      'learning-tips' => l10n.studentDiscussionCategoryLearningTips,
      'project' => l10n.studentDiscussionCategoryProject,
      'qna' => l10n.studentDiscussionCategoryQna,
      _ => l10n.studentDiscussionCategoryGeneral,
    };

String? formatDiscussionDate(DateTime? value) => value == null
    ? null
    : DateFormat('HH:mm dd/MM/yyyy').format(value.toLocal());

/// Lỗi toàn màn + nút thử lại, cuộn được để kéo làm mới.
class DiscussionFailureView extends StatelessWidget {
  const DiscussionFailureView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => CommunityErrorView(
    message: message,
    retryLabel: AppLocalizations.of(context)!.tryAgainButton,
    onRetry: onRetry,
  );
}

/// Tên tác giả; bấm → hồ sơ công khai.
class DiscussionAuthorLink extends StatelessWidget {
  const DiscussionAuthorLink({
    super.key,
    required this.authorId,
    required this.authorName,
    this.date,
  });

  final String authorId;
  final String? authorName;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final name = authorName ?? l10n.studentDiscussionAuthorUnknown;
    final dateText = formatDiscussionDate(date);
    return Row(
      children: [
        Flexible(
          child: InkWell(
            onTap: authorId.isEmpty
                ? null
                : () => openPublicProfile(context, authorId),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.labelLarge?.copyWith(
                  color: authorId.isEmpty ? cs.onSurface : cs.primary,
                ),
              ),
            ),
          ),
        ),
        if (dateText != null) ...[
          const SizedBox(width: AppSpacing.sm),
          // Màn hẹp/chữ lớn: ngày co lại thay vì tràn
          Flexible(
            child: Text(
              dateText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        ],
      ],
    );
  }
}

/// Bài trong list diễn đàn/hỏi đáp, kiểu Threads: không khung,
/// avatar cột trái + đường nối khi có trả lời.
class DiscussionPostCard extends StatelessWidget {
  const DiscussionPostCard({
    super.key,
    required this.post,
    required this.onTap,
    this.showCategory = true,
  });

  final DiscussionPost post;
  final VoidCallback onTap;
  final bool showCategory;

  static const double _avatarRadius = AppIconSize.xxl / 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final content = discussionPlainText(post.content);
    final muted = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final upColor = post.hasUpvoted ? cs.primary : cs.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  _avatar(context, l10n),
                  if (post.replyCount > 0)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: VerticalDivider(
                          width: _avatarRadius * 2,
                          thickness: 2,
                          color: cs.outlineVariant,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DiscussionAuthorLink(
                      authorId: post.authorId,
                      authorName: post.authorName,
                      date: post.createdAt,
                    ),
                    if (showCategory)
                      Text(
                        discussionCategoryLabel(l10n, post.category),
                        style: muted,
                      ),
                    if (post.title.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        post.title,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (content.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        content,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        // `user_vote` từ token: hiện đúng trạng thái đã vote
                        Icon(
                          post.hasUpvoted
                              ? Icons.thumb_up_alt
                              : Icons.thumb_up_alt_outlined,
                          key: ValueKey('discussion-card-upvote-${post.id}'),
                          size: AppIconSize.md,
                          color: upColor,
                          semanticLabel: post.hasUpvoted
                              ? l10n.studentDiscussionYouUpvoted
                              : null,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '${post.upvoteCount}',
                          style: tt.bodySmall?.copyWith(color: upColor),
                        ),
                        if (post.hasDownvoted) ...[
                          const SizedBox(width: AppSpacing.md),
                          Icon(
                            Icons.thumb_down_alt,
                            key: ValueKey(
                              'discussion-card-downvote-${post.id}',
                            ),
                            size: AppIconSize.md,
                            color: cs.onSurfaceVariant,
                            semanticLabel: l10n.studentDiscussionYouDownvoted,
                          ),
                        ],
                        const SizedBox(width: AppSpacing.lg),
                        // Bình luận = mở chi tiết; số đặt cạnh icon
                        Semantics(
                          label: l10n.studentDiscussionReplyCount(
                            post.replyCount,
                          ),
                          excludeSemantics: true,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: AppIconSize.md,
                                color: cs.onSurfaceVariant,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                '${post.replyCount}',
                                key: ValueKey(
                                  'discussion-card-replies-${post.id}',
                                ),
                                style: muted,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatar(BuildContext context, AppLocalizations l10n) {
    final avatar = CachedAvatar(
      url: post.avatarUrl,
      name: post.authorName ?? l10n.studentDiscussionAuthorUnknown,
      radius: _avatarRadius,
    );
    if (post.authorId.isEmpty) return avatar;
    return Semantics(
      button: true,
      label: post.authorName,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => openPublicProfile(context, post.authorId),
        child: avatar,
      ),
    );
  }
}
