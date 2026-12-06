import 'package:study/core/error/result.dart';

/// Một trang danh sách (hội thoại/tin nhắn/thảo luận) + tổng BE báo.
class TeacherMessagingPage {
  const TeacherMessagingPage(this.items, this.total);
  final List<Map<String, dynamic>> items;
  final int total;
}

/// Một trang tin của hội thoại + trạng thái chặn (GET chi tiết).
class TeacherConversationPage {
  const TeacherConversationPage(
    this.messages,
    this.total, {
    required this.blocked,
  });

  /// Tin mới nhất trước (thứ tự BE).
  final List<Map<String, dynamic>> messages;
  final int total;
  final bool blocked;
}

/// Danh sách thảo luận. [local] = đã tải đủ (lọc "chưa trả lời" hoặc theo
/// khoá học) → màn tự lọc + cắt trang; ngược lại [total] là tổng của BE.
class TeacherDiscussionList {
  const TeacherDiscussionList(this.posts, {required this.local, this.total});
  final List<Map<String, dynamic>> posts;
  final bool local;
  final int? total;
}

/// Nhắn tin + thảo luận của giáo viên: hội thoại, danh bạ, hội thoại 1-1,
/// gửi tin; bài thảo luận (danh sách, chi tiết, đăng, trả lời).
abstract class TeacherMessagingRepository {
  static const conversationPageSize = 20;
  static const messagePageSize = 30;
  static const discussionPageSize = 20;

  /// GET /conversations theo trang.
  Future<ApiResult<TeacherMessagingPage>> conversations({int page = 1});

  /// GET /teachers/me/contacts ([kind] = all | student | parent); trả body
  /// (contacts + filters.classes).
  Future<ApiResult<Map<String, dynamic>>> contacts({
    required String kind,
    String? classId,
  });

  /// POST /conversations/direct; trả id cuộc trò chuyện.
  Future<ApiResult<String>> directConversation(Object? userId);

  /// Chi tiết + một trang tin; trang 1 thì đánh dấu đã đọc.
  Future<ApiResult<TeacherConversationPage>> conversation(
    String conversationId, {
    int page = 1,
  });

  /// POST /conversations/:id/messages (TEXT).
  Future<ApiResult<void>> sendMessage(String conversationId, String text);

  /// Thảo luận chung / theo bài học / theo khoá học (khoá: gộp mọi bài).
  /// [unanswered]: tải đủ rồi để màn lọc (BE chưa lọc "chưa trả lời").
  Future<ApiResult<TeacherDiscussionList>> discussions({
    String? lessonId,
    String? courseId,
    required bool unanswered,
    int page = 1,
  });

  /// GET /discussions/:slug.
  Future<ApiResult<Map<String, dynamic>>> discussion(String slug);

  /// POST /discussions (hỏi đáp, gắn bài học nếu có).
  Future<ApiResult<void>> createDiscussion({
    required String title,
    required String content,
    String? lessonId,
  });

  /// POST /discussions/:slug/comments.
  Future<ApiResult<void>> replyDiscussion(String slug, String content);
}
