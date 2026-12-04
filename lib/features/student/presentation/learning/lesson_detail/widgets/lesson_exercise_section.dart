import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/presentation/learning/quiz_result_screen.dart';
import 'package:study/features/student/presentation/learning/quiz_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Exercise tab hiển thị bài tập và quiz với giao diện thử thách gamified tinh gọn, hiện đại
/// Trạng thái lấy từ LessonBloc (attempt server); cache chỉ hiển thị, không tính hoàn thành.
class LessonExerciseSection extends StatelessWidget {
  const LessonExerciseSection({
    super.key,
    required this.state,
    required this.onQuizComplete,
  });

  final LessonSuccess state;
  final VoidCallback onQuizComplete;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final quizzes = state.quizzes;
    final total = quizzes.length;
    final syncStatus = state.quizProgressStatus;

    if (state.quizzesUnavailable) {
      return ListView(
        children: [
          _buildEmptyState(context, unavailable: true),
          Center(
            child: TextButton(
              onPressed: () => context.read<LessonBloc>().add(
                LessonStarted(state.lesson.id),
              ),
              child: Text(AppLocalizations.of(context)!.tryAgainButton),
            ),
          ),
        ],
      );
    }

    if (total > 0 && syncStatus == LessonQuizProgressStatus.initial) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    final completedCount = state.verifiedCompletedQuizCount;
    final percent = total > 0 ? (completedCount / total * 100).round() : 100;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Compact Gamified Progress Banner Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3D5FC4), Color(0xFF2E4899)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3D5FC4).withValues(alpha: 0.22),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.emoji_events_rounded,
                      color: Color(0xFFFDE047),
                      size: 24,
                    ),
                  ),
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        completedCount == total && total > 0
                            ? AppLocalizations.of(
                                context,
                              )!.studentExerciseAllDone
                            : AppLocalizations.of(
                                context,
                              )!.studentExerciseProgress,
                        style: tt.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        total == 0
                            ? AppLocalizations.of(
                                context,
                              )!.studentExerciseNoRequired
                            : AppLocalizations.of(
                                context,
                              )!.studentExercisePassedCount(
                                completedCount,
                                total,
                              ),
                        style: tt.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: percent / 100,
                        strokeWidth: 3.5,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF34D399),
                        ),
                      ),
                      Text(
                        '$percent%',
                        style: tt.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (syncStatus == LessonQuizProgressStatus.loading) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(minHeight: 2),
          ],
          if (syncStatus == LessonQuizProgressStatus.failure) ...[
            const SizedBox(height: 8),
            _buildSyncWarning(context),
          ],
          const SizedBox(height: 16),

          // 2. Exercises List Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.studentExerciseListTitle(total),
                style: tt.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.slate900,
                ),
              ),
              Text(
                AppLocalizations.of(context)!.studentExercisePassHint,
                style: tt.labelSmall?.copyWith(
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (quizzes.isEmpty)
            _buildEmptyState(context)
          else
            ...quizzes.asMap().entries.map((entry) {
              final index = entry.key + 1;
              final quiz = entry.value;
              return _buildChallengeCard(
                context,
                index,
                quiz,
                state.quizProgress[quiz.id],
              );
            }),

          // Bottom padding to avoid LessonBottomBar overlay
          const SizedBox(height: 90),
        ],
      ),
    );
  }

  Widget _buildChallengeCard(
    BuildContext context,
    int index,
    QuizModel quiz,
    QuizProgress? progress,
  ) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final attempt = progress?.displayAttempt;
    final isDone = attempt != null;
    final isVerified = progress?.isVerified ?? false;
    final score = attempt?.percentage ?? 0;
    final isPassed = progress?.isCompleted ?? false;
    final l10n = AppLocalizations.of(context)!;
    final statusLabel = switch (attempt) {
      _ when !isVerified => l10n.studentQuizStatusNotSynced,
      QuizAttemptSummary(mode: QuizAttemptMode.official, isPassed: true) =>
        l10n.studentQuizStatusPassed,
      QuizAttemptSummary(mode: QuizAttemptMode.practice) =>
        l10n.studentQuizStatusPractice,
      _ => l10n.studentQuizStatusFailed,
    };
    // Cache chưa xác thực → màu trung tính, không báo đạt/trượt
    final statusColor = !isVerified
        ? const Color(0xFF64748B)
        : (isPassed ? const Color(0xFF059669) : const Color(0xFFDC2626));

    // Difficulty config
    final difficulty = index == 1
        ? l10n.studentQuizDifficultyEasy
        : (index == 2
              ? l10n.studentQuizDifficultyMedium
              : l10n.studentQuizDifficultyAdvanced);
    final difficultyColor = index == 1
        ? const Color(0xFF10B981)
        : (index == 2 ? const Color(0xFFF59E0B) : const Color(0xFF8B5CF6));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDone
              ? statusColor.withValues(alpha: 0.35)
              : cs.outlineVariant.withValues(alpha: 0.5),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Lesson Number + Difficulty Badge + Score/Status Badge
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3D5FC4).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.studentExerciseIndexLabel(
                      index.toString().padLeft(2, '0'),
                    ),
                    style: tt.labelSmall?.copyWith(
                      color: const Color(0xFF3D5FC4),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: difficultyColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    difficulty,
                    style: tt.labelSmall?.copyWith(color: difficultyColor),
                  ),
                ),
                const Spacer(),

                // Status Badge
                if (isDone)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          !isVerified
                              ? Icons.cloud_off_rounded
                              : (isPassed
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded),
                          size: 13,
                          color: statusColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${score.round()}% • $statusLabel',
                          style: tt.labelSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.studentQuizNotAttempted,
                      style: tt.labelSmall?.copyWith(
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // Middle: Quiz Title
            Text(
              quiz.title,
              style: tt.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),

            // Pills dùng Wrap, CTA tách dòng riêng để không overflow màn hẹp
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildSpecPill(
                  Icons.timer_outlined,
                  l10n.studentExerciseTimeLimitShort(
                    quiz.timeLimitMinutes ?? 10,
                  ),
                  tt,
                ),
                _buildSpecPill(
                  Icons.quiz_outlined,
                  l10n.studentQuizQuestionCount(quiz.questionCount),
                  tt,
                ),
                _buildSpecPill(
                  Icons.stars_outlined,
                  l10n.studentExercisePointsShort(10),
                  tt,
                ),
                _buildSpecPill(Icons.replay_rounded, switch (quizAttemptsLeft(
                  quiz,
                  progress,
                )) {
                  null => l10n.studentQuizAttemptsUnlimited,
                  final left => l10n.studentQuizAttemptsLeft(left),
                }, tt),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isDone) ...[
                  OutlinedButton(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => QuizScreen(
                            quizId: quiz.id,
                            title: quiz.title,
                            duration: quiz.timeLimitMinutes ?? 10,
                          ),
                        ),
                      );
                      if (context.mounted) onQuizComplete();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF475569),
                      side: const BorderSide(
                        color: Color(0xFFCBD5E1),
                        width: 0.8,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      minimumSize: const Size(0, 30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      textStyle: tt.labelSmall,
                    ),
                    child: Text(l10n.quizRetry),
                  ),
                  const SizedBox(width: 6),
                  FilledButton.tonal(
                    onPressed: () =>
                        _showAttempts(context, quiz, progress!.attempts),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(
                        0xFF3D5FC4,
                      ).withValues(alpha: 0.1),
                      foregroundColor: const Color(0xFF3D5FC4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      minimumSize: const Size(0, 30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      elevation: 0,
                      textStyle: tt.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(l10n.exerciseViewScore),
                  ),
                ] else ...[
                  FilledButton.icon(
                    key: Key('quiz_start_${quiz.id}'),
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => QuizScreen(
                            quizId: quiz.id,
                            title: quiz.title,
                            duration: quiz.timeLimitMinutes ?? 10,
                          ),
                        ),
                      );
                      if (context.mounted) onQuizComplete();
                    },
                    icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                    label: Text(l10n.exerciseDoExercise),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF3D5FC4),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      textStyle: tt.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecPill(IconData icon, String text, TextTheme tt) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xFF64748B)),
          const SizedBox(width: 3),
          Text(
            text,
            style: tt.labelSmall?.copyWith(
              color: const Color(0xFF475569),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncWarning(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 16,
            color: Color(0xFF92400E),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.studentQuizSyncWarning,
              style: tt.labelSmall?.copyWith(
                color: const Color(0xFF92400E),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          TextButton(
            onPressed: () => context.read<LessonBloc>().add(
              const LessonQuizProgressRefreshed(),
            ),
            child: Text(AppLocalizations.of(context)!.tryAgainButton),
          ),
        ],
      ),
    );
  }

  Future<void> _showAttempts(
    BuildContext context,
    QuizModel quiz,
    List<QuizAttemptSummary> attempts,
  ) async {
    final selected = await showModalBottomSheet<QuizAttemptSummary>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView.builder(
          itemCount: attempts.length,
          itemBuilder: (context, index) {
            final attempt = attempts[index];
            final localizations = MaterialLocalizations.of(context);
            final date = attempt.completedAt.toLocal();
            final l10n = AppLocalizations.of(context)!;
            final mode = switch (attempt.mode) {
              QuizAttemptMode.official => l10n.studentQuizModeOfficial,
              QuizAttemptMode.practice => l10n.studentQuizModePractice,
              QuizAttemptMode.contest => l10n.studentQuizModeContest,
              QuizAttemptMode.unknown => l10n.studentQuizModeOther,
            };
            return ListTile(
              key: ValueKey(attempt.id),
              title: Text('$mode · ${attempt.percentage.toStringAsFixed(0)}%'),
              subtitle: Text(
                '${localizations.formatMediumDate(date)} · '
                '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(date))}',
              ),
              onTap: () => Navigator.pop(sheetContext, attempt),
            );
          },
        ),
      ),
    );
    if (!context.mounted || selected == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizResultScreen(
          title: quiz.title,
          correct: (selected.percentage * quiz.questionCount / 100).round(),
          total: quiz.questionCount,
          score: selected.percentage,
          quizId: quiz.id,
          attemptId: selected.id,
          duration: quiz.timeLimitMinutes ?? 10,
          timeSpentSeconds: selected.timeSpentSeconds,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, {bool unavailable = false}) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.6),
          width: 0.8,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.quiz_outlined, size: 48, color: cs.slate400),
          AppSpacing.vGap16,
          Text(
            unavailable
                ? l10n.studentExerciseLoadFailedTitle
                : l10n.studentExerciseEmptyTitle,
            style: tt.titleSmall?.copyWith(
              color: cs.slate800,
              fontWeight: FontWeight.w700,
            ),
          ),
          AppSpacing.vGap8,
          Text(
            unavailable
                ? l10n.studentExerciseLoadFailedSubtitle
                : l10n.studentExerciseEmptySubtitle,
            style: tt.bodySmall?.copyWith(color: cs.slate500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Lượt official còn lại; null = không giới hạn (max_attempts null).
/// Practice không tính lượt (quiz_service.go StartAttempt).
int? quizAttemptsLeft(QuizModel quiz, QuizProgress? progress) {
  final max = quiz.maxAttempts;
  if (max == null) return null;
  final used =
      progress?.attempts
          .where((a) => a.mode == QuizAttemptMode.official)
          .length ??
      0;
  return (max - used).clamp(0, max);
}
