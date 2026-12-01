import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'instructor_format.dart';

/// Điểm trung bình + tổng lượt đánh giá từ `stats` (backend không trả phân bố sao).
class InstructorRatingSummaryCard extends StatelessWidget {
  const InstructorRatingSummaryCard({
    super.key,
    required this.averageRating,
    required this.reviewCount,
  });

  final double averageRating;
  final int reviewCount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final full = averageRating.round().clamp(0, 5);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Text(
            reviewCount > 0
                ? InstructorFormat.rating(l10n, averageRating)
                : l10n.studentInstructorNoRating,
            style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          AppSpacing.hGap16,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < full ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 16,
                    color: Colors.amber,
                  ),
                ),
              ),
              AppSpacing.vGap4,
              Text(
                l10n.studentInstructorReviewCount(reviewCount),
                style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
