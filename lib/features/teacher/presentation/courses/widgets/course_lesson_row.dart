import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/app_list_row.dart';

class CourseLessonRow extends StatelessWidget {
  const CourseLessonRow({
    super.key,
    required this.lesson,
    required this.index,
    required this.onOpen,
    this.controls,
  });
  final Map<String, dynamic> lesson;
  final int index;
  final VoidCallback onOpen;
  final Widget? controls;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final contents = teacherList(lesson['contents']);
    final type = contents.isEmpty ? null : contents.first['type'];
    return AppListRow(
      leading: Icon(switch (type) {
        'video' => Icons.play_circle_outline,
        'article' => Icons.article_outlined,
        'quiz' => Icons.fact_check_outlined,
        'exercise' => Icons.code,
        _ => Icons.play_lesson_outlined,
      }, size: 20),
      title: '${index + 1}. ${lesson['title']}',
      subtitle: lesson['duration_minutes'] != null
          ? l10n.teacherLessonMinutes('${lesson['duration_minutes']}')
          : l10n.teacherLessonOpenContent,
      trailing: controls,
      onTap: onOpen,
    );
  }
}
