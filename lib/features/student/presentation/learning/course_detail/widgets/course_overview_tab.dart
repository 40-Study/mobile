import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/presentation/learning/widgets/course_detail/course_detail_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'course_content_tab.dart';

class CourseOverviewTab extends StatelessWidget {
  const CourseOverviewTab({
    super.key,
    required this.state,
    required this.onViewAllContent,
    required this.onLessonTap,
    this.showStats = true,
  });

  final CourseDetailSuccess state;
  final VoidCallback onViewAllContent;
  final void Function(LessonModel lesson) onLessonTap;

  /// Ẩn dải số liệu khi đầu màn đã hiện (chưa đăng ký)
  final bool showStats;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final course = state.course;
    final l10n = AppLocalizations.of(context)!;
    final allLessons = state.sections
        .expand((s) => s.lessons ?? <LessonModel>[])
        .toList();
    final preview = allLessons.take(5).toList();
    final titleStyle = tt.titleMedium?.copyWith(fontWeight: FontWeight.w800);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: [
        Text(l10n.studentCourseIntroTitle, style: titleStyle),
        AppSpacing.vGap8,
        Text(
          course?.description ??
              course?.shortDescription ??
              l10n.studentCourseIntroFallback,
          style: tt.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        if (showStats) ...[AppSpacing.vGap24, CourseStatStrip(course: course)],
        if (course?.objectives != null && course!.objectives!.isNotEmpty) ...[
          AppSpacing.vGap24,
          Text(l10n.studentCourseObjectivesTitle, style: titleStyle),
          AppSpacing.vGap4,
          for (final obj in course.objectives!) ObjectiveItem(text: obj),
        ],
        AppSpacing.vGap24,
        Row(
          children: [
            Expanded(
              child: Text(l10n.studentCourseContentTitle, style: titleStyle),
            ),
            TextButton(onPressed: onViewAllContent, child: Text(l10n.viewAll)),
          ],
        ),
        Text(
          l10n.studentLessonCount(course?.totalLessons ?? 0),
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        AppSpacing.vGap8,
        for (var index = 0; index < preview.length; index++)
          LessonPreviewItem(
            key: Key('lesson_preview_${preview[index].id}'),
            index: index,
            lesson: preview[index],
            isFirst: index == 0,
            isLast: index == preview.length - 1,
            isLocked: preview[index].locked,
            lockReason: lessonLockText(l10n, preview[index]),
            isTrial:
                state.accessStatus != CourseAccessStatus.enrolled &&
                preview[index].isPreview,
            onLockedTap: () => onLessonTap(preview[index]),
            onTap: () => onLessonTap(preview[index]),
          ),
      ],
    );
  }
}

/// Dải 4 số liệu khoá học: bài học, thời lượng, cấp độ, chứng chỉ.
class CourseStatStrip extends StatelessWidget {
  const CourseStatStrip({super.key, required this.course});

  final CourseModel? course;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppStatStrip(
      stats: [
        AppStat(
          value: '${course?.totalLessons ?? 0}',
          label: l10n.studentCourseStatLessons,
        ),
        AppStat(
          value: _formatDuration(course?.totalDurationMins ?? 0),
          label: l10n.duration,
        ),
        AppStat(
          value: course?.level ?? l10n.basic,
          label: l10n.studentCourseStatLevel,
        ),
        AppStat(
          value: l10n.studentCourseStatCertificateYes,
          label: l10n.certificate,
        ),
      ],
    );
  }

  static String _formatDuration(int mins) {
    if (mins >= 60) {
      final h = mins ~/ 60;
      final m = mins % 60;
      return m > 0 ? '${h}h ${m}m' : '${h}h';
    }
    return '${mins}m';
  }
}
