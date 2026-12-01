/// JSON theo đúng DTO backend (`discussionDTO.go`).
const postId = '11111111-1111-1111-1111-111111111111';
const commentId = '22222222-2222-2222-2222-222222222222';
const replyId = '33333333-3333-3333-3333-333333333333';
const authorId = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
const lessonId = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';

Map<String, dynamic> postJson({
  String id = postId,
  String slug = 'hoi-ve-state',
  String title = 'Hỏi về state',
  int upvotes = 2,
  int replies = 1,
  String? userVote,
}) => {
  'id': id,
  'slug': slug,
  'title': title,
  'content': '<p>Nội dung <b>đậm</b> &amp; rõ</p>',
  'category': 'qna',
  'author_id': authorId,
  'author_name': 'Nguyễn An',
  'created_at': '2026-11-20T08:30:00Z',
  'updated_at': '2026-11-20T08:30:00Z',
  'upvote_count': upvotes,
  'reply_count': replies,
  'user_vote': ?userVote,
  'lesson_id': lessonId,
};

Map<String, dynamic> commentJson({
  String id = commentId,
  String content = 'Trả lời đầu tiên',
  String author = 'other-user',
  List<Map<String, dynamic>> replies = const [],
  String? userVote,
}) => {
  'id': id,
  'content': content,
  'author_id': author,
  'author_name': 'Trần Bình',
  'created_at': '2026-11-21T09:00:00Z',
  'upvote_count': 0,
  'user_vote': ?userVote,
  'replies': replies,
};

Map<String, dynamic> detailJson({
  String? userVote,
  int upvotes = 2,
  List<Map<String, dynamic>>? comments,
}) => {
  ...postJson(userVote: userVote, upvotes: upvotes),
  'comments':
      comments ??
      [
        commentJson(
          replies: [commentJson(id: replyId, content: 'Reply')],
        ),
      ],
};

Map<String, dynamic> pageJson(
  List<Object?> posts, {
  int total = 1,
  int page = 1,
}) => {'posts': posts, 'total': total, 'page': page, 'page_size': 20};
