import 'teacher_api.dart';

// BE kẹp page size tối đa 50 (lớn hơn bị đưa về 10)
const _discussionPageSize = 50;
// Chặn vòng lặp vô hạn khi BE trả total sai
const _maxDiscussionPages = 100;

/// Tải mọi trang thảo luận của [path]; route bài học đọc `limit`, route chung
/// đọc `page_size`. Dùng khi lọc toàn bộ (BE chưa lọc "chưa trả lời").
Future<List<Map<String, dynamic>>> teacherAllDiscussionPosts(
  TeacherApi api,
  String path, {
  String sizeKey = 'page_size',
}) async {
  final posts = <Map<String, dynamic>>[];
  for (var page = 1; page <= _maxDiscussionPages; page++) {
    final raw = await api.get(
      path,
      query: {'page': page, sizeKey: _discussionPageSize},
    );
    final items = teacherList(raw, keys: const ['posts']);
    posts.addAll(items);
    final total = int.tryParse('${teacherMap(raw)['total']}');
    if (items.isEmpty ||
        (total != null
            ? posts.length >= total
            : items.length < _discussionPageSize)) {
      break;
    }
  }
  return posts;
}

// Scope theo lesson vì BE chưa có route thảo luận theo course.
Future<List<Map<String, dynamic>>> teacherCourseDiscussions(
  TeacherApi api,
  String courseId,
) async {
  final sections = teacherList(
    await api.get('/courses/$courseId/sections/'),
    keys: const ['sections'],
  );
  final posts = <String, Map<String, dynamic>>{};
  for (final section in sections) {
    for (final lesson in teacherList(section['lessons'])) {
      final items = await teacherAllDiscussionPosts(
        api,
        '/lessons/${lesson['id']}/discussions',
        sizeKey: 'limit',
      );
      for (final post in items) {
        posts['${post['id'] ?? post['slug']}'] = {
          ...post,
          'lesson_title': lesson['title'],
        };
      }
    }
  }
  return posts.values.toList()
    ..sort((a, b) => '${b['created_at']}'.compareTo('${a['created_at']}'));
}
