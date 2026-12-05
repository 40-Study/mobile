import 'package:equatable/equatable.dart';

/// Category backend nhận khi tạo bài (`CreateForumPostDTO` oneof).
const discussionCategories = [
  'programming',
  'design',
  'learning-tips',
  'project',
  'qna',
];

/// Category gửi kèm câu hỏi theo bài học (giống web lesson-qna).
const discussionLessonCategory = 'qna';

/// Giới hạn title theo validate backend (`min=3,max=255`, đếm rune).
const discussionTitleMinLength = 3;
const discussionTitleMaxLength = 255;

/// `user_vote` backend: `upvote` | `downvote` (vắng khi chưa vote).
const discussionUpvote = 'upvote';
const discussionDownvote = 'downvote';

/// Tác giả ẩn danh: backend trả UUID rỗng → coi như không có id (không mở hồ sơ).
const _anonymousAuthorId = '00000000-0000-0000-0000-000000000000';

String _authorId(Object? raw) {
  final id = _text(raw);
  return id == null || id == _anonymousAuthorId ? '' : id;
}

int _toInt(Object? raw) => switch (raw) {
  num v => v.toInt(),
  String v => int.tryParse(v) ?? 0,
  _ => 0,
};

String? _text(Object? raw) {
  if (raw is! String) return null;
  final value = raw.trim();
  return value.isEmpty ? null : value;
}

DateTime? _date(Object? raw) =>
    raw is String ? DateTime.tryParse(raw)?.toLocal() : null;

/// Một bài viết/câu hỏi (`ForumPostResponseDTO`).
class DiscussionPost extends Equatable {
  const DiscussionPost({
    required this.id,
    required this.slug,
    required this.title,
    required this.content,
    this.category,
    this.authorId = '',
    this.authorName,
    this.avatarUrl,
    this.createdAt,
    this.upvoteCount = 0,
    this.replyCount = 0,
    this.userVote,
    this.lessonId,
  });

  final String id;
  final String slug;
  final String title;
  final String content;
  final String? category;
  final String authorId;
  final String? authorName;
  final String? avatarUrl;
  final DateTime? createdAt;
  final int upvoteCount;
  final int replyCount;
  final String? userVote;
  final String? lessonId;

  bool get hasUpvoted => userVote == discussionUpvote;

  bool get hasDownvoted => userVote == discussionDownvote;

  /// Thiếu id/slug thì không mở/vote được → bỏ item.
  static DiscussionPost? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final slug = _text(raw['slug']);
    if (id == null || slug == null) return null;
    return DiscussionPost(
      id: id,
      slug: slug,
      title: _text(raw['title']) ?? '',
      content: raw['content'] is String ? raw['content'] as String : '',
      category: _text(raw['category']),
      authorId: _authorId(raw['author_id']),
      authorName: _text(raw['author_name']),
      avatarUrl: _text(raw['avatar_url']),
      createdAt: _date(raw['created_at']),
      upvoteCount: _toInt(raw['upvote_count']),
      replyCount: _toInt(raw['reply_count']),
      userVote: _text(raw['user_vote']),
      lessonId: _text(raw['lesson_id']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    slug,
    title,
    content,
    category,
    authorId,
    authorName,
    avatarUrl,
    createdAt,
    upvoteCount,
    replyCount,
    userVote,
    lessonId,
  ];
}

/// Bình luận (`ForumCommentResponseDTO`), replies lồng nhiều cấp theo `parent_id`.
class DiscussionComment extends Equatable {
  const DiscussionComment({
    required this.id,
    required this.content,
    this.authorId = '',
    this.authorName,
    this.avatarUrl,
    this.createdAt,
    this.upvoteCount = 0,
    this.userVote,
    this.replies = const [],
  });

  final String id;
  final String content;
  final String authorId;
  final String? authorName;
  final String? avatarUrl;
  final DateTime? createdAt;
  final int upvoteCount;
  final String? userVote;
  final List<DiscussionComment> replies;

  bool get hasUpvoted => userVote == discussionUpvote;

  static DiscussionComment? tryParse(Object? raw, [int depth = 0]) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    if (id == null) return null;
    return DiscussionComment(
      id: id,
      content: raw['content'] is String ? raw['content'] as String : '',
      authorId: _authorId(raw['author_id']),
      authorName: _text(raw['author_name']),
      avatarUrl: _text(raw['avatar_url']),
      createdAt: _date(raw['created_at']),
      upvoteCount: _toInt(raw['upvote_count']),
      userVote: _text(raw['user_vote']),
      replies: parseDiscussionComments(raw['replies'], depth + 1),
    );
  }

  @override
  List<Object?> get props => [
    id,
    content,
    authorId,
    authorName,
    avatarUrl,
    createdAt,
    upvoteCount,
    userVote,
    replies,
  ];
}

/// Max reply depth (độ sâu tối đa), khớp giới hạn dựng cây của backend.
const discussionMaxReplyDepth = 10;

/// Bỏ comment lỗi format thay vì hỏng cả list.
List<DiscussionComment> parseDiscussionComments(Object? raw, [int depth = 0]) {
  if (raw is! List || depth > discussionMaxReplyDepth) return const [];
  return List.unmodifiable(
    raw
        .map((e) => DiscussionComment.tryParse(e, depth))
        .whereType<DiscussionComment>(),
  );
}

/// Duyệt cây bình luận theo thứ tự hiển thị (cha trước con), kèm độ sâu.
Iterable<(DiscussionComment, int)> flattenDiscussionComments(
  List<DiscussionComment> comments, [
  int depth = 0,
]) sync* {
  for (final c in comments) {
    yield (c, depth);
    yield* flattenDiscussionComments(c.replies, depth + 1);
  }
}

/// Chi tiết bài (`ForumPostDetailResponseDTO`); comment không phân trang.
class DiscussionDetail extends Equatable {
  const DiscussionDetail({required this.post, this.comments = const []});

  final DiscussionPost post;
  final List<DiscussionComment> comments;

  static DiscussionDetail? tryParse(Object? raw) {
    final post = DiscussionPost.tryParse(raw);
    if (post == null || raw is! Map) return null;
    return DiscussionDetail(
      post: post,
      comments: parseDiscussionComments(raw['comments']),
    );
  }

  @override
  List<Object?> get props => [post, comments];
}

/// Một trang list (`ForumPostListResponseDTO`).
class DiscussionPage extends Equatable {
  const DiscussionPage({
    required this.posts,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<DiscussionPost> posts;
  final int total;
  final int page;
  final int pageSize;

  static DiscussionPage? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final rawPosts = raw['posts'];
    // `posts` null khi rỗng (Go nil slice) → coi là list rỗng
    if (rawPosts != null && rawPosts is! List) return null;
    final posts = rawPosts is List
        ? rawPosts.map(DiscussionPost.tryParse).whereType<DiscussionPost>()
        : const <DiscussionPost>[];
    return DiscussionPage(
      posts: List.unmodifiable(posts),
      total: _toInt(raw['total']),
      page: _toInt(raw['page']),
      pageSize: _toInt(raw['page_size']),
    );
  }

  @override
  List<Object?> get props => [posts, total, page, pageSize];
}
