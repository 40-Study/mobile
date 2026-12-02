import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_event.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_state.dart';
import 'package:study/features/parent/data/models/parent_learning_hub_data.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/home/widgets/parent_no_child_view.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_screen.dart';
import 'package:study/features/parent/presentation/learning/progress/parent_progress_screen.dart';
import 'package:study/features/parent/presentation/learning/recommended_courses/parent_recommended_courses_screen.dart';
import 'package:study/features/parent/presentation/learning/widgets/learning_rows.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tab Học tập của phụ huynh: lớp, bài tập, khoá trực tuyến, phân tích, gợi ý.
///
/// Header + chọn con do `ParentTopBar` của shell vẽ.
class ParentLearningScreen extends StatefulWidget {
  const ParentLearningScreen({super.key});

  @override
  State<ParentLearningScreen> createState() => _ParentLearningScreenState();
}

class _ParentLearningScreenState extends State<ParentLearningScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ParentLearningBloc>().add(const ParentLearningStarted());
  }

  void _refresh() =>
      context.read<ParentLearningBloc>().add(const ParentLearningRefreshed());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ParentLearningBloc, ParentLearningState>(
          builder: (context, state) {
            if (state.isLoading && state.children.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.isFailure && state.children.isEmpty) {
              return AppStateView(
                icon: Icons.cloud_off_rounded,
                isError: true,
                title: l10n.parentLearningLoadFailed,
                actionLabel: l10n.tryAgainButton,
                onAction: _refresh,
              );
            }
            final data =
                state.hubData ??
                ParentLearningHubData(
                  childId: state.selectedChildId ?? '',
                  childName:
                      state.activeChild?.name ?? l10n.parentChildDefaultName,
                );
            return RefreshIndicator(
              onRefresh: () async => _refresh(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                children: [
                  if (state.children.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: ParentNoChildView(
                        onLinkChild: () => openManageChildren(context),
                      ),
                    )
                  else ...[
                    // Refresh lỗi nhưng còn data cũ → báo + retry
                    if (state.isFailure)
                      _InlineError(
                        message: l10n.parentLearningLoadFailed,
                        onRetry: _refresh,
                      ),
                    ..._sections(context, data),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _sections(BuildContext context, ParentLearningHubData data) {
    final l10n = AppLocalizations.of(context)!;
    final hasClass = data.activeClassCount > 0 || data.classes.isNotEmpty;
    final progress = data.courseProgressPercent;
    return [
      if (hasClass) ...[
        LearningSectionHeader(title: l10n.parentLearnSectionClasses),
        ..._classRows(context, data),
        LearningSectionHeader(title: l10n.parentLearnSectionHomework),
        _HomeworkRow(data: data, onTap: () => _openHomework(context, data)),
        LearningSectionHeader(title: l10n.parentLearnSectionCourses),
        AppListRow(
          key: const Key('parent_learning_courses'),
          title: l10n.parentCourseProgressLabel,
          subtitle: progress == null
              ? l10n.parentLearningNoCourseProgress
              : null,
          trailing: progress == null
              ? null
              : SizedBox(
                  width: 140,
                  child: LearningProgressLine(value: progress),
                ),
          onTap: () => _openProgress(context, data),
        ),
      ] else
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          child: AppStateView(
            icon: Icons.school_outlined,
            title: l10n.parentLearningNoClasses,
            actionLabel: l10n.parentLearnViewSuggested,
            onAction: () => _openRecommended(context, data),
          ),
        ),
      LearningSectionHeader(title: l10n.parentLearnSectionInsights),
      AppListRow(
        key: const Key('parent_learning_insights'),
        title: l10n.parentDrawerInsights,
        subtitle: data.newInsightsCount > 0
            ? l10n.parentLearningNewInsights(data.newInsightsCount)
            : null,
        onTap: () => openParentInsights(context),
      ),
      _InsightShortcuts(
        onOpen: (tab) => openParentInsights(context, initialTab: tab),
      ),
      if (hasClass) ...[
        LearningSectionHeader(
          title: l10n.parentLearnSectionSuggestions,
          actionLabel: l10n.parentLearnSeeMore,
          onAction: () => _openRecommended(context, data),
        ),
        AppListRow(
          key: const Key('parent_learning_suggestion'),
          title: data.recommendedTopic ?? l10n.parentLearningNoSuggestedTopic,
          onTap: () => _openRecommended(context, data),
        ),
      ],
    ];
  }

  List<Widget> _classRows(BuildContext context, ParentLearningHubData data) {
    final l10n = AppLocalizations.of(context)!;
    if (data.classes.isEmpty) {
      // Hub chưa có list lớp chi tiết → 1 dòng tên lớp gộp
      return [
        AppListRow(
          title: data.activeClassNames.isEmpty
              ? l10n.parentLearningClassCount(data.activeClassCount)
              : data.activeClassNames.join(', '),
          onTap: () => _openClass(context, data, null),
        ),
      ];
    }
    return [
      for (final (i, c) in data.classes.indexed) ...[
        if (i > 0) const LearningRowDivider(),
        AppListRow(
          title: c.name.isEmpty ? l10n.parentClassDefaultName : c.name,
          subtitle: [
            if ((c.teacherName ?? '').isNotEmpty) c.teacherName!,
            if ((c.scheduleSummary ?? '').isNotEmpty)
              localizeScheduleSummary(l10n, c.scheduleSummary!),
          ].join(' · '),
          onTap: () => _openClass(context, data, c.id),
        ),
      ],
    ];
  }

  // ===================== Navigation =====================

  Future<void> _push(BuildContext context, WidgetBuilder builder) =>
      Navigator.of(
        context,
      ).push<void>(parentScopedRoute<void>(context, builder));

  void _openClass(
    BuildContext context,
    ParentLearningHubData data,
    String? classId,
  ) {
    _push(
      context,
      (_) => ParentClassDetailScreen(
        classId: classId ?? '',
        childId: data.childId,
        childName: data.childName,
      ),
    );
  }

  // childId chỉ là fallback; màn con đọc con đang chọn từ scope cubit
  void _openHomework(BuildContext context, ParentLearningHubData data) =>
      _push(context, (_) => ParentHomeworkScreen(initialChildId: data.childId));

  void _openProgress(BuildContext context, ParentLearningHubData data) =>
      _push(context, (_) => ParentProgressScreen(initialChildId: data.childId));

  void _openRecommended(BuildContext context, ParentLearningHubData data) =>
      _push(
        context,
        (_) => ParentRecommendedCoursesScreen(
          childId: data.childId,
          childName: data.childName,
        ),
      );
}

/// Một dòng tóm tắt bài tập: số bài cần nộp + số bài sắp/đã quá hạn.
class _HomeworkRow extends StatelessWidget {
  const _HomeworkRow({required this.data, required this.onTap});

  final ParentLearningHubData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pending = data.pendingHomeworkCount;
    final overdue = data.overdueHomeworkCount;
    return InkWell(
      key: const Key('parent_learning_homework'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pending > 0
                        ? l10n.parentLearnHomeworkToSubmit(pending)
                        : l10n.parentLearningNoPendingHomework,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (overdue > 0) ...[
                    const SizedBox(height: AppSpacing.xs),
                    LearningStatusText(
                      label: l10n.parentLearnHomeworkOverdue(overdue),
                      tone: LearningTone.error,
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// 4 lối tắt mở thẳng từng tab của màn Phân tích.
class _InsightShortcuts extends StatelessWidget {
  const _InsightShortcuts({required this.onOpen});

  final ValueChanged<ParentInsightsTab> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = [
      (ParentInsightsTab.report, l10n.parentLearnTabReport),
      (ParentInsightsTab.weekly, l10n.parentLearnTabWeekly),
      (ParentInsightsTab.scores, l10n.parentLearnTabScores),
      (ParentInsightsTab.time, l10n.parentLearnTabTime),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Wrap(
        children: [
          for (final (tab, label) in items)
            TextButton(
              key: Key('parent_learning_insights_${tab.name}'),
              onPressed: () => onOpen(tab),
              child: Text(label),
            ),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
        0,
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 18, color: cs.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.error),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(AppLocalizations.of(context)!.tryAgainButton),
          ),
        ],
      ),
    );
  }
}
