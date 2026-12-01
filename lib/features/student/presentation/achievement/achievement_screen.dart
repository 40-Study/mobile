import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/achievement/achievement_bloc.dart';
import 'package:study/features/student/bloc/achievement/achievement_event.dart';
import 'package:study/features/student/bloc/achievement/achievement_state.dart';
import 'package:study/features/student/presentation/achievement/widgets/widgets.dart';
import 'package:study/features/student/presentation/widgets/widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.surfaceBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            StudentAppHeader(
              categoryLabel: AppLocalizations.of(
                context,
              )!.studentW2AchievementHeaderLabel,
              title: AppLocalizations.of(
                context,
              )!.studentW2AchievementHeaderTitle,
              icon: Icons.emoji_events_rounded,
              iconBackgroundColor: const Color(0xFFFEF3C7),
              iconColor: const Color(0xFFD97706),
              iconBorderColor: Color(0xFFFDE68A),
              showNotification: false,
              showAvatar: false,
            ),
            Expanded(
              child: BlocBuilder<AchievementBloc, AchievementState>(
                builder: (context, state) {
                  return switch (state) {
                    AchievementInitial() ||
                    AchievementInProgress() => const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    AchievementFailure(:final message) => _buildError(
                      context,
                      message,
                    ),
                    AchievementSuccess() => _buildContent(context, state),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: AppSpacing.paddingScreenAll,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: cs.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.sync_problem, color: cs.onErrorContainer),
            ),
            AppSpacing.vGap16,
            Text(
              AppLocalizations.of(context)!.studentW2AchievementLoadFailed,
              style: tt.titleMedium,
              textAlign: TextAlign.center,
            ),
            AppSpacing.vGap4,
            Text(
              message,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            AppSpacing.vGap16,
            FilledButton.icon(
              onPressed: () => context.read<AchievementBloc>().add(
                const AchievementStarted(),
              ),
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context)!.tryAgainButton),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, AchievementSuccess state) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<AchievementBloc>().add(const AchievementStarted());
        await Future<void>.delayed(const Duration(milliseconds: 600));
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.md,
          AppSpacing.screenPadding,
          AppSpacing.xxl,
        ),
        children: [
          AcademicLevelRoadmap(
            stats: state.stats,
            earnedBadgesCount: state.earnedBadges.length,
            totalBadgesCount: state.badges.length,
          ),
          AppSpacing.vGap24,
          if (state.badgesFailure != null)
            _BadgesLoadError(
              onRetry: () => context.read<AchievementBloc>().add(
                const AchievementStarted(),
              ),
            )
          else
            RecentBadges(badges: state.earnedBadges),
          AppSpacing.vGap24,
          if (state.certificates.isNotEmpty) ...[
            CertificateCarousel(certificates: state.certificates),
            AppSpacing.vGap24,
          ],
          ContributionGrid(contributionData: state.contributions),
          AppSpacing.vGap24,
          LearningTrendChart(stats: state.stats),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

/// Phần huy hiệu tải lỗi; các phần khác vẫn hiển thị
class _BadgesLoadError extends StatelessWidget {
  const _BadgesLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: cs.error),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.studentAchievementBadgesLoadFailed)),
          TextButton(onPressed: onRetry, child: Text(l10n.tryAgainButton)),
        ],
      ),
    );
  }
}
