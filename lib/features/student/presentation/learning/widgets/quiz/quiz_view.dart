import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_event.dart';
import 'package:study/features/student/bloc/quiz/quiz_state.dart';
import 'package:study/features/student/presentation/learning/quiz_result_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_failure_message.dart';

import 'quiz_content.dart';
import 'quiz_error_view.dart';

/// Main quiz view, listen state và route to result
class QuizView extends StatefulWidget {
  const QuizView({
    super.key,
    required this.quizId,
    required this.title,
    required this.duration,
  });

  final String quizId;
  final String title;
  final int duration;

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  // Giữ bài đang làm khi nộp để không unmount (mất timer/trang) lúc chờ server
  QuizReady? _lastReady;

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final quizId = widget.quizId;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: BlocConsumer<QuizBloc, QuizState>(
          listener: (context, state) {
            if (state is QuizCompleted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => QuizResultScreen(
                    title: title,
                    correct: state.correctCount,
                    total: state.totalCount,
                    score: state.score,
                    quizId: quizId,
                    attemptId: state.attemptId,
                    duration: state.timeLimitMinutes,
                    timeSpentSeconds: state.timeSpentSeconds,
                    questions: state.questions,
                    userAnswers: state.userAnswers,
                    reviewItems: state.reviewItems,
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is QuizLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is QuizFailure) {
              final isMaxAttempts =
                  state.failure is ServerFailure &&
                  (state.failure as ServerFailure).code == 'QUIZ_MAX_ATTEMPTS';
              return QuizErrorView(
                title: title,
                message: learningFailureMessage(
                  context,
                  state.failure,
                  isQuiz: true,
                  submissionFailed: state.submissionFailed,
                ),
                isMaxAttempts: isMaxAttempts,
                onRetry: state.retryable
                    ? () => context.read<QuizBloc>().add(QuizStarted(quizId))
                    : null,
              );
            }

            if (state is QuizReady) {
              _lastReady = state;
              return _content(context, state, submitting: false);
            }

            if (state is QuizSubmitting) {
              final lastReady = _lastReady;
              if (lastReady == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return _content(context, lastReady, submitting: true);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  // Cùng cấu trúc cây cho Ready/Submitting để QuizContent không bị remount
  Widget _content(
    BuildContext context,
    QuizReady state, {
    required bool submitting,
  }) {
    final submitFailure = submitting ? null : state.submitFailure;
    return Stack(
      children: [
        Column(
          children: [
            if (submitFailure != null)
              _SubmitFailureBanner(
                message: learningFailureMessage(
                  context,
                  submitFailure,
                  isQuiz: true,
                  submissionFailed: true,
                ),
              ),
            Expanded(
              child: QuizContent(
                key: const ValueKey('quiz-content'),
                state: state,
                title: widget.title,
              ),
            ),
          ],
        ),
        if (submitting)
          Positioned.fill(
            child: AbsorbPointer(
              child: ColoredBox(
                color: Theme.of(
                  context,
                ).colorScheme.scrim.withValues(alpha: 0.26),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
          ),
      ],
    );
  }
}

/// Báo lỗi nộp bài nhưng vẫn giữ bài làm để bấm Nộp bài lần nữa
class _SubmitFailureBanner extends StatelessWidget {
  const _SubmitFailureBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: cs.errorContainer,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: cs.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: cs.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
