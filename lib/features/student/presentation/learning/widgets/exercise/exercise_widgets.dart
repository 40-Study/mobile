import 'package:flutter/material.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/student/presentation/learning/quiz_screen.dart';
import 'package:study/features/student/presentation/learning/quiz_result_screen.dart';
import 'package:study/theme/theme.dart';
import 'package:study/l10n/app_localizations.dart';

// =============================================================================
// Exercise Tab Components
// =============================================================================

class ExerciseProgressCard extends StatelessWidget {
  const ExerciseProgressCard({
    super.key,
    required this.completed,
    required this.total,
    required this.percent,
  });

  final int completed;
  final int total;
  final int percent;

  bool get isCompleted => percent >= 70;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    // Dùng primary cho cả 2 trạng thái, đồng bộ với theme
    final color = cs.primary;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.emoji_events_outlined,
              color: color,
              size: 28,
            ),
          ),
          AppSpacing.hGap16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCompleted
                      ? 'Xuất sắc! Bạn đã hoàn thành bài tập'
                      : 'Hoàn thành bài tập để nắm vững kiến thức',
                  style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                AppSpacing.vGap4,
                Text(
                  isCompleted
                      ? 'Tiếp tục phát huy nhé!'
                      : 'Bạn cần đạt ít nhất 70% để hoàn thành bài học',
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          AppSpacing.hGap12,
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: CircularProgressIndicator(
                    value: percent / 100,
                    strokeWidth: 4,
                    backgroundColor: cs.surfaceContainerHighest,
                    color: color,
                  ),
                ),
                Text(
                  '$percent%',
                  style: tt.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ExerciseSection extends StatelessWidget {
  const ExerciseSection({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
    this.titleSuffix,
    this.infoText,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? titleSuffix;
  final String? infoText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: cs.onSurface),
            AppSpacing.hGap8,
            Text(
              title,
              style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (titleSuffix != null) ...[
              AppSpacing.hGap4,
              Text(
                titleSuffix!,
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ],
        ),
        AppSpacing.vGap4,
        Text(
          subtitle,
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        AppSpacing.vGap12,
        ...children,
        if (infoText != null) ...[
          AppSpacing.vGap12,
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: cs.onSurfaceVariant,
                ),
                AppSpacing.hGap8,
                Expanded(
                  child: Text(
                    infoText!,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge({super.key, required this.text, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final badgeColor = color ?? cs.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        text,
        style: tt.labelSmall?.copyWith(
          color: badgeColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class CodeExerciseCard extends StatelessWidget {
  const CodeExerciseCard({
    super.key,
    required this.index,
    required this.title,
    required this.difficulty,
    required this.description,
    required this.duration,
    required this.points,
    required this.completionRate,
  });

  final int index;
  final String title;
  final String difficulty;
  final String description;
  final int duration;
  final int points;
  final int completionRate;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(Icons.code_rounded, color: cs.primary, size: 24),
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '$index. $title',
                          style: tt.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        AppSpacing.hGap8,
                        DifficultyBadge(text: difficulty),
                      ],
                    ),
                    AppSpacing.vGap4,
                    Text(
                      description,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    AppSpacing.vGap8,
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: cs.onSurfaceVariant,
                        ),
                        AppSpacing.hGap4,
                        Text(
                          '$duration phút',
                          style: tt.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        AppSpacing.hGap12,
                        Icon(
                          Icons.bar_chart_rounded,
                          size: 14,
                          color: cs.onSurfaceVariant,
                        ),
                        AppSpacing.hGap4,
                        Text(
                          '$points điểm',
                          style: tt.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        AppSpacing.hGap12,
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 14,
                          color: cs.onSurfaceVariant,
                        ),
                        AppSpacing.hGap4,
                        Text(
                          '$completionRate% hoàn thành',
                          style: tt.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vGap12,
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: const Text('Làm bài trên web'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class QuizCard extends StatefulWidget {
  const QuizCard({
    super.key,
    required this.quizId,
    required this.index,
    required this.title,
    required this.difficulty,
    required this.questions,
    required this.duration,
    required this.points,
    this.difficultyColor,
    this.onComplete,
  });

  final String quizId;
  final int index;
  final String title;
  final String difficulty;
  final Color? difficultyColor;
  final int questions;
  final int duration;
  final int points;
  final VoidCallback? onComplete;

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard> {
  QuizProgress? _progress;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) _loadResult();
  }

  // Server là nguồn chính; lỗi mạng thì hiện cache dạng unverified
  Future<void> _loadResult() async {
    _loaded = true;
    final repo = diContainer<StudentRepository>();
    final result = await repo.getQuizProgress(widget.quizId);
    final progress =
        result.when(success: (p) => p, failure: (_) => null) ??
        (await repo.getCachedQuizProgress(widget.quizId))?.asUnverified();
    if (mounted) setState(() => _progress = progress);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final attempt = _progress?.displayAttempt;
    final hasResult = attempt != null;
    final isCompleted = _progress?.isCompleted ?? false;
    final isVerified = _progress?.isVerified ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: hasResult
                  ? cs.primary.withValues(alpha: 0.1)
                  : cs.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.help_outline_rounded,
              color: cs.primary,
              size: 20,
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${widget.index}. ${widget.title}',
                        style: tt.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppSpacing.hGap8,
                    DifficultyBadge(
                      text: widget.difficulty,
                      color: widget.difficultyColor,
                    ),
                  ],
                ),
                AppSpacing.vGap4,
                Text(
                  hasResult
                      ? (isVerified
                            ? AppLocalizations.of(
                                context,
                              )!.studentQuizScore(attempt.percentage.round())
                            : AppLocalizations.of(
                                context,
                              )!.studentQuizScoreUnsynced(
                                attempt.percentage.round(),
                              ))
                      : '${widget.questions} câu hỏi • ${widget.duration} phút • ${widget.points} điểm',
                  style: tt.bodySmall?.copyWith(
                    color: hasResult ? cs.primary : cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.hGap8,
          hasResult
              ? FilledButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => QuizResultScreen(
                          title: widget.title,
                          // Ước lượng; màn kết quả tải lại chi tiết attempt
                          correct: (attempt.percentage * widget.questions / 100)
                              .round(),
                          total: widget.questions,
                          score: attempt.percentage,
                          quizId: widget.quizId,
                          attemptId: attempt.id,
                          duration: widget.duration,
                          timeSpentSeconds: attempt.timeSpentSeconds,
                        ),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                  child: const Text('Xem điểm'),
                )
              : OutlinedButton(
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => QuizScreen(
                          quizId: widget.quizId,
                          title: widget.title,
                          duration: widget.duration,
                        ),
                      ),
                    );
                    await _loadResult();
                    if (_progress?.isCompleted ?? false)
                      widget.onComplete?.call();
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                  child: const Text('Làm bài'),
                ),
        ],
      ),
    );
  }
}

class EssayCard extends StatelessWidget {
  const EssayCard({
    super.key,
    required this.index,
    required this.title,
    required this.difficulty,
    required this.description,
    required this.points,
  });

  final int index;
  final String title;
  final String difficulty;
  final String description;
  final int points;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(Icons.assignment_outlined, color: cs.primary, size: 20),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '$index. $title',
                        style: tt.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppSpacing.hGap8,
                    DifficultyBadge(text: difficulty),
                  ],
                ),
                AppSpacing.vGap4,
                Text(
                  description,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vGap4,
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: cs.onSurfaceVariant,
                    ),
                    AppSpacing.hGap4,
                    Text(
                      'Không giới hạn',
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.hGap12,
                    Icon(
                      Icons.bar_chart_rounded,
                      size: 14,
                      color: cs.onSurfaceVariant,
                    ),
                    AppSpacing.hGap4,
                    Text(
                      '$points điểm',
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          AppSpacing.hGap8,
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            child: const Text('Nộp bài'),
          ),
        ],
      ),
    );
  }
}

class ChallengeCard extends StatelessWidget {
  const ChallengeCard({
    super.key,
    required this.index,
    required this.title,
    required this.difficulty,
    required this.description,
    required this.duration,
    required this.points,
    this.difficultyColor,
  });

  final int index;
  final String title;
  final String difficulty;
  final Color? difficultyColor;
  final String description;
  final int duration;
  final int points;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              Icons.emoji_events_rounded,
              color: Colors.amber.shade700,
              size: 20,
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '$index. $title',
                        style: tt.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppSpacing.hGap8,
                    DifficultyBadge(text: difficulty, color: difficultyColor),
                  ],
                ),
                AppSpacing.vGap4,
                Text(
                  description,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vGap4,
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: cs.onSurfaceVariant,
                    ),
                    AppSpacing.hGap4,
                    Text(
                      '$duration phút',
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.hGap12,
                    Icon(
                      Icons.bar_chart_rounded,
                      size: 14,
                      color: cs.onSurfaceVariant,
                    ),
                    AppSpacing.hGap4,
                    Text(
                      '$points điểm',
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          AppSpacing.hGap8,
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            child: const Text('Làm bài'),
          ),
        ],
      ),
    );
  }
}
