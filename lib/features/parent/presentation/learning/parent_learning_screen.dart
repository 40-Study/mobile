import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_event.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_state.dart';
import 'package:study/features/parent/data/models/parent_learning_hub_data.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/evaluation/parent_child_live_sessions_screen.dart';
import 'package:study/features/parent/presentation/evaluation/parent_session_evaluations_screen.dart';
import 'package:study/features/parent/presentation/home/widgets/parent_no_child_view.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_screen.dart';
import 'package:study/features/parent/presentation/learning/progress/parent_progress_screen.dart';
import 'package:study/features/parent/presentation/learning/recommended_courses/parent_recommended_courses_screen.dart';
import 'package:study/features/parent/presentation/learning/widgets/learning_rows.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_sheet.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tab Học tập của phụ huynh: lớp, bài tập, khoá trực tuyến, phân tích, gợi ý.
///
/// v7: vùng đầu teal 3 số (Lớp đang học · Điểm TB · Bài chưa nộp) + tấm
/// trắng chứa các mục dòng vạch màu. Thanh trên do hero vẽ (cấu hình shell).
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
    return BlocBuilder<ParentLearningBloc, ParentLearningState>(
      builder: (context, state) {
        final data =
            state.hubData ??
            ParentLearningHubData(
              childId: state.selectedChildId ?? '',
              childName: state.activeChild?.name ?? l10n.parentChildDefaultName,
            );
        final hasHub = state.hubData != null;
        return Scaffold(
          body: ParentTabScaffold(
            hero: ParentTabHero(
              stats: state.children.isEmpty
                  ? const []
                  : _heroStats(context, data, hasHub: hasHub),
            ),
            onRefresh: () async => _refresh(),
            sheetChildren: _sheet(context, state, data),
          ),
        );
      },
    );
  }

  List<Widget> _sheet(
    BuildContext context,
    ParentLearningState state,
    ParentLearningHubData data,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (state.isLoading && state.children.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (state.isFailure && state.children.isEmpty) {
      return [
        AppStateView(
          icon: Icons.cloud_off_rounded,
          isError: true,
          title: l10n.parentLearningLoadFailed,
          actionLabel: l10n.tryAgainButton,
          onAction: _refresh,
        ),
      ];
    }
    if (state.children.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ParentNoChildView(
            onLinkChild: () => openManageChildren(context),
          ),
        ),
      ];
    }
    return [
      // Refresh lỗi nhưng còn data cũ → báo + retry
      if (state.isFailure)
        _InlineError(message: l10n.parentLearningLoadFailed, onRetry: _refresh),
      ..._sections(context, data),
    ];
  }

  /// Hero: Lớp đang học · Điểm TB · Bài chưa nộp. Thiếu dữ liệu → "—".
  List<ParentHeroStat> _heroStats(
    BuildContext context,
    ParentLearningHubData data, {
    required bool hasHub,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final classCount = data.activeClassCount > 0
        ? data.activeClassCount
        : data.classes.length;
    final average = _averageScore(context, data.childId);
    final pending = data.pendingHomeworkCount;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final scoreFormat = NumberFormat.decimalPattern(locale)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 1;
    return [
      ParentHeroStat(
        key: const Key('parent_learning_hero_classes'),
        value: hasHub ? '$classCount' : null,
        label: l10n.parentLearnSectionClasses,
        // Một lớp → mở thẳng chi tiết lớp
        onTap: data.classes.length == 1
            ? () => _openClass(context, data, data.classes.first.id)
            : null,
      ),
      ParentHeroStat(
        key: const Key('parent_learning_hero_average'),
        value: average == null ? null : scoreFormat.format(average),
        label: l10n.parentInsightsAverageScore,
        onTap: () =>
            openParentInsights(context, initialTab: ParentInsightsTab.scores),
      ),
      ParentHeroStat(
        key: const Key('parent_learning_hero_homework'),
        value: hasHub ? '$pending' : null,
        label: l10n.parentLearnHeroNotSubmitted,
        tone: data.overdueHomeworkCount > 0
            ? ParentTone.danger
            : pending > 0
            ? ParentTone.warning
            : ParentTone.neutral,
        onTap: hasHub ? () => _openHomework(context, data) : null,
      ),
    ];
  }

  // Điểm TB lấy từ phân tích của Trang chủ (cùng con); chưa có → null
  static double? _averageScore(BuildContext context, String childId) {
    final home = context.select<ParentHomeBloc?, ParentHomeState?>(
      (b) => b?.state,
    );
    if (home is! ParentHomeSuccess ||
        home.analyticsStatus != HomeSectionStatus.success) {
      return null;
    }
    for (final a in home.analyticsList) {
      if (a.childId == childId) return a.averageScore;
    }
    return null;
  }

  List<Widget> _sections(BuildContext context, ParentLearningHubData data) {
    final l10n = AppLocalizations.of(context)!;
    final hasClass = data.activeClassCount > 0 || data.classes.isNotEmpty;
    final hasCourses = data.courses.isNotEmpty;
    final hasReview = data.awaitingReviewHomeworkCount > 0;
    // Mục không có dữ liệu → ẩn cả tiêu đề
    final hasInsights = data.newInsightsCount > 0 || hasClass || hasCourses;
    final topic = data.recommendedTopic?.trim();
    final pending = data.pendingHomeworkCount;
    final overdue = data.overdueHomeworkCount;
    return [
      if (hasClass) ...[
        ParentSectionHeader(l10n.parentLearnSectionClasses),
        ParentStatusRows(children: _classRows(context, data)),
        ParentSectionHeader(l10n.parentLearnSectionHomework),
        ParentStatusRows(
          children: [
            ParentStatusRow(
              key: const Key('parent_learning_homework'),
              title: pending > 0
                  ? l10n.parentLearnHomeworkNotSubmitted(pending)
                  : l10n.parentLearningNoPendingHomework,
              subtitle: overdue > 0
                  ? l10n.parentLearnHomeworkOverdue(overdue)
                  : null,
              tone: overdue > 0
                  ? ParentTone.danger
                  : pending > 0
                  ? ParentTone.warning
                  : ParentTone.success,
              onTap: () => _openHomework(context, data),
            ),
            if (hasReview)
              ParentStatusRow(
                key: const Key('parent_learning_homework_review'),
                title: l10n.parentLearnHomeworkAwaitingReview(
                  data.awaitingReviewHomeworkCount,
                ),
                subtitle: l10n.parentLearnHomeworkAwaitingReviewHint,
                tone: ParentTone.warning,
                onTap: () => _openHomework(context, data),
              ),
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
      if (hasCourses) ...[
        ParentSectionHeader(l10n.parentLearnSectionCourses),
        ParentStatusRows(
          children: [
            // Khoá đang học (chưa xong) lên đầu, tiến độ thấp trước
            for (final c in [
              ...data.courses,
            ]..sort((a, b) => a.progress.compareTo(b.progress)))
              _CourseRow(
                key: Key('parent_learning_course_${c.id}'),
                course: c,
                onTap: () => _openProgress(context, data),
              ),
          ],
        ),
      ],
      // Đánh giá AI sau từng buổi + lịch live của con
      if (hasClass || hasCourses) ...[
        ParentSectionHeader(l10n.parentLearnSectionSessions),
        ParentStatusRows(
          children: [
            ParentStatusRow(
              key: const Key('parent_learning_session_evals'),
              title: l10n.parentEvalListTitle,
              subtitle: l10n.parentLearnSessionEvalsHint,
              tone: ParentTone.info,
              onTap: () => _push(
                context,
                (_) => ParentSessionEvaluationsScreen(childId: data.childId),
              ),
            ),
            ParentStatusRow(
              key: const Key('parent_learning_live_sessions'),
              title: l10n.parentLiveTitle,
              subtitle: l10n.parentLearnLiveHint,
              tone: ParentTone.info,
              onTap: () => _push(
                context,
                (_) => ParentChildLiveSessionsScreen(childId: data.childId),
              ),
            ),
          ],
        ),
      ],
      if (hasInsights) ...[
        ParentSectionHeader(l10n.parentLearnSectionInsights),
        ParentStatusRow(
          key: const Key('parent_learning_insights'),
          title: l10n.parentDrawerInsights,
          subtitle: data.newInsightsCount > 0
              ? l10n.parentLearningNewInsights(data.newInsightsCount)
              : null,
          tone: data.newInsightsCount > 0
              ? ParentTone.info
              : ParentTone.neutral,
          onTap: () => openParentInsights(context),
        ),
        _InsightShortcuts(
          onOpen: (tab) => openParentInsights(context, initialTab: tab),
        ),
      ],
      if (hasClass && topic != null && topic.isNotEmpty) ...[
        ParentSectionHeader(
          l10n.parentLearnSectionSuggestions,
          actionLabel: l10n.parentLearnSeeMore,
          onAction: () => _openRecommended(context, data),
        ),
        ParentStatusRow(
          key: const Key('parent_learning_suggestion'),
          title: topic,
          tone: ParentTone.info,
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
        ParentStatusRow(
          title: data.activeClassNames.isEmpty
              ? l10n.parentLearningClassCount(data.activeClassCount)
              : data.activeClassNames.join(', '),
          tone: ParentTone.info,
          onTap: () => _openClass(context, data, null),
        ),
      ];
    }
    return [
      for (final c in data.classes)
        ParentStatusRow(
          title: c.name.isEmpty ? l10n.parentClassDefaultName : c.name,
          // Lịch cố định nằm ở Chi tiết lớp; dòng này chỉ giữ giáo viên
          subtitle: c.teacherName,
          tone: ParentTone.info,
          onTap: () => _openClass(context, data, c.id),
        ),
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

/// Một khoá: vạch trái + tên + thanh tiến độ mảnh của riêng khoá đó.
class _CourseRow extends StatelessWidget {
  const _CourseRow({super.key, required this.course, required this.onTap});

  final ParentLearningHubCourse course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = course.progress >= 1 ? ParentTone.success : ParentTone.info;
    final tt = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: kParentSectionHPadding,
          vertical: 10,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: tone.barColor(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      course.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodyMedium?.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    LearningProgressLine(value: course.progress),
                  ],
                ),
              ),
            ],
          ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: kParentSectionHPadding - AppSpacing.sm,
      ),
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
