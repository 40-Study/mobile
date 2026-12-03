import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Trạng thái một bài trên lộ trình khoá học.
enum LessonPathState { done, current, open, locked }

/// Một nút trên lộ trình: vòng trạng thái (xong / đang học / khoá) nối
/// bằng đường ray dọc, tên bài và dòng phụ thời lượng · trạng thái.
class LessonPreviewItem extends StatelessWidget {
  const LessonPreviewItem({
    super.key,
    required this.index,
    required this.lesson,
    required this.onTap,
    this.isLocked = false,
    this.isCurrent = false,
    this.isFirst = false,
    this.isLast = false,
    this.title,
    this.lockReason,
    this.isTrial = false,
    this.onLockedTap,
  });

  final int index;
  final LessonModel lesson;
  final VoidCallback onTap;
  final bool isLocked;

  /// Bài kế tiếp cần học, được tô nổi.
  final bool isCurrent;

  /// Ẩn nửa ray trên/dưới ở đầu/cuối chương.
  final bool isFirst;
  final bool isLast;

  /// Tiêu đề hiển thị; mặc định "số. tên bài".
  final String? title;

  /// Lý do khoá (đã dịch) hiện ở dòng phụ thay cho "Chưa mở khóa"
  final String? lockReason;

  /// Bài học thử cho người chưa ghi danh: chip "Học thử"
  final bool isTrial;

  /// Chạm bài khoá: báo lý do thay vì mở bài
  final VoidCallback? onLockedTap;

  LessonPathState get _state {
    if (lesson.progress?.status == 'completed') return LessonPathState.done;
    if (isLocked) return LessonPathState.locked;
    if (isCurrent || lesson.progress?.status == 'in_progress') {
      return LessonPathState.current;
    }
    return LessonPathState.open;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final state = _state;
    final contents = lesson.contents?.length ?? 0;

    final (Color nodeFill, Color nodeInk, IconData icon) = switch (state) {
      LessonPathState.done => (
        tokens.success,
        tokens.onSuccess,
        Icons.check_rounded,
      ),
      LessonPathState.current => (
        cs.primary,
        cs.onPrimary,
        Icons.play_arrow_rounded,
      ),
      LessonPathState.open => (
        cs.primaryContainer,
        cs.onPrimaryContainer,
        Icons.play_arrow_rounded,
      ),
      LessonPathState.locked => (
        cs.surfaceContainerHighest,
        cs.onSurfaceVariant,
        Icons.lock_rounded,
      ),
    };
    final statusLabel = switch (state) {
      LessonPathState.done => l10n.lessonCompleted,
      LessonPathState.current => l10n.lessonInProgress,
      LessonPathState.open => null,
      LessonPathState.locked => lockReason ?? l10n.lessonLocked,
    };
    // Tiến độ xem video dở (watched_pct 0–100) → thanh mảnh dưới dòng phụ
    final watchedPct = lesson.progress?.progressPercentage ?? 0;
    final watching =
        state != LessonPathState.done &&
        state != LessonPathState.locked &&
        watchedPct > 0 &&
        watchedPct < 100;
    final sub = [
      if (contents > 0) l10n.studentLessonSubContents(contents),
      l10n.studentMinutes(lesson.durationMinutes),
      if (watching)
        l10n.lessonWatchedPercent(watchedPct.round())
      else
        ?statusLabel,
    ].join(' · ');
    final railColor = cs.outlineVariant;

    return Semantics(
      button: !isLocked || onLockedTap != null,
      enabled: !isLocked,
      child: InkWell(
        onTap: isLocked ? onLockedTap : onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ray dọc + vòng trạng thái
                SizedBox(
                  width: 36,
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: 2,
                          color: isFirst ? Colors.transparent : railColor,
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: nodeFill,
                          shape: BoxShape.circle,
                          border: state == LessonPathState.current
                              ? Border.all(
                                  color: cs.primaryContainer,
                                  width: 3,
                                  strokeAlign: BorderSide.strokeAlignOutside,
                                )
                              : null,
                        ),
                        child: Icon(icon, size: 18, color: nodeInk),
                      ),
                      Expanded(
                        child: Container(
                          width: 2,
                          color: isLast ? Colors.transparent : railColor,
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isTrial)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: _TrialChip(label: l10n.studentLessonTrial),
                          ),
                        Text(
                          title ?? '${index + 1}. ${lesson.title}',
                          style: tt.bodyMedium?.copyWith(
                            fontWeight: state == LessonPathState.current
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: state == LessonPathState.locked
                                ? cs.onSurfaceVariant
                                : cs.onSurface,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sub,
                          style: tt.bodySmall?.copyWith(
                            color: state == LessonPathState.current
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (watching) ...[
                          const SizedBox(height: AppSpacing.xs),
                          AppProgressBar(
                            key: Key('lesson_watch_progress_${lesson.id}'),
                            value: watchedPct / 100,
                            height: 3,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (!isLocked)
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.sm),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: state == LessonPathState.current
                          ? cs.primary
                          : cs.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrialChip extends StatelessWidget {
  const _TrialChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: cs.onPrimaryContainer,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
