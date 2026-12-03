import 'package:flutter/material.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class CourseSectionCard extends StatelessWidget {
  const CourseSectionCard({
    super.key,
    required this.section,
    required this.index,
    required this.lessonCount,
    required this.lessonRows,
    required this.writable,
    required this.busy,
    required this.onAddLesson,
    this.controls,
  });
  final Map<String, dynamic> section;
  final int index;
  final int lessonCount;
  final List<Widget> lessonRows;
  final bool writable;
  final bool busy;
  final VoidCallback onAddLesson;
  final Widget? controls;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        const Divider(height: 1),
        ExpansionTile(
          key: ValueKey(section['id']),
          initiallyExpanded: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: writable
              ? ReorderableDragStartListener(
                  index: index,
                  enabled: !busy,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(Icons.drag_indicator),
                  ),
                )
              : null,
          title: Text('${index + 1}. ${section['title']}'),
          subtitle: Text(l10n.teacherCourseLessonCount(lessonCount)),
          trailing: controls,
          children: [
            ...teacherDivided(context, lessonRows),
            if (writable)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: busy ? null : onAddLesson,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.teacherOutlineAddLessonToSection),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
