import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_event.dart';
import 'package:study/features/student/bloc/quiz/quiz_state.dart';
import 'package:study/features/student/presentation/learning/widgets/quiz/quiz_progress.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'quiz_focus_footer.dart';
import 'quiz_focus_header.dart';

/// Nội dung quiz đang làm: header, câu hỏi (vuốt ngang), đáy.
class QuizFocusContent extends StatefulWidget {
  const QuizFocusContent({super.key, required this.state, required this.title});

  final QuizReady state;
  final String title;

  @override
  State<QuizFocusContent> createState() => _QuizFocusContentState();
}

class _QuizFocusContentState extends State<QuizFocusContent> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.state.currentIndex);
  }

  @override
  void didUpdateWidget(covariant QuizFocusContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = widget.state.currentIndex;
    if (index != oldWidget.state.currentIndex &&
        _pageController.hasClients &&
        _pageController.page?.round() != index) {
      final duration = AppMotion.of(context, AppMotion.medium);
      if (duration == Duration.zero) {
        _pageController.jumpToPage(index);
      } else {
        _pageController.animateToPage(
          index,
          duration: duration,
          curve: AppMotion.standard,
        );
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openPalette(BuildContext context, QuizReady state) {
    showQuestionPaletteBottomSheet(
      context: context,
      questionsCount: state.questions.length,
      currentIndex: state.currentIndex,
      answers: state.answers,
      flaggedQuestions: state.flaggedQuestions,
      onQuestionTap: (index) =>
          context.read<QuizBloc>().add(QuizGoToQuestion(index)),
      onSubmitQuiz: () => context.read<QuizBloc>().add(const QuizSubmitted()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final answered = {
      for (final e in state.answers.entries)
        if (e.value.isNotEmpty) e.key,
    };

    return Column(
      children: [
        QuizFocusHeader(
          duration: state.timeLimitMinutes,
          elapsedSeconds: state.elapsedSeconds,
          totalQuestions: state.questions.length,
          currentIndex: state.currentIndex,
          answered: answered,
          onOpenPalette: () => _openPalette(context, state),
          onTimeUp: () => context.read<QuizBloc>().add(const QuizSubmitted()),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: state.questions.length,
            onPageChanged: (pageIndex) {
              if (pageIndex != state.currentIndex) {
                context.read<QuizBloc>().add(QuizGoToQuestion(pageIndex));
              }
            },
            itemBuilder: (context, qIndex) =>
                _QuestionPage(state: state, qIndex: qIndex),
          ),
        ),
        QuizFocusFooter(state: state),
      ],
    );
  }
}

class _QuestionPage extends StatelessWidget {
  const _QuestionPage({required this.state, required this.qIndex});

  final QuizReady state;
  final int qIndex;

  static String _letter(int i) =>
      i < 26 ? String.fromCharCode(65 + i) : '${i + 1}';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final question = state.questions[qIndex];
    final selected = state.answers[qIndex] ?? const <int>{};
    final flagged = state.isQuestionFlagged(qIndex);
    final bloc = context.read<QuizBloc>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.studentQuizQuestionOf(
                    qIndex + 1,
                    state.questions.length,
                  ),
                  style: tt.labelLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              // Ghim "Xem lại" để quay lại trước khi nộp
              FilterChip(
                selected: flagged,
                showCheckmark: false,
                avatar: Icon(
                  flagged ? Icons.bookmark_rounded : Icons.bookmark_outline,
                  size: 18,
                  color: flagged
                      ? cs.onSecondaryContainer
                      : cs.onSurfaceVariant,
                ),
                label: Text(
                  flagged
                      ? l10n.studentQuizFlagged
                      : l10n.studentQuizMarkReview,
                ),
                shape: const StadiumBorder(),
                onSelected: (_) => bloc.add(QuizQuestionFlagToggled(qIndex)),
              ),
            ],
          ),
          AppSpacing.vGap12,
          Text(
            question.question,
            style: tt.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          if (question.isMultipleChoice) ...[
            AppSpacing.vGap8,
            Row(
              children: [
                Icon(Icons.checklist_rounded, size: 18, color: cs.primary),
                AppSpacing.hGap8,
                Expanded(
                  child: Text(
                    l10n.studentQuizMultiSelectHint,
                    style: tt.bodySmall?.copyWith(color: cs.primary),
                  ),
                ),
              ],
            ),
          ],
          AppSpacing.vGap24,
          for (var i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              // Chọn chỉ đánh dấu; đúng/sai xem ở màn kết quả
              child: AnswerTile(
                key: Key('quiz_answer_${qIndex}_$i'),
                badge: _letter(i),
                state: selected.contains(i)
                    ? AnswerTileState.selected
                    : AnswerTileState.idle,
                onTap: () => bloc.add(QuizAnswerSelected(qIndex, i)),
                child: Text(question.options[i]),
              ),
            ),
        ],
      ),
    );
  }
}
