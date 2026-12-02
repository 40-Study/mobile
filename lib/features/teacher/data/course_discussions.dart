import 'teacher_api.dart';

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
      var page = 1;
      var loaded = 0;
      while (true) {
        final raw = await api.get(
          '/lessons/${lesson['id']}/discussions',
          query: {'page': page, 'limit': 100},
        );
        final items = teacherList(raw, keys: const ['posts']);
        for (final post in items) {
          posts['${post['id'] ?? post['slug']}'] = {
            ...post,
            'lesson_title': lesson['title'],
          };
        }
        loaded += items.length;
        final total = int.tryParse('${teacherMap(raw)['total']}');
        if (items.isEmpty ||
            (total != null ? loaded >= total : items.length < 100)) {
          break;
        }
        page++;
      }
    }
  }
  return posts.values.toList()
    ..sort((a, b) => '${b['created_at']}'.compareTo('${a['created_at']}'));
}
