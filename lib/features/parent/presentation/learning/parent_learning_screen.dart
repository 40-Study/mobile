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
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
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

  // Dòng trong ParentSection: lề ngang do khối lo
  static const _rowPadding = EdgeInsets.symmetric(vertical: AppSpacing.md);

  List<Widget> _sections(BuildContext context, ParentLearningHubData data) {
    final l10n = AppLocalizations.of(context)!;
    final hasClass = data.activeClassCount > 0 || data.classes.isNotEmpty;
    final hasCourses = data.courses.isNotEmpty;
    final hasReview = data.awaitingReviewHomeworkCount > 0;
    // Mục không có dữ liệu → ẩn cả tiêu đề
    final hasInsights = data.newInsightsCount > 0 || hasClass || hasCourses;
    final topic = data.recommendedTopic?.trim();
    return [
      if (hasClass) ...[
        ParentSection(
          title: l10n.parentLearnSectionClasses,
          children: _classRows(context, data),
        ),
        ParentSection(
          title: l10n.parentLearnSectionHomework,
          children: [
            _HomeworkRow(
              key: const Key('parent_learning_homework'),
              title: data.pendingHomeworkCount > 0
                  ? l10n.parentLearnHomeworkNotSubmitted(
                      data.pendingHomeworkCount,
                    )
                  : l10n.parentLearningNoPendingHomework,
              status: data.overdueHomeworkCount > 0
                  ? LearningStatusText(
                      label: l10n.parentLearnHomeworkOverdue(
                        data.overdueHomeworkCount,
                      ),
                      tone: LearningTone.error,
                    )
                  : null,
              onTap: () => _openHomework(context, data),
            ),
            if (hasReview) ...[
              const Divider(height: 1, thickness: 0.5),
              _HomeworkRow(
                key: const Key('parent_learning_homework_review'),
                title: l10n.parentLearnHomeworkAwaitingReview(
                  data.awaitingReviewHomeworkCount,
                ),
                subtitle: l10n.parentLearnHomeworkAwaitingReviewHint,
                onTap: () => _openHomework(context, data),
              ),
            ],
          ],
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
      // Tiến độ theo từng khoá, không thanh gộp
      if (hasCourses)
        ParentSection(
          title: l10n.parentLearnSectionCourses,
          children: [
            for (final (i, c) in data.courses.indexed) ...[
              if (i > 0) const Divider(height: 1, thickness: 0.5),
              _CourseRow(
                key: Key('parent_learning_course_${c.id}'),
                course: c,
                onTap: () => _openProgress(context, data),
              ),
            ],
          ],
        ),
      if (hasInsights)
        ParentSection(
          title: l10n.parentLearnSectionInsights,
          children: [
            AppListRow(
              key: const Key('parent_learning_insights'),
              padding: _rowPadding,
              title: l10n.parentDrawerInsights,
              subtitle: data.newInsightsCount > 0
                  ? l10n.parentLearningNewInsights(data.newInsightsCount)
                  : null,
              onTap: () => openParentInsights(context),
            ),
            _InsightShortcuts(
              onOpen: (tab) => openParentInsights(context, initialTab: tab),
            ),
          ],
        ),
      if (hasClass && topic != null && topic.isNotEmpty)
        ParentSection(
          title: l10n.parentLearnSectionSuggestions,
          actionLabel: l10n.parentLearnSeeMore,
          onAction: () => _openRecommended(context, data),
          children: [
            AppListRow(
              key: const Key('parent_learning_suggestion'),
              padding: _rowPadding,
              title: topic,
              onTap: () => _openRecommended(context, data),
            ),
          ],
        ),
    ];
  }

  List<Widget> _classRows(BuildContext context, ParentLearningHubData data) {
    final l10n = AppLocalizations.of(context)!;
    if (data.classes.isEmpty) {
      // Hub chưa có list lớp chi tiết → 1 dòng tên lớp gộp
      return [
        AppListRow(
          padding: _rowPadding,
          title: data.activeClassNames.isEmpty
              ? l10n.parentLearningClassCount(data.activeClassCount)
              : data.activeClassNames.join(', '),
          onTap: () => _openClass(context, data, null),
        ),
      ];
    }
    return [
      for (final (i, c) in data.classes.indexed) ...[
        if (i > 0) const Divider(height: 1, thickness: 0.5),
        AppListRow(
          padding: _rowPadding,
          title: c.name.isEmpty ? l10n.parentClassDefaultName : c.name,
          // Lịch cố định nằm ở Chi tiết lớp; dòng này chỉ giữ giáo viên
          subtitle: c.teacherName,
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

/// Dòng bài tập: tiêu đề đậm + dòng phụ (trạng thái chấm màu hoặc chữ mờ).
class _HomeworkRow extends StatelessWidget {
  const _HomeworkRow({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.status,
  });

  final String title;
  final String? subtitle;
  final Widget? status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: tt.titleSmall),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (status != null) ...[const SizedBox(height: 2), status!],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// Một khoá: tên + thanh tiến độ mảnh của riêng khoá đó.
class _CourseRow extends StatelessWidget {
  const _CourseRow({super.key, required this.course, required this.onTap});

  final ParentLearningHubCourse course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              course.name,
              style: Theme.of(context).textTheme.titleSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.sm),
            LearningProgressLine(value: course.progress),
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
    // Bù padding của TextButton để chữ thẳng mép khối
    return Transform.translate(
      offset: const Offset(-AppSpacing.sm, 0),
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
