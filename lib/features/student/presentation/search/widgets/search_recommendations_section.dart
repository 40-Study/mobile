import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/recommended_course_item.dart';
import 'package:study/features/student/presentation/search/widgets/recommended_course_tile.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Gợi ý riêng: dòng phẳng có nhãn lý do (bỏ thẻ lớn).
class SearchRecommendationsSection extends StatelessWidget {
  const SearchRecommendationsSection({
    super.key,
    required this.items,
    this.isLoading = false,
  });

  final List<RecommendedCourseItem> items;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg + AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.studentSearchRecommended,
                  style: tt.titleSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: AppRadius.borderFull,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  child: Text(
                    l10n.studentSearchPersonalized,
                    style: tt.labelSmall?.copyWith(
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (isLoading)
          for (var i = 0; i < 3; i++) const _SkeletonRow()
        else if (items.isNotEmpty)
          AppRowGroup(
            surface: false,
            children: [
              for (final item in items) RecommendedCourseTile(item: item),
            ],
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Text(
              l10n.studentSearchNoRecommendations,
              textAlign: TextAlign.center,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md,
    ),
    child: Row(
      children: [
        AppSkeleton(width: 48, height: 48, radius: AppRadius.md),
        AppSpacing.hGap12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSkeleton(width: 160, height: 12),
              AppSpacing.vGap8,
              AppSkeleton(height: 10),
            ],
          ),
        ),
      ],
    ),
  );
}
