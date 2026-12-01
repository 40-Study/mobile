import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_surface.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/empty_state.dart';

import 'content/article_preview.dart';

const _contentTypes = {
  'article': ('Bài đọc', Icons.article_outlined),
  'video': ('Video', Icons.play_circle_outline),
  'quiz': ('Bài kiểm tra', Icons.quiz_outlined),
  'exercise': ('Bài lập trình', Icons.code),
  'livestream': ('Buổi trực tuyến', Icons.videocam_outlined),
};

/// View-only: màn này không có request ghi.
class TeacherLessonContentsScreen extends StatefulWidget {
  const TeacherLessonContentsScreen({
    super.key,
    required this.api,
    required this.lessonId,
    required this.title,
  });
  final TeacherApi api;
  final String lessonId;
  final String title;
  @override
  State<TeacherLessonContentsScreen> createState() =>
      _TeacherLessonContentsScreenState();
}

class _TeacherLessonContentsScreenState
    extends State<TeacherLessonContentsScreen> {
  int _revision = 0;

  // Quiz có thể gắn thẳng vào bài, không có dòng lesson_contents
  Future<(List<Map<String, dynamic>>, Object?)> _load() async {
    final contents = teacherList(
      await widget.api.get('/lessons/${widget.lessonId}/contents/'),
      keys: const ['contents'],
    );
    try {
      final quizzes = teacherList(
        await widget.api.get('/lessons/${widget.lessonId}/quizzes'),
        keys: const ['quizzes'],
      );
      final linked = {for (final item in contents) item['quiz_id']};
      return (
        [
          ...contents,
          for (final quiz in quizzes)
            if (!linked.contains(quiz['id'])) {...quiz, 'type': 'quiz'},
        ],
        null,
      );
    } catch (error) {
      return (contents, error);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: TeacherAsyncView<(List<Map<String, dynamic>>, Object?)>(
      refreshToken: _revision,
      loading: const TeacherListPlaceholder(),
      load: _load,
      builder: (context, data) {
        final (items, quizError) = data;
        if (items.isEmpty && quizError == null) {
          return const EmptyState(
            style: EmptyStateStyle.fullPage,
            icon: Icons.menu_book_outlined,
            title: 'Bài học chưa có nội dung',
            message: 'Mở 40Study trên trình duyệt để thêm nội dung.',
          );
        }
        return ListView(
          padding: AppSpacing.paddingLg,
          children: [
            Text(
              'Xem trên ứng dụng · Chỉnh sửa trên web',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            AppSpacing.vGap12,
            if (quizError != null) ...[
              const Text('Chưa tải được bài kiểm tra gắn với bài học.'),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() => _revision++),
                  child: const Text('Thử lại'),
                ),
              ),
            ],
            if (items.isNotEmpty)
              TeacherSurface(
                padding: EdgeInsets.zero,
                showShadow: false,
                child: Column(
                  children: [
                    for (final (index, item) in items.indexed) ...[
                      if (index > 0) const Divider(height: 1),
                      _ContentRow(item: item),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _ContentRow extends StatelessWidget {
  const _ContentRow({required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final (label, icon) =
        _contentTypes[item['type']] ??
        ('Nội dung', Icons.insert_drive_file_outlined);
    final isArticle = item['type'] == 'article';
    final rawTitle = item['title']?.toString().trim() ?? '';
    final title = rawTitle.isEmpty ? label : rawTitle;
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(
        [
          label,
          if (item['is_mandatory'] == true) 'Bắt buộc',
          if (!isArticle) 'Xem trên web',
        ].join(' · '),
      ),
      trailing: isArticle ? const Icon(Icons.chevron_right_rounded) : null,
      onTap: !isArticle
          ? null
          : () => teacherPush<void>(
              context,
              Scaffold(
                appBar: AppBar(title: Text(title)),
                body: SingleChildScrollView(
                  padding: AppSpacing.paddingScreenAll,
                  child: TeacherArticlePreview(
                    body: '${item['article_body'] ?? ''}',
                  ),
                ),
              ),
            ),
    );
  }
}
