import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/stats_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_fetch_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_stats_repository.dart';
import 'package:study/features/teacher/repository/teacher_stats_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Thống kê từng câu — GET /quizzes/:id/question-stats.
/// BE chỉ có tỉ lệ sai / đúng lần đầu, không có phân bố lựa chọn.
class TeacherQuizStatsScreen extends StatelessWidget {
  const TeacherQuizStatsScreen({
    super.key,
    this.api,
    required this.quizId,
    this.title,
  });
  final TeacherApi? api;
  final String quizId;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stats = teacherRepo<TeacherStatsRepository>(
      api,
      TeacherStatsRepositoryImpl.new,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherStatsQuizTitle)),
      body: TeacherFetchView<TeacherQuizStats>(
        fetch: () => stats.quizStats(quizId),
        builder: (context, s) => ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            TeacherDetailHeader(
              overline: l10n.teacherStatsTabQuiz,
              title: (title ?? '').isNotEmpty ? title! : s.title,
            ),
            if (s.questions.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxl),
                child: AppStateView(
                  icon: Icons.insert_chart_outlined,
                  title: l10n.teacherStatsEmpty,
                ),
              )
            else
              TeacherSection(
                children: [
                  for (final q in s.questions) _QuestionBlock(question: q),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _QuestionBlock extends StatelessWidget {
  const _QuestionBlock({required this.question});
  final TeacherQuestionStat question;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final q = question;
    final wrongPct = (q.wrongRate * 100).round();
    final firstPct = (q.firstTryCorrectRate * 100).round();
    return Padding(
      key: Key('teacher_quiz_stats_q${q.index}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.teacherStatsQuestionN(q.index)}  ',
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                TextSpan(text: q.content, style: tt.bodyMedium),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          _Bar(
            label: l10n.teacherStatsWrongPct('$wrongPct'),
            value: q.wrongRate,
            color: teacherToneColor(context, TeacherTone.warning),
          ),
          const SizedBox(height: 4),
          _Bar(
            label: l10n.teacherStatsFirstTry('$firstPct'),
            value: q.firstTryCorrectRate,
            color: teacherToneColor(context, TeacherTone.success),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.teacherStatsQuestionAttempts(q.attempts),
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Thanh mảnh + nhãn % (không chỉ dựa màu).
class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.value, required this.color});
  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: ClipRRect(
          borderRadius: AppRadius.borderFull,
          child: LinearProgressIndicator(
            value: value.clamp(0, 1),
            minHeight: 6,
            color: color,
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest,
          ),
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      SizedBox(
        width: 132,
        child: Text(label, style: Theme.of(context).textTheme.bodySmall),
      ),
    ],
  );
}
