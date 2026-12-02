import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/achievement/achievement_bloc.dart';
import 'package:study/features/student/bloc/achievement/achievement_event.dart';
import 'package:study/features/student/bloc/achievement/achievement_state.dart';
import 'package:study/features/student/presentation/achievement/widgets/widgets.dart';
import 'package:study/features/student/presentation/widgets/student_tab_header.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class AchievementScreen extends StatefulWidget {
  const AchievementScreen({super.key});

  @override
  State<AchievementScreen> createState() => _AchievementScreenState();
}

class _AchievementScreenState extends State<AchievementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AchievementBloc>().add(const AchievementStarted());
    });
  }

  void _reload() =>
      context.read<AchievementBloc>().add(const AchievementStarted());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: BlocBuilder<AchievementBloc, AchievementState>(
        builder: (context, state) {
          final header = StudentTabHeader(
            title: l10n.studentNavAchievements,
            bottom: state is AchievementSuccess
                ? StatPills(items: _pills(l10n, state))
                : null,
          );
          return switch (state) {
            AchievementInitial() || AchievementInProgress() => Column(
              children: [
                header,
                const Expanded(child: _LoadingBody()),
              ],
            ),
            // Không in message server (có thể là chữ kỹ thuật)
            AchievementFailure() => Column(
              children: [
                header,
                Expanded(
                  child: AppStateView(
                    icon: Icons.sync_problem_rounded,
                    title: l10n.studentW2AchievementLoadFailed,
                    actionLabel: l10n.tryAgainButton,
                    onAction: _reload,
                    isError: true,
                  ),
                ),
              ],
            ),
            AchievementSuccess() => _buildContent(context, state, header),
          };
        },
      ),
    );
  }

  List<StatPillItem> _pills(AppLocalizations l10n, AchievementSuccess state) {
    final s = state.stats;
    final hours = s.totalStudyHours;
    return [
      StatPillItem(
        icon: Icons.local_fire_department_rounded,
        value: l10n.studentAchievementPodStreakValue(s.streakDays),
        label: l10n.studentAchievementPodStreakLabel,
      ),
      StatPillItem(
        value: l10n.studentAchievementPodHoursValue(
          hours.toStringAsFixed(hours.truncateToDouble() == hours ? 0 : 1),
        ),
        label: l10n.studentAchievementPodHoursLabel,
      ),
      StatPillItem(
        value: l10n.studentAchievementPodLessonsValue(s.completedLessons),
        label: l10n.studentAchievementPodLessonsLabel,
      ),
    ];
  }

  Widget _buildContent(
    BuildContext context,
    AchievementSuccess state,
    Widget header,
  ) {
    const gap = SliverToBoxAdapter(child: AppSpacing.vGap16);
    Widget pad(Widget child) => SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      sliver: SliverToBoxAdapter(child: child),
    );
    return RefreshIndicator(
      onRefresh: () async {
        _reload();
        await Future<void>.delayed(const Duration(milliseconds: 600));
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: header),
          gap,
          pad(
            AchievementLevelCard(
              stats: state.stats,
              earnedBadgesCount: state.earnedBadges.length,
            ),
          ),
          gap,
          pad(const AchievementShortcuts()),
          gap,
          pad(
            state.badgesFailure != null
                ? _BadgesLoadError(onRetry: _reload)
                : RecentBadges(badges: state.earnedBadges),
          ),
          if (state.certificates.isNotEmpty) ...[
            gap,
            pad(CertificateRows(certificates: state.certificates)),
          ],
          gap,
          pad(ContributionGrid(contributionData: state.contributions)),
          gap,
          pad(LearningTrendChart(stats: state.stats)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.hero)),
        ],
      ),
    );
  }
}

/// Skeleton khi tải: thẻ cấp độ + vài dòng.
class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.paddingLg,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        const AppSkeleton(height: 180, radius: AppRadius.lg),
        AppSpacing.vGap24,
        for (var i = 0; i < 4; i++) ...[
          const Row(
            children: [
              AppSkeleton(width: 40, height: 40, radius: AppRadius.md),
              AppSpacing.hGap12,
              Expanded(child: AppSkeleton(height: 14)),
            ],
          ),
          AppSpacing.vGap16,
        ],
      ],
    );
  }
}

/// Phần huy hiệu tải lỗi; các phần khác vẫn hiển thị
class _BadgesLoadError extends StatelessWidget {
  const _BadgesLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionTitle(l10n.recentBadges),
          AppListRow(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            leading: const ToneIcon(
              Icons.error_outline_rounded,
              tone: AchTone.error,
            ),
            title: l10n.studentAchievementBadgesLoadFailed,
            trailing: TextButton(
              onPressed: onRetry,
              child: Text(l10n.tryAgainButton),
            ),
          ),
        ],
      ),
    );
  }
}
