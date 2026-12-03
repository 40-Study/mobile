import 'package:flutter/material.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class CourseReviewSection extends StatelessWidget {
  const CourseReviewSection({
    super.key,
    required this.course,
    required this.busy,
    required this.error,
    required this.onReview,
    required this.onRetry,
  });
  final Map<String, dynamic> course;
  final bool busy;
  final Object? error;
  final VoidCallback onReview;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = '${course['status'] ?? ''}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) TeacherErrorView(error: error!, onRetry: onRetry),
        if (['draft', 'rejected', 'pending_review'].contains(status))
          Padding(
            padding: AppSpacing.paddingScreenAll,
            child: FilledButton(
              onPressed: busy ? null : onReview,
              child: Text(
                busy
                    ? l10n.teacherProcessing
                    : status == 'pending_review'
                    ? l10n.teacherReviewWithdraw
                    : l10n.teacherReviewSubmit,
              ),
            ),
          ),
      ],
    );
  }
}
