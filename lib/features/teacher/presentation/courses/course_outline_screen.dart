import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_surface.dart';
import 'package:study/theme/theme.dart';

import 'lesson_contents_screen.dart';
import 'widgets/course_section_card.dart';
import 'widgets/course_lesson_row.dart';

/// Read-only outline screen for mobile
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
  String get _path => '/courses/${widget.courseId}/sections/';

  Future<void> _openLesson(Map<String, dynamic> lesson) async {
    await Navigator.push<dynamic>(
      context,
      teacherRoute(
        context,
        builder: (_) => TeacherLessonContentsScreen(
          api: widget.api,
          courseId: widget.courseId,
          lessonId: '${lesson['id']}',
          title: '${lesson['title']}',
          writable: false,
        ),
      ),
    );
    if (mounted) setState(() => _revision++);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
    appBar: AppBar(
      title: Text(context.l10n.teacherCourseOutline),
      actions: [
        IconButton(
          tooltip: context.l10n.reload,
          onPressed: () => setState(() => _revision++),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: TeacherAsyncView<dynamic>(
      key: ValueKey(_revision),
      load: () => widget.api.get(_path),
      builder: (context, raw) {
        final sections = teacherList(raw, keys: const ['sections']);
        final cs = Theme.of(context).colorScheme;
        final tt = Theme.of(context).textTheme;
        return ListView(
          padding: AppSpacing.paddingScreenAll,
          children: [
            // Read-only banner
            TeacherSurface(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lock_outline, color: cs.primary),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.teacherOutlineReadOnlyTitle,
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        AppSpacing.vGap4,
                        Text(
                          'Chỉnh sửa nội dung trên web.',
                          style: tt.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.vGap24,
            if (sections.isNotEmpty) ...[
              Text(
                context.l10n.teacherOutlineSummary(
                  sections.length,
                  sections.fold<int>(
                    0,
                    (total, section) =>
                        total + teacherList(section['lessons']).length,
                  ),
                ),
                style: tt.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              AppSpacing.vGap8,
              Text(
                context.l10n.teacherOutlineHintReadOnly,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              AppSpacing.vGap24,
            ],
            if (sections.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Chưa có chương. Tạo giáo trình trên web.'),
              ),
            for (var index = 0; index < sections.length; index++)
              Builder(
                builder: (context) {
                  final section = sections[index];
                  final lessons = teacherList(section['lessons']);
                  return CourseSectionCard(
                    section: section,
                    index: index,
                    lessonRows: [
                      for (
                        var lessonIndex = 0;
                        lessonIndex < lessons.length;
                        lessonIndex++
                      )
                        CourseLessonRow(
                          lesson: lessons[lessonIndex],
                          index: lessonIndex,
                          onOpen: () => _openLesson(lessons[lessonIndex]),
                        ),
                    ],
                  );
                },
              ),
          ],
        );
      },
    ),
  );
}
