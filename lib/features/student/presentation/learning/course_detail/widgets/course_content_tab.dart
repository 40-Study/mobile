import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/presentation/learning/widgets/course_detail/lesson_preview_item.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Tab Bài học: lộ trình theo chương (xong / đang học / khoá).
class CourseContentTab extends StatelessWidget {
  const CourseContentTab({
    super.key,
    required this.state,
    required this.onLessonTap,
  });

  final CourseDetailSuccess state;
  final void Function(LessonModel lesson) onLessonTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final allLessons = state.sections
        .expand((s) => s.lessons ?? <LessonModel>[])
        .toList();
    // Bài đang học = bài đầu tiên chưa hoàn thành
    final currentIndex = allLessons.indexWhere(
      (l) => l.progress?.status != 'completed',
    );
    final enrolled = state.accessStatus == CourseAccessStatus.enrolled;
    final allExpanded =
        state.sections.isNotEmpty &&
        state.sections.every((s) => state.expandedSections.contains(s.id));

    void toggleAll() {
      final bloc = context.read<CourseDetailBloc>();
      for (final section in state.sections) {
        final expanded = state.expandedSections.contains(section.id);
        if (expanded == allExpanded) {
          bloc.add(CourseDetailSectionToggled(section.id));
        }
      }
    }

    final children = <Widget>[
      Row(
        children: [
          Expanded(
            child: Text(
              l10n.studentCourseContentSummary(
                state.course?.totalLessons ?? allLessons.length,
                state.sections.length,
              ),
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          TextButton.icon(
            onPressed: state.sections.isEmpty ? null : toggleAll,
            icon: Icon(
              allExpanded
                  ? Icons.unfold_less_rounded
                  : Icons.unfold_more_rounded,
              size: 18,
            ),
            label: Text(
              allExpanded ? l10n.studentCourseCollapseAll : l10n.openAll,
            ),
          ),
        ],
      ),
    ];

    var globalIndex = 0;
    for (var s = 0; s < state.sections.length; s++) {
      final section = state.sections[s];
      final lessons = section.lessons ?? <LessonModel>[];
      final start = globalIndex;
      globalIndex += lessons.length;
      final expanded = state.expandedSections.contains(section.id);
      final done = lessons
          .where((l) => l.progress?.status == 'completed')
          .length;

      children.add(
        _SectionHeader(
          title: l10n.studentSectionTitle(s + 1, section.title),
          progress: '$done/${lessons.length}',
          expanded: expanded,
          onTap: () => context.read<CourseDetailBloc>().add(
            CourseDetailSectionToggled(section.id),
          ),
        ),
      );
      if (!expanded) continue;
      for (var i = 0; i < lessons.length; i++) {
        final lesson = lessons[i];
        final g = start + i;
        children.add(
          LessonPreviewItem(
            key: Key('lesson_preview_${lesson.id}'),
            index: i,
            lesson: lesson,
            // Khoá theo server (học tuần tự / chưa ghi danh)
            isLocked: lesson.locked,
            lockReason: lessonLockText(l10n, lesson),
            isTrial: !enrolled && lesson.isPreview,
            onLockedTap: () => onLessonTap(lesson),
            isCurrent: enrolled && g == currentIndex,
            isFirst: i == 0,
            isLast: i == lessons.length - 1,
            title: l10n.studentLessonIndexedTitle(i + 1, lesson.title),
            onTap: () => onLessonTap(lesson),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: children,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.progress,
    required this.expanded,
    required this.onTap,
  });

  final String title;
  final String progress;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      expanded: expanded,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.md,
              bottom: AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AppSpacing.hGap8,
                Text(
                  progress,
                  style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                Icon(
                  expanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  color: cs.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Câu lý do khoá theo `lock_reason`; null khi bài mở.
String? lessonLockText(AppLocalizations l10n, LessonModel lesson) {
  if (!lesson.locked) return null;
  return switch (lesson.lockReason) {
    'not_enrolled' => l10n.studentLessonLockNotEnrolled,
    'previous_incomplete' => l10n.studentLessonLockPrevious,
    _ => l10n.lessonLocked,
  };
}
