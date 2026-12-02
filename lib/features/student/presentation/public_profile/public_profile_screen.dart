import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/features/student/presentation/friends/friend_relationship_button.dart';
import 'package:study/features/student/presentation/friends/open_friends.dart';
import 'package:study/features/student/presentation/messages/open_messages.dart';
import 'package:study/features/student/presentation/public_profile/public_profile_widgets.dart';
import 'package:study/features/student/presentation/public_profile/weekly_study_chart.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/widgets/cached_avatar.dart';

class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<
      PublicProfileCubit,
      PublicLookupState<StudentPublicProfile>
    >(
      builder: (context, state) {
        final profile = state.status == PublicLookupStatus.success
            ? state.data
            : null;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.studentPublicProfileTitle)),
          body: switch (state.status) {
            PublicLookupStatus.initial ||
            PublicLookupStatus.loading => const _ProfileSkeleton(),
            PublicLookupStatus.failure => Center(
              child: SingleChildScrollView(
                child: PublicLookupError(
                  message:
                      state.failure is ServerFailure &&
                          (state.failure as ServerFailure).statusCode == 404
                      ? l10n.studentPublicProfileNotFound
                      : publicLookupFailureText(l10n, state.failure),
                  onRetry: () =>
                      context.read<PublicProfileCubit>().load(userId),
                ),
              ),
            ),
            PublicLookupStatus.success => _ProfileContent(profile: state.data!),
            PublicLookupStatus.invalidInput => AppStateView(
              icon: Icons.person_off_outlined,
              title: l10n.studentPublicProfileNotFound,
            ),
          },
          bottomNavigationBar: profile == null
              ? null
              : _FriendFoot(userId: userId, name: profile.name),
        );
      },
    );
  }
}

/// Kết bạn / nhắn tin ở foot: chỉ học viên dùng được (khớp web).
class _FriendFoot extends StatelessWidget {
  const _FriendFoot({required this.userId, required this.name});

  final String userId;
  final String name;

  @override
  Widget build(BuildContext context) {
    if (!friendsAvailableIn(context)) return const SizedBox.shrink();
    // Hồ sơ của chính mình → không hiện foot rỗng
    final auth = context.read<AuthBloc?>()?.state;
    if (auth is AuthAuthenticated && auth.user.id == userId) {
      return const SizedBox.shrink();
    }
    return CommunityFootBar(
      children: [
        FriendRelationshipButton(
          userId: userId,
          displayName: name,
          onMessageTap: () => openDirectConversation(context, userId),
        ),
      ],
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          AppSkeleton(width: 80, height: 80, radius: AppRadius.full),
          SizedBox(height: AppSpacing.md),
          AppSkeleton(width: 180, height: 20),
          SizedBox(height: AppSpacing.sm),
          AppSkeleton(width: 120, height: 14),
          SizedBox(height: AppSpacing.xl),
          AppSkeleton(height: 56),
          SizedBox(height: AppSpacing.xl),
          AppSkeleton(height: 120),
        ],
      ),
    );
  }
}

enum _Section { achievements, courses, activity }

class _ProfileContent extends StatefulWidget {
  const _ProfileContent({required this.profile});

  final StudentPublicProfile profile;

  @override
  State<_ProfileContent> createState() => _ProfileContentState();
}

class _ProfileContentState extends State<_ProfileContent> {
  final _jump = SectionJumpController();

  @override
  void dispose() {
    _jump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final profile = widget.profile;
    final stats = profile.stats;

    final hero = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        children: [
          CachedAvatar(name: profile.name, radius: 40),
          const SizedBox(height: AppSpacing.md),
          Text(
            profile.name,
            style: tt.headlineSmall,
            textAlign: TextAlign.center,
          ),
          if (!profile.isPrivate)
            if (profile.joinedAt case final date?)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  l10n.studentPublicProfileJoined(
                    publicProfileDate(context, date),
                  ),
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ),
        ],
      ),
    );

    if (profile.isPrivate) {
      return ListView(
        children: [
          hero,
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: CommunityNoteBox(
              icon: Icons.lock_outline_rounded,
              text: l10n.studentPublicProfilePrivate,
            ),
          ),
        ],
      );
    }

    final sections = <_Section, String>{
      _Section.achievements: l10n.studentPublicProfileAchievements,
      _Section.courses: l10n.studentPublicProfileCourses,
      if (profile.activity.isNotEmpty)
        _Section.activity: l10n.studentPublicProfileActivity,
    };

    return CustomScrollView(
      controller: _jump.scroll,
      slivers: [
        SliverToBoxAdapter(child: hero),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              0,
            ),
            child: stats == null
                ? Text(
                    l10n.studentPublicProfileEmpty,
                    textAlign: TextAlign.center,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  )
                : _StatGrid(
                    stats: [
                      if (stats.level case final value?)
                        (
                          l10n.studentPublicProfileLevel,
                          switch (stats.levelProgress) {
                            final progress? =>
                              l10n.studentPublicProfileLevelValue(
                                value,
                                progress,
                              ),
                            null => '$value',
                          },
                        ),
                      if (stats.points case final value?)
                        (l10n.studentPublicProfilePoints, '$value'),
                      if (stats.streak case final value?)
                        (l10n.studentPublicProfileStreak, '$value'),
                      if (stats.courses case final value?)
                        (l10n.studentPublicProfileCourseCount, '$value'),
                    ],
                  ),
          ),
        ),
        // Hồ sơ rút gọn trả [] → ẩn biểu đồ
        if (stats != null && stats.weeklyStudyMinutes.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: WeeklyStudyMinutesChart(minutes: stats.weeklyStudyMinutes),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
        // Tab dính chỉ cuộn tới mục, các mục vẫn xếp chồng
        SectionJumpHeader(
          controller: _jump,
          ids: sections.keys.toList(),
          labels: sections.values.toList(),
        ),
        SliverToBoxAdapter(
          child: KeyedSubtree(
            key: _jump.keyOf(_Section.achievements),
            child: _Entries(
              title: l10n.studentPublicProfileAchievements,
              entries: profile.achievements,
              icon: Icons.emoji_events_outlined,
              warm: true,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: KeyedSubtree(
            key: _jump.keyOf(_Section.courses),
            child: _Entries(
              title: l10n.studentPublicProfileCourses,
              entries: profile.courses,
              icon: Icons.school_outlined,
            ),
          ),
        ),
        if (profile.activity.isNotEmpty)
          SliverToBoxAdapter(
            child: KeyedSubtree(
              key: _jump.keyOf(_Section.activity),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CommunitySectionTitle(l10n.studentPublicProfileActivity),
                  for (final (i, item) in profile.activity.indexed) ...[
                    if (i > 0) const CommunityRowDivider(indent: 68),
                    AppListRow(
                      leading: AppIconBadge(
                        Icons.calendar_today_outlined,
                        color: cs.onSurfaceVariant,
                        background: cs.surfaceContainerHigh,
                      ),
                      title: publicProfileDate(context, item.date),
                      subtitle: l10n.studentPublicProfileActivityCount(
                        item.count,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
      ],
    );
  }
}

/// Lưới 2 cột số liệu; giữ nguyên chuỗi "Nhãn: giá trị", giá trị in đậm.
class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats});

  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    Widget cell((String, String) stat) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '${stat.$1}: ',
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            TextSpan(text: stat.$2, style: tt.titleMedium),
          ],
        ),
      ),
    );
    final rows = <Widget>[];
    for (var i = 0; i < stats.length; i += 2) {
      if (i > 0) rows.add(Divider(height: 1, color: cs.outlineVariant));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cell(stats[i])),
              VerticalDivider(
                width: AppSpacing.lg + 1,
                color: cs.outlineVariant,
              ),
              Expanded(
                child: i + 1 < stats.length
                    ? cell(stats[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _Entries extends StatelessWidget {
  const _Entries({
    required this.title,
    required this.entries,
    required this.icon,
    this.warm = false,
  });
  final String title;
  final List<PublicProfileEntry> entries;
  final IconData icon;
  final bool warm;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommunitySectionTitle(title),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              AppLocalizations.of(context)!.studentPublicProfileEmpty,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          )
        else
          for (final (i, entry) in entries.indexed) ...[
            if (i > 0) const CommunityRowDivider(indent: 68),
            AppListRow(
              leading: AppIconBadge(
                icon,
                color: warm ? tokens.streak : null,
                background: warm ? tokens.streakContainer : null,
              ),
              title: entry.title,
              subtitle: entry.date == null
                  ? null
                  : publicProfileDate(context, entry.date!),
            ),
          ],
      ],
    );
  }
}
