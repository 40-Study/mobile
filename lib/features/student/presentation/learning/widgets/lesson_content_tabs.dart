import 'package:flutter/material.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class LessonContentTabs extends StatelessWidget {
  const LessonContentTabs({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
  });

  final LessonContentTab selectedTab;
  final ValueChanged<LessonContentTab> onTabChanged;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      padding: AppSpacing.paddingXs,
      child: Row(
        children: LessonContentTab.values.map((tab) {
          final isSelected = tab == selectedTab;
          return Expanded(
            child: InkWell(
              onTap: () => onTabChanged(tab),
              borderRadius: BorderRadius.circular(AppRadius.xs),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? cs.surfaceContainerLowest
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  border: isSelected ? Border.all(color: cs.outline) : null,
                ),
                child: Text(
                  _tabLabel(AppLocalizations.of(context)!, tab),
                  textAlign: TextAlign.center,
                  style: tt.bodyMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? cs.primary : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _tabLabel(AppLocalizations l10n, LessonContentTab tab) {
    return switch (tab) {
      LessonContentTab.video => l10n.studentLessonContentTypeVideo,
      LessonContentTab.documents => l10n.studentLessonTabDocuments,
      LessonContentTab.quiz => l10n.studentLessonTabExercises,
      LessonContentTab.notes => l10n.studentLessonTabNotes,
    };
  }
}
