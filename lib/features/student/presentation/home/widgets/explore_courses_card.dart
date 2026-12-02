import 'package:flutter/material.dart';
import 'package:study/features/student/presentation/home/widgets/home_hero_card.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Gợi ý bắt đầu học khi chưa có enrollment nào đang học dở
class ExploreCoursesCard extends StatelessWidget {
  const ExploreCoursesCard({super.key, this.onTap, this.compact = false});

  final VoidCallback? onTap;

  /// true = 1 dòng phẳng (mục Học tiếp), false = thẻ nổi bật.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    if (compact) {
      return AppListRow(
        padding: AppSpacing.paddingVerticalMd,
        onTap: onTap,
        leading: const AppIconBadge(Icons.school_rounded),
        title: l10n.studentHomeExploreTitle,
        subtitle: l10n.studentHomeExploreSubtitle,
      );
    }

    return HomeHeroCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: HomeHeroHeading(
              icon: Icons.school_rounded,
              color: cs.primary,
              eyebrow: l10n.continueLearning,
              title: l10n.studentHomeExploreTitle,
              subtitle: l10n.studentHomeExploreSubtitle,
            ),
          ),
          AppSpacing.hGap8,
          Icon(Icons.arrow_forward_rounded, color: cs.primary),
        ],
      ),
    );
  }
}
