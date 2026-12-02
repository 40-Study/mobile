import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/app_list_row.dart';

class CourseOutlineAction extends StatelessWidget {
  const CourseOutlineAction({
    super.key,
    required this.writable,
    required this.onOpen,
    this.api,
    this.courseId,
  });
  final bool writable;
  final VoidCallback onOpen;
  final TeacherApi? api;
  final String? courseId;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final action = AppListRow(
      title: l10n.teacherCourseOutline,
      subtitle: writable ? null : l10n.teacherCourseOutlineReadOnly,
      onTap: onOpen,
    );
    if (api == null || courseId == null) return action;
    return Column(
      children: [
        action,
        TeacherAsyncView<dynamic>(
          load: () => api!.get('/courses/$courseId/sections/'),
          builder: (context, raw) {
            final sections = teacherList(raw, keys: const ['sections']);
            return TeacherSection(
              children: [
                if (sections.isEmpty) Text(l10n.teacherOutlineEmpty),
                if (sections.isNotEmpty)
                  Text(
                    l10n.teacherOutlineSummary(
                      sections.length,
                      sections.fold<int>(
                        0,
                        (n, s) => n + teacherList(s['lessons']).length,
                      ),
                    ),
                  ),
                for (final section in sections)
                  AppListRow(
                    title: '${section['title'] ?? ''}',
                    subtitle: l10n.teacherCourseLessonCount(
                      teacherList(section['lessons']).length,
                    ),
                    onTap: onOpen,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
