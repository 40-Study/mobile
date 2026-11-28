import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_state.dart';
import 'package:study/features/student/presentation/learning/quiz_result_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_failure_message.dart';

import 'quiz_content.dart';
import 'quiz_error_view.dart';

/// Main quiz view, listen state và route to result
class QuizView extends StatelessWidget {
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
  Widget build(BuildContext context) {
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
              );
            }

            if (state is QuizReady) {
              return QuizContent(state: state, title: title);
            }

            if (state is QuizSubmitting) {
              return const Center(child: CircularProgressIndicator());
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
