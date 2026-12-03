import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Đáy màn bài học: Bài trước · vị trí · Bài tiếp.
class LessonBottomBar extends StatelessWidget {
  const LessonBottomBar({
    super.key,
    required this.currentIndex,
    required this.totalLessons,
    required this.onPrevious,
    required this.onNext,
    this.previousTitle,
  });

  final String? previousTitle;

  final int currentIndex;
  final int totalLessons;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;

  bool get hasPrev => currentIndex > 0;
  bool get hasNext => currentIndex < totalLessons - 1;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final prevInk = hasPrev ? cs.onSurface : cs.onSurfaceVariant;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.lg,
        MediaQuery.paddingOf(context).bottom + AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          // Bài trước: nút chữ phẳng, mờ khi đang ở bài đầu
          Expanded(
            child: Semantics(
              button: true,
              enabled: hasPrev,
              child: InkWell(
                onTap: hasPrev ? onPrevious : null,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Row(
                    children: [
                      Icon(Icons.chevron_left_rounded, color: prevInk),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n.studentLessonPrevious,
                              style: tt.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              !hasPrev
                                  ? l10n.studentLessonCourseStart
                                  : (previousTitle?.trim().isNotEmpty ?? false)
                                  ? previousTitle!.trim()
                                  : l10n.studentLessonPreviousLesson,
                              style: tt.labelLarge?.copyWith(color: prevInk),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AppSpacing.hGap8,
          // Vị trí bài trong khoá
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${currentIndex + 1}/$totalLessons',
                style: tt.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                l10n.studentLessonCounterLabel,
                style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
          AppSpacing.hGap8,
          Expanded(
            child: FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: hasNext ? cs.primary : tokens.success,
                foregroundColor: hasNext ? cs.onPrimary : tokens.onSuccess,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      hasNext
                          ? l10n.studentLessonNextLesson
                          : l10n.studentLessonFinish,
                      style: tt.labelLarge?.copyWith(
                        color: hasNext ? cs.onPrimary : tokens.onSuccess,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    hasNext ? Icons.chevron_right_rounded : Icons.check_rounded,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
