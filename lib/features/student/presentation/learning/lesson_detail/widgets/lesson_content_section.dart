import 'package:flutter/material.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/presentation/learning/widgets/lesson_detail/lesson_content_item.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Content tab: tiến độ thật, mô tả bài và danh sách content
class LessonContentSection extends StatelessWidget {
  const LessonContentSection({
    super.key,
    required this.state,
    required this.sectionNumber,
    required this.lessonInSection,
  });

  final LessonSuccess state;
  final int sectionNumber;
  final int lessonInSection;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final lesson = state.lesson;
    final contents = lesson.contents ?? [];
    final totalSeconds = contents.fold<int>(0, (sum, c) => sum + c.duration);
    final isDone = state.isCompleted;
    // progressPercentage thang 0-100; 0 / null = chưa có dữ liệu → không hiện %
    final rawPct = lesson.progress?.progressPercentage ?? 0;
    // Server đã xác nhận hoàn thành → 100%, không giữ % cũ lúc mở bài
    final progressVal = isDone
        ? 1.0
        : rawPct > 0
        ? (rawPct.clamp(0, 100) / 100).toDouble()
        : null;
    final description = lesson.description?.trim() ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header Tiến trình bài học
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: isLight ? Colors.white : cs.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.6),
                width: 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: cs.shadow.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        l10n.studentLessonContentSectionLessonBadge(
                          sectionNumber,
                          lessonInSection,
                        ),
                        style: TextStyle(
                          color: cs.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDone
                            ? const Color(0xFF059669).withValues(alpha: 0.1)
                            : cs.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isDone
                                ? Icons.check_circle_rounded
                                : Icons.play_circle_fill_rounded,
                            size: 13,
                            color: isDone
                                ? const Color(0xFF059669)
                                : cs.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isDone
                                ? l10n.studentLessonContentStatusCompleted
                                : l10n.studentLessonContentStatusInProgress,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDone
                                  ? const Color(0xFF059669)
                                  : cs.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                AppSpacing.vGap12,
                Text(
                  lesson.title,
                  style: tt.titleSmall?.copyWith(
                    color: cs.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (totalSeconds > 0) ...[
                  AppSpacing.vGap8,
                  Text(
                    l10n.studentLessonContentTotalDuration(
                      formatContentDuration(totalSeconds),
                    ),
                    style: tt.bodySmall?.copyWith(color: cs.slate500),
                  ),
                ],
                if (progressVal != null) ...[
                  AppSpacing.vGap8,
                  Text(
                    l10n.studentLessonContentProgressLabel(
                      (progressVal * 100).round(),
                    ),
                    style: tt.bodySmall?.copyWith(color: cs.slate500),
                  ),
                  AppSpacing.vGap8,
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    child: LinearProgressIndicator(
                      value: progressVal,
                      minHeight: 7,
                      backgroundColor: cs.outlineVariant.withValues(alpha: 0.3),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDone ? const Color(0xFF059669) : cs.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Mô tả bài từ API; không có thì ẩn khối
          if (description.isNotEmpty) ...[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md + 2),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: cs.primary.withValues(alpha: 0.2),
                  width: 0.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: cs.primary,
                        size: 18,
                      ),
                      AppSpacing.hGap8,
                      Expanded(
                        child: Text(
                          l10n.studentLessonContentDescriptionTitle,
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.slate900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vGap8,
                  SelectableText(
                    description,
                    style: tt.bodyMedium?.copyWith(
                      color: cs.slate700,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
          AppSpacing.vGap24,

          // Danh sách content của bài
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.studentLessonContentOutlineTitle,
                style: tt.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.slate900,
                ),
              ),
              Text(
                l10n.studentLessonContentPartCount(contents.length),
                style: tt.bodySmall?.copyWith(color: cs.slate500),
              ),
            ],
          ),
          AppSpacing.vGap12,
          if (contents.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              alignment: Alignment.center,
              child: Text(
                l10n.studentLessonContentEmpty,
                style: tt.bodySmall?.copyWith(color: cs.slate500),
              ),
            )
          else
            ...contents.indexed.map(
              (e) => LessonContentItem(
                index: e.$1,
                content: e.$2,
                isCompleted: isDone,
              ),
            ),
          AppSpacing.vGap24,
        ],
      ),
    );
  }
}
