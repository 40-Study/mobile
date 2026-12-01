import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/theme/theme.dart';

class CourseLessonRow extends StatelessWidget {
  const CourseLessonRow({
    super.key,
    required this.lesson,
    required this.index,
    required this.onOpen,
  });
  final Map<String, dynamic> lesson;
  final int index;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final facts = [
      if (lesson['duration_minutes'] case final num minutes when minutes > 0)
        context.l10n.teacherLessonMinutes('$minutes'),
      if (lesson['is_preview'] == true) 'Học thử',
    ].join(' · ');
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      leading: Icon(
        Icons.play_lesson_outlined,
        color: theme.colorScheme.primary,
      ),
      title: Text(
        '${index + 1}. ${lesson['title'] ?? 'Bài học'}',
        style: theme.textTheme.bodyLarge,
      ),
      subtitle: facts.isEmpty
          ? null
          : Text(
              facts,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
      trailing: Icon(Icons.chevron_right_rounded, color: muted),
      onTap: onOpen,
    );
  }
}
