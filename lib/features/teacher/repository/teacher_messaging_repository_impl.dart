import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/course_discussions.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';

class TeacherMessagingRepositoryImpl implements TeacherMessagingRepository {
  TeacherMessagingRepositoryImpl(this._api);

  final TeacherApi _api;

  @override
  Future<ApiResult<TeacherMessagingPage>> conversations({int page = 1}) =>
      teacherGuard(() async {
        final raw = await _api.get(
          '/conversations',
          query: {
            'page': page,
            'limit': TeacherMessagingRepository.conversationPageSize,
          },
        );
        final items = teacherList(raw, keys: const ['conversations']);

        return TeacherMessagingPage(
          items,
          (teacherMap(raw)['total_count'] as num?)?.toInt() ?? items.length,
        );
      });

  @override
  Future<ApiResult<Map<String, dynamic>>> contacts({
    required String kind,
    String? classId,
  }) => teacherGuard(
    () async => teacherMap(
      await _api.get(
        '/teachers/me/contacts',
        query: {'kind': kind, 'class_id': ?classId},
      ),
    ),
  );

  @override
  Future<ApiResult<String>> directConversation(Object? userId) =>
      teacherGuard(() async {
        final raw = await _api.post(
          '/conversations/direct',
          data: {'user_id': userId},
        );

        return '${teacherMap(raw)['id']}';
      });

  @override
  Future<ApiResult<TeacherConversationPage>> conversation(
    String conversationId, {
    int page = 1,
  }) => teacherGuard(() async {
    final path = '/conversations/$conversationId';
    final detail = teacherMap(await _api.get(path));
    final raw = teacherMap(
      await _api.get(
        '$path/messages',
        query: {
          'page': page,
          'limit': TeacherMessagingRepository.messagePageSize,
        },
      ),
    );
    if (page == 1) await _api.post('$path/read');
    final messages = teacherList(raw, keys: const ['messages']);

    return TeacherConversationPage(
      messages,
      (raw['total_count'] as num?)?.toInt() ?? messages.length,
      blocked: detail['is_blocked'] == true,
    );
  });

  @override
  Future<ApiResult<void>> sendMessage(String conversationId, String text) =>
      teacherGuard(
        () => _api.post(
          '/conversations/$conversationId/messages',
          data: {'type': 'TEXT', 'content': text},
        ),
      );

  @override
  Future<ApiResult<TeacherDiscussionList>> discussions({
    String? lessonId,
    String? courseId,
    required bool unanswered,
    int page = 1,
  }) => teacherGuard(() async {
    if (courseId != null) {
      return TeacherDiscussionList(
        await teacherCourseDiscussions(_api, courseId),
        local: true,
      );
    }
    final path = lessonId == null
        ? '/discussions'
        : '/lessons/$lessonId/discussions';
    // Route theo bài học đọc `limit`, route chung đọc `page_size`
    final sizeKey = lessonId == null ? 'page_size' : 'limit';
    // BE không lọc "chưa trả lời" → tải hết rồi lọc + phân trang ở client
    if (unanswered) {
      return TeacherDiscussionList(
        await teacherAllDiscussionPosts(_api, path, sizeKey: sizeKey),
        local: true,
      );
    }
    final raw = await _api.get(
      path,
      query: {
        'page': page,
        sizeKey: TeacherMessagingRepository.discussionPageSize,
      },
    );

    return TeacherDiscussionList(
      teacherList(raw, keys: const ['posts']),
      local: false,
      total: (teacherMap(raw)['total'] as num?)?.toInt(),
    );
  });

  @override
  Future<ApiResult<Map<String, dynamic>>> discussion(String slug) =>
      teacherGuard(
        () async => teacherMap(await _api.get('/discussions/$slug')),
      );

  @override
  Future<ApiResult<void>> createDiscussion({
    required String title,
    required String content,
    String? lessonId,
  }) => teacherGuard(
    () => _api.post(
      '/discussions',
      data: {
        'title': title,
        'content': content,
        'category': 'qna',
        'lesson_id': ?lessonId,
      },
    ),
  );

  @override
  Future<ApiResult<void>> replyDiscussion(String slug, String content) =>
      teacherGuard(
        () => _api.post(
          '/discussions/$slug/comments',
          data: {'content': content},
        ),
      );
}
