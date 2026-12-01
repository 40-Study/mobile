import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_event.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_state.dart';
import 'package:study/features/parent/data/models/parent_learning_hub_data.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/home/widgets/parent_no_child_view.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_screen.dart';
import 'package:study/features/parent/presentation/learning/insights/parent_learning_insights_screen.dart';
import 'package:study/features/parent/presentation/learning/progress/parent_progress_screen.dart';
import 'package:study/features/parent/presentation/learning/recommended_courses/parent_recommended_courses_screen.dart';
import 'package:study/features/parent/presentation/learning/widgets/learning_hub_navigation_card.dart';
import 'package:study/features/parent/presentation/widgets/widgets.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Màn hình chính của Tab Học tập dành cho Phụ huynh (Learning Root Hub).
///
/// Phân hệ điều hướng trung tâm dẫn vào 5 khối chức năng cốt lõi:
/// 1. Insights / Phân tích (Báo cáo sư phạm 3 bước, xu hướng học tập)
/// 2. Lớp học (Tiến độ lớp, giáo viên, lộ trình buổi học)
/// 3. Bài tập về nhà (Danh sách bài tập nộp đúng hạn, cảnh báo quá hạn)
/// 4. Tiến độ khóa học (% hoàn thành học phần theo thời gian)
/// 5. Gợi ý cho con (Khóa học và chuyên đề bổ trợ cá nhân hoá do AI đề xuất)
class ParentLearningScreen extends StatefulWidget {
  const ParentLearningScreen({
    super.key,
    this.onNavigateToProfile,
    this.hasUnreadNotifications = false,
    this.onNotificationTap,
  });

  final VoidCallback? onNavigateToProfile;
  // Shell truyền unread từ server + handler để refresh badge khi quay lại
  final bool hasUnreadNotifications;
  final VoidCallback? onNotificationTap;

  @override
  State<ParentLearningScreen> createState() => _ParentLearningScreenState();
}

class _ParentLearningScreenState extends State<ParentLearningScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ParentLearningBloc>().add(const ParentLearningStarted());
  }

  @override
  Widget build(BuildContext context) {
    return _LearningView(
      onNavigateToProfile: widget.onNavigateToProfile,
      hasUnreadNotifications: widget.hasUnreadNotifications,
      onNotificationTap: widget.onNotificationTap,
    );
  }
}

class _LearningView extends StatelessWidget {
  const _LearningView({
    this.onNavigateToProfile,
    this.hasUnreadNotifications = false,
    this.onNotificationTap,
  });

  final VoidCallback? onNavigateToProfile;
  final bool hasUnreadNotifications;
  final VoidCallback? onNotificationTap;

  void _openManageChildren(BuildContext context) => openManageChildren(context);

  void _openNotifications(BuildContext context) {
    final onTap = onNotificationTap;
    if (onTap != null) return onTap();
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const NotificationScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final surfaceBg = Color.alphaBlend(
      cs.primary.withValues(
        alpha: Theme.of(context).brightness == Brightness.light ? 0.045 : 0.065,
      ),
      cs.surfaceContainer,
    );

    return Scaffold(
      backgroundColor: surfaceBg,
      body: SafeArea(
        child: BlocBuilder<ParentLearningBloc, ParentLearningState>(
          builder: (context, state) {
            if (state.isLoading && state.children.isEmpty) {
              return const _LearningLoading();
            }

            if (state.isFailure && state.children.isEmpty) {
              return _LearningError(
                message: AppLocalizations.of(context)!.parentLearningLoadFailed,
                onRetry: () => context.read<ParentLearningBloc>().add(
                  const ParentLearningRefreshed(),
                ),
              );
            }

            final hasChildren = state.children.isNotEmpty;

            if (!hasChildren) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<ParentLearningBloc>().add(
                    const ParentLearningRefreshed(),
                  );
                },
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    ParentAppHeader(
                      icon: Icons.school_rounded,
                      categoryLabel: l10n.parentLearningCategory,
                      title: l10n.parentLearningTitle,
                      hasUnreadNotifications: hasUnreadNotifications,
                      onNotificationTap: () => _openNotifications(context),
                      onAvatarTap: onNavigateToProfile,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: 24,
                      ),
                      child: ParentNoChildView(
                        onLinkChild: () => _openManageChildren(context),
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<ParentLearningBloc>().add(
                  const ParentLearningRefreshed(),
                );
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // 1. Header chuẩn đồng bộ với Trang chủ và Lịch
                  SliverToBoxAdapter(
                    child: ParentAppHeader(
                      icon: Icons.school_rounded,
                      categoryLabel: l10n.parentLearningCategory,
                      title: l10n.parentLearningTitle,
                      hasUnreadNotifications: hasUnreadNotifications,
                      onNotificationTap: () => _openNotifications(context),
                      onAvatarTap: onNavigateToProfile,
                    ),
                  ),

                  // 2. GHIM THANH CHỌN CON (Sticky Pinned Header)
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: PinnedFamilyScopeHeaderDelegate(
                      backgroundColor: surfaceBg,
                      height: 64,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: FamilyScopeSelector(
                          children: state.children,
                          selectedChildId: state.selectedChildId,
                          showAllOption: false,
                          compactEmpty: true,
                          onSelected: (childId) {
                            if (childId != null) {
                              context.read<ParentLearningBloc>().add(
                                ParentLearningChildSelected(childId),
                              );
                            }
                          },
                          onLinkChild: () => _openManageChildren(context),
                        ),
                      ),
                    ),
                  ),

                  // Refresh lỗi nhưng còn data cũ -> báo lỗi + retry
                  if (state.isFailure)
                    SliverToBoxAdapter(
                      child: _LearningInlineError(
                        message: AppLocalizations.of(
                          context,
                        )!.parentLearningLoadFailed,
                        onRetry: () => context.read<ParentLearningBloc>().add(
                          const ParentLearningRefreshed(),
                        ),
                      ),
                    ),

                  // 3. Nội dung 5 Navigation Cards (cho con đang chọn)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                      child: _buildSingleChildSections(
                        context,
                        state.hubData ??
                            ParentLearningHubData(
                              childId: state.selectedChildId ?? '',
                              childName: state.activeChild?.name ?? 'Con',
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Hiển thị 5 thẻ điều hướng cho một con cụ thể
  Widget _buildSingleChildSections(
    BuildContext context,
    ParentLearningHubData data,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final hasClass = data.activeClassCount > 0;
    final progress = data.courseProgressPercent;

    return Column(
      children: [
        // Card 1: Insights / Phân tích
        LearningHubNavigationCard(
          icon: Icons.trending_up_rounded,
          iconColor: const Color(0xFF2563EB),
          iconBgColor: const Color(0xFFEFF6FF),
          title: l10n.parentLearningInsightsCardTitle,
          subtitle: data.newInsightsCount > 0
              ? l10n.parentLearningInsightsCardSubtitle
              : l10n.parentLearningInsightsCardEmpty,
          extraContent: data.newInsightsCount > 0
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF16A34A),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.parentLearningNewInsights(data.newInsightsCount),
                        style: textTheme.labelMedium?.copyWith(
                          color: const Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                )
              : null,
          onTap: () => _openLearningInsights(context, data),
        ),
        const SizedBox(height: 14),

        // Card 2: Lớp học
        LearningHubNavigationCard(
          icon: Icons.menu_book_rounded,
          iconColor: const Color(0xFF0284C7),
          iconBgColor: const Color(0xFFE0F2FE),
          title: l10n.classes,
          // Số lớp thật từ /classes.total, không phải số khóa ghi danh
          inlineBadgeText: hasClass
              ? AppLocalizations.of(
                  context,
                )!.parentLearningClassCount(data.activeClassCount)
              : null,
          inlineBadgeBgColor: const Color(0xFFE0F2FE),
          inlineBadgeTextColor: const Color(0xFF0369A1),
          subtitle: hasClass
              ? AppLocalizations.of(context)!.parentLearningFollowClasses
              : AppLocalizations.of(context)!.parentLearningNoClasses,
          extraContent: data.activeClassNames.isNotEmpty
              ? Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0284C7),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        data.activeClassNames.join(', '),
                        style: textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF0F172A),
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              : null,
          onTap: () => _openClassDetail(context, data),
        ),
        const SizedBox(height: 14),

        // Card 3: Bài tập về nhà
        LearningHubNavigationCard(
          icon: Icons.assignment_outlined,
          iconColor: const Color(0xFFD97706),
          iconBgColor: const Color(0xFFFFFBEB),
          title: l10n.parentHomeworkTitle,
          subtitle: data.pendingHomeworkCount > 0
              ? l10n.parentLearningPendingHomework(data.pendingHomeworkCount)
              : l10n.parentLearningNoPendingHomework,
          extraContent: data.overdueHomeworkCount > 0
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('⚠️', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 4),
                      Text(
                        l10n.parentLearningOverdueSoon(
                          data.overdueHomeworkCount,
                        ),
                        style: textTheme.labelMedium?.copyWith(
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                    ],
                  ),
                )
              : null,
          onTap: () => _openHomeworkList(context, data),
        ),
        const SizedBox(height: 14),

        // Card 4: Tiến độ khóa học
        LearningHubNavigationCard(
          icon: Icons.bar_chart_rounded,
          iconColor: const Color(0xFF7C3AED),
          iconBgColor: const Color(0xFFF5F3FF),
          title: l10n.parentCourseProgressLabel,
          // TB progress_percent các khóa, không phải tỷ lệ khóa hoàn thành
          subtitle: progress != null
              ? AppLocalizations.of(
                  context,
                )!.parentLearningAverageProgress((progress * 100).round())
              : l10n.parentLearningNoCourseProgress,
          extraContent: progress != null
              ? Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          backgroundColor: const Color(0xFFF1F5F9),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF7C3AED),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${(progress * 100).round()}%',
                      style: textTheme.titleSmall?.copyWith(
                        color: const Color(0xFF7C3AED),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              : null,
          onTap: () => _openProgressOverview(context, data),
        ),
        const SizedBox(height: 14),

        // Card 5: Gợi ý cho con
        LearningHubNavigationCard(
          icon: Icons.auto_awesome_rounded,
          iconColor: const Color(0xFFDB2777),
          iconBgColor: const Color(0xFFFDF2F8),
          title: l10n.parentLearningSuggestionsFor(data.childName),
          inlineBadgeText: data.recommendedTopic != null
              ? l10n.parentLearningAiSuggested
              : null,
          inlineBadgeBgColor: const Color(0xFFFCE7F3),
          inlineBadgeTextColor: const Color(0xFFBE185D),
          subtitle:
              data.recommendedTopic ?? l10n.parentLearningNoSuggestedTopic,
          onTap: () => _openRecommendedCourses(context, data),
        ),
      ],
    );
  }

  // ===================== NAVIGATION HELPERS =====================

  void _openLearningInsights(BuildContext context, ParentLearningHubData data) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ParentLearningInsightsScreen(
          childId: data.childId,
          childName: data.childName,
          onNavigateToRecommendations: () {
            Navigator.pop(context);
            _openRecommendedCourses(context, data);
          },
        ),
      ),
    );
  }

  Future<void> _openClassDetail(
    BuildContext context,
    ParentLearningHubData data,
  ) async {
    final classes = data.classes;
    var classId = classes.isEmpty ? null : classes.first.id;
    // Nhiều lớp => cho phụ huynh chọn lớp trước khi mở chi tiết
    if (classes.length > 1) {
      classId = await showModalBottomSheet<String>(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: Text(
                  AppLocalizations.of(sheetContext)!.parentLearningPickClass,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              for (final c in classes)
                ListTile(
                  leading: const Icon(Icons.menu_book_rounded),
                  title: Text(c.name),
                  subtitle: c.scheduleSummary == null
                      ? null
                      : Text(c.scheduleSummary!),
                  onTap: () => Navigator.of(sheetContext).pop(c.id),
                ),
            ],
          ),
        ),
      );
      if (classId == null) return;
    }
    if (!context.mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => classId == null && data.activeClassNames.isNotEmpty
            // Preview: hub mẫu không có classId => giữ lớp mẫu mặc định
            ? ParentClassDetailScreen(
                childId: data.childId,
                childName: data.childName,
              )
            : ParentClassDetailScreen(
                classId: classId ?? '',
                childId: data.childId,
                childName: data.childName,
              ),
      ),
    );
  }

  void _openHomeworkList(BuildContext context, ParentLearningHubData data) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ParentHomeworkScreen(initialChildId: data.childId),
      ),
    );
  }

  void _openProgressOverview(BuildContext context, ParentLearningHubData data) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ParentProgressScreen(initialChildId: data.childId),
      ),
    );
  }

  void _openRecommendedCourses(
    BuildContext context,
    ParentLearningHubData data,
  ) {
    final l10n = AppLocalizations.of(context)!;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ParentRecommendedCoursesScreen(
          childId: data.childId,
          childName: data.childName,
          className: data.className?.isNotEmpty == true
              ? data.className!
              : l10n.classes,
        ),
      ),
    );
  }
}

class _LearningLoading extends StatelessWidget {
  const _LearningLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class _LearningInlineError extends StatelessWidget {
  const _LearningInlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: Color(0xFFDC2626),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: textTheme.labelMedium?.copyWith(
                color: const Color(0xFFB91C1C),
              ),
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

class _LearningError extends StatelessWidget {
  const _LearningError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.paddingXl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: Color(0xFFDC2626),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(AppLocalizations.of(context)!.tryAgainButton),
            ),
          ],
        ),
      ),
    );
  }
}
