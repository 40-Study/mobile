import 'package:flutter/material.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'contest_format.dart';

/// Xem lại đáp án sau khi server công bố (`questions` != null).
class ContestReviewList extends StatelessWidget {
  const ContestReviewList({super.key, required this.items});

  final List<ContestReviewItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          _ReviewCard(index: i, item: items[i]),
          AppSpacing.vGap12,
        ],
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.index, required this.item});

  final int index;
  final ContestReviewItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final correct = item.isCorrect;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: AppSpacing.paddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.studentContestQuestionLabel(index + 1),
                    style: tt.labelLarge?.copyWith(color: cs.primary),
                  ),
                ),
                if (correct != null)
                  Text(
                    correct
                        ? l10n.studentContestReviewCorrect
                        : l10n.studentContestReviewWrong,
                    style: tt.labelLarge?.copyWith(
                      color: correct ? cs.primary : cs.error,
                    ),
                  ),
              ],
            ),
            AppSpacing.vGap8,
            Text(item.questionText),
            AppSpacing.vGap8,
            if (item.options.isNotEmpty)
              for (final o in item.options)
                _ReviewOption(
                  text: o.text,
                  isCorrect: item.correctIds.contains(o.id),
                  isSelected: item.selectedIds.contains(o.id),
                )
            else ...[
              Text(
                l10n.studentContestReviewYourAnswer(
                  item.textAnswer ?? l10n.studentContestReviewNoAnswer,
                ),
              ),
              if (item.acceptedAnswers.isNotEmpty)
                Text(
                  l10n.studentContestReviewAccepted(
                    item.acceptedAnswers.join(', '),
                  ),
                ),
            ],
            if (item.pointsEarned != null)
              Text(
                l10n.studentContestPoints(
                  ContestFormat.number(l10n, item.pointsEarned!),
                ),
                style: tt.bodySmall,
              ),
            if (item.explanation != null) ...[
              AppSpacing.vGap8,
              Text(l10n.studentContestReviewExplanation(item.explanation!)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReviewOption extends StatelessWidget {
  const _ReviewOption({
    required this.text,
    required this.isCorrect,
    required this.isSelected,
  });

  final String text;
  final bool isCorrect;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tags = [
      if (isCorrect) l10n.studentContestReviewCorrectOption,
      if (isSelected) l10n.studentContestReviewYourOption,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isCorrect
                ? Icons.check_circle
                : isSelected
                ? Icons.cancel
                : Icons.circle_outlined,
            size: 18,
            color: isCorrect
                ? cs.primary
                : isSelected
                ? cs.error
                : cs.onSurfaceVariant,
          ),
          AppSpacing.hGap8,
          Expanded(
            child: Text(tags.isEmpty ? text : '$text (${tags.join(', ')})'),
          ),
        ],
      ),
    );
  }
}
