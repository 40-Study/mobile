import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_event.dart';
import 'package:study/features/student/bloc/quiz/quiz_state.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Đáy quiz: nút vuông câu trước + nút chính Tiếp / Nộp bài (câu cuối).
class QuizFocusFooter extends StatelessWidget {
  const QuizFocusFooter({super.key, required this.state});

  final QuizReady state;

  // Còn câu chưa làm / đang ghim → hỏi lại trước khi nộp
  void _confirmSubmit(BuildContext context) {
    final unanswered = state.questions.length - state.answers.length;
    final flagged = state.flaggedQuestions.length;
    final l10n = AppLocalizations.of(context)!;

    if (unanswered > 0 || flagged > 0) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: Icon(Icons.help_outline_rounded, color: context.tokens.streak),
          title: Text(l10n.studentQuizConfirmSubmitTitle),
          content: Text(
            unanswered > 0
                ? (flagged > 0
                      ? l10n.studentQuizConfirmUnansweredFlagged(
                          unanswered,
                          flagged,
                        )
                      : l10n.studentQuizConfirmUnanswered(unanswered))
                : l10n.studentQuizConfirmFlagged(flagged),
          ),
          actions: [
            TextButton(
              key: const Key('quiz_confirm_keep_working'),
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.studentQuizKeepWorking),
            ),
            FilledButton(
              key: const Key('quiz_confirm_submit'),
              onPressed: () {
                Navigator.of(ctx).pop();
                context.read<QuizBloc>().add(const QuizSubmitted());
              },
              child: Text(l10n.studentQuizSubmitNow),
            ),
          ],
        ),
      );
    } else {
      context.read<QuizBloc>().add(const QuizSubmitted());
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bloc = context.read<QuizBloc>();
    final l10n = AppLocalizations.of(context)!;
    final answered = state.currentAnswer != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: AppButton.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.button),
                border: Border.all(color: cs.outline, width: 2),
              ),
              child: IconButton(
                key: const Key('quiz_previous'),
                onPressed: state.isFirstQuestion
                    ? null
                    : () => bloc.add(const QuizPreviousQuestion()),
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: l10n.quizPrevious,
              ),
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: state.isLastQuestion
                ? AppButton(
                    key: const Key('quiz_submit'),
                    label: l10n.quizSubmit,
                    variant: AppButtonVariant.success,
                    onPressed: () => _confirmSubmit(context),
                  )
                : AppButton(
                    key: const Key('quiz_next'),
                    label: answered ? l10n.quizNext : l10n.studentQuizSkip,
                    variant: answered
                        ? AppButtonVariant.primary
                        : AppButtonVariant.secondary,
                    trailingIcon: Icons.chevron_right_rounded,
                    onPressed: () => bloc.add(const QuizNextQuestion()),
                  ),
          ),
        ],
      ),
    );
  }
}
