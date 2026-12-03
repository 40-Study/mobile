import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class CourseDetailTabBarDelegate extends SliverPersistentHeaderDelegate {
  CourseDetailTabBarDelegate({required this.tabController, required this.cs});
  final TabController tabController;
  final ColorScheme cs;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: TabBar(
        controller: tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelColor: cs.primary,
        unselectedLabelColor: cs.onSurfaceVariant,
        indicatorColor: cs.primary,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelStyle: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        unselectedLabelStyle: Theme.of(context).textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        tabs: [
          Tab(text: AppLocalizations.of(context)!.tabOverview),
          Tab(text: AppLocalizations.of(context)!.studentCourseStatLessons),
          Tab(text: AppLocalizations.of(context)!.instructor),
          Tab(text: AppLocalizations.of(context)!.rating),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 48;
  @override
  double get minExtent => 48;
  @override
  bool shouldRebuild(covariant CourseDetailTabBarDelegate oldDelegate) =>
      oldDelegate.tabController != tabController || oldDelegate.cs != cs;
}
