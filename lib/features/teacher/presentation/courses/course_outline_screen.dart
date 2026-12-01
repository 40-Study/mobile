import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/empty_state.dart';

import 'lesson_contents_screen.dart';
import 'widgets/course_lesson_row.dart';
import 'widgets/course_section_card.dart';

/// View-only: soạn giáo trình nằm trên web.
class TeacherCourseOutlineScreen extends StatefulWidget {
  const TeacherCourseOutlineScreen({
    super.key,
    required this.api,
    required this.courseId,
  });
  final TeacherApi api;
  final String courseId;
  @override
  State<TeacherCourseOutlineScreen> createState() =>
      _TeacherCourseOutlineScreenState();
}

class _TeacherCourseOutlineScreenState
    extends State<TeacherCourseOutlineScreen> {
  int _revision = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Giáo trình'),
      actions: [
        IconButton(
          tooltip: 'Tải lại',
          onPressed: () => setState(() => _revision++),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: TeacherAsyncView<dynamic>(
      refreshToken: _revision,
      loading: const TeacherListPlaceholder(),
      load: () => widget.api.get('/courses/${widget.courseId}/sections/'),
      builder: (context, raw) {
        final sections = teacherList(raw, keys: const ['sections']);
        if (sections.isEmpty) {
          return const EmptyState(
            style: EmptyStateStyle.fullPage,
            icon: Icons.auto_stories_outlined,
            title: 'Chưa có chương',
            message: 'Mở 40Study trên trình duyệt để soạn giáo trình.',
          );
        }
        final tt = Theme.of(context).textTheme;
        final lessonTotal = sections.fold<int>(
          0,
          (total, section) => total + teacherList(section['lessons']).length,
        );
        return ListView(
          padding: AppSpacing.paddingLg,
          children: [
            Text(
              '${sections.length} chương · $lessonTotal bài học',
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            AppSpacing.vGap4,
            Text('Xem trên ứng dụng · Chỉnh sửa trên web', style: tt.bodySmall),
            AppSpacing.vGap16,
            for (final (index, section) in sections.indexed)
              CourseSectionCard(
                section: section,
                index: index,
                lessonRows: [
                  for (final (lessonIndex, lesson)
                      in teacherList(section['lessons']).indexed)
                    CourseLessonRow(
                      lesson: lesson,
                      index: lessonIndex,
                      onOpen: () => teacherPush<void>(
                        context,
                        TeacherLessonContentsScreen(
                          api: widget.api,
                          lessonId: '${lesson['id']}',
                          title: '${lesson['title'] ?? 'Bài học'}',
                        ),
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    ),
  );
}
