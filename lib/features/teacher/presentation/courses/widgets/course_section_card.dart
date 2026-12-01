import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_surface.dart';
import 'package:study/theme/theme.dart';

class CourseSectionCard extends StatelessWidget {
  const CourseSectionCard({
    super.key,
    required this.section,
    required this.index,
    required this.lessonRows,
  });
  final Map<String, dynamic> section;
  final int index;
  final List<Widget> lessonRows;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TeacherSurface(
        padding: EdgeInsets.zero,
        showShadow: false,
        child: ExpansionTile(
          key: PageStorageKey('course-section-${section['id']}'),
          initiallyExpanded: true,
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            '${index + 1}. ${section['title'] ?? 'Chương'}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            context.l10n.lessonCount(lessonRows.length),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          children: [const Divider(height: 1), ...lessonRows],
        ),
      ),
    );
  }
}
