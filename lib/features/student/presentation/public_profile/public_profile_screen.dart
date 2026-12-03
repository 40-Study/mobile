import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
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
import 'package:study/features/student/presentation/report/report_sheet.dart';
import 'package:study/features/student/presentation/wallet/coins/open_coins.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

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
          appBar: AppBar(
            title: Text(l10n.studentPublicProfileTitle),
            actions: [
              if (profile != null && !_isSelf(context, userId))
                ReportMenuButton(
                  key: const Key('public-profile-report'),
                  type: ReportTargetType.user,
                  id: userId,
                ),
            ],
          ),
          body: switch (state.status) {
            PublicLookupStatus.initial ||
            PublicLookupStatus.loading => const _ProfileSkeleton(),
            PublicLookupStatus.failure => _ScrollableState(
              child: switch (state.failure) {
                ServerFailure(statusCode: 404) => AppStateView(
                  icon: Icons.person_off_outlined,
                  title: l10n.studentPublicProfileNotFound,
                  actionLabel: l10n.tryAgainButton,
                  onAction: () =>
                      context.read<PublicProfileCubit>().load(userId),
                ),
                final failure => AppStateView(
                  icon: Icons.cloud_off_rounded,
                  title: publicLookupFailureText(l10n, failure),
                  actionLabel: l10n.tryAgainButton,
                  onAction: () =>
                      context.read<PublicProfileCubit>().load(userId),
                  isError: true,
                ),
              },
            ),
            PublicLookupStatus.success => _ProfileContent(profile: state.data!),
            PublicLookupStatus.invalidInput => _ScrollableState(
              child: AppStateView(
                icon: Icons.person_off_outlined,
                title: l10n.studentPublicProfileNotFound,
              ),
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

// Hồ sơ của chính mình → không báo cáo
bool _isSelf(BuildContext context, String userId) {
  final auth = context.read<AuthBloc?>()?.state;
  return auth is AuthAuthenticated && auth.user.id == userId;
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
          onGiftTap: () => openCoinGift(
            context,
            receiver: CoinGiftReceiver(id: userId, name: name),
          ),
        ),
      ],
    );
  }
}

/// Trạng thái lỗi / không tìm thấy vẫn cuộn được khi chữ to, màn thấp.
class _ScrollableState extends StatelessWidget {
  const _ScrollableState({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Center(child: SingleChildScrollView(child: child));
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeleton(width: 180, height: 24),
                    SizedBox(height: AppSpacing.sm),
                    AppSkeleton(width: 120, height: 12),
                  ],
                ),
              ),
              AppSkeleton(width: 64, height: 64, radius: AppRadius.full),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          AppSkeleton(width: 240, height: 14),
          SizedBox(height: AppSpacing.lg),
          AppSkeleton(height: 4),
          SizedBox(height: AppSpacing.xl),
          AppSkeleton(height: 40),
          SizedBox(height: AppSpacing.lg),
          AppSkeleton(height: 120),
        ],
      ),
    );
  }
}

class _ProfileContent extends StatefulWidget {
  const _ProfileContent({required this.profile});

  final StudentPublicProfile profile;

  @override
  State<_ProfileContent> createState() => _ProfileContentState();
}

class _ProfileContentState extends State<_ProfileContent>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this)
    ..addListener(_onTab);

  void _onTab() {
    if (!_tabs.indexIsChanging) setState(() {});
  }

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTab)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final profile = widget.profile;
    final stats = profile.stats;

    final header = _ProfileHeader(profile: profile);

    if (profile.isPrivate) {
      return ListView(
        children: [
          header,
          AppStateView(
            icon: Icons.lock_outline_rounded,
            title: l10n.studentPublicProfilePrivate,
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        header,
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: stats == null
              ? Text(
                  l10n.studentPublicProfileEmpty,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                )
              : _StatLine(stats: stats),
        ),
        if (stats?.level case final level?)
          if (stats?.levelProgress case final progress?)
            _LevelBar(level: level, progress: progress),
        const SizedBox(height: AppSpacing.md),
        TabBar(
          controller: _tabs,
          labelColor: cs.onSurface,
          unselectedLabelColor: cs.onSurfaceVariant,
          indicatorColor: cs.onSurface,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: cs.outlineVariant,
          labelStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          unselectedLabelStyle: tt.labelLarge,
          tabs: [
            Tab(text: l10n.studentPublicProfileTabAchievements),
            Tab(text: l10n.studentPublicProfileTabCourses),
            Tab(text: l10n.studentPublicProfileTabActivity),
          ],
        ),
        switch (_tabs.index) {
          0 => _Entries(
            entries: profile.achievements,
            leading: Icon(
              Icons.military_tech_outlined,
              color: context.tokens.streak,
            ),
          ),
          1 => _Entries(
            entries: profile.courses,
            leading: Icon(Icons.menu_book_outlined, color: cs.primary),
          ),
          _ => _ActivityTab(
            minutes: stats?.weeklyStudyMinutes ?? const [],
            activity: profile.activity,
          ),
        },
      ],
    );
  }
}

/// Tên to bên trái, avatar chữ cái đầu bên phải (kiểu trang hồ sơ Threads).
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final StudentPublicProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final name = profile.name.trim();
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: tt.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (!profile.isPrivate)
                  if (profile.joinedAt case final date?)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(
                        l10n.studentPublicProfileJoined(
                          publicProfileDate(context, date),
                        ),
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          ExcludeSemantics(
            child: CircleAvatar(
              radius: 32,
              backgroundColor: cs.primaryContainer,
              foregroundColor: cs.onPrimaryContainer,
              child: Text(
                initial,
                style: tt.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: cs.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Một dòng chữ: Cấp · điểm · chuỗi ngày · số khoá; số đậm, nhãn màu phụ.
class _StatLine extends StatelessWidget {
  const _StatLine({required this.stats});

  final PublicProfileStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final items = <(String, String)>[
      if (stats.level case final value?)
        (l10n.studentPublicProfileStatLevel(value), '$value'),
      if (stats.points case final value?)
        () {
          final formatted = NumberFormat.decimalPattern(locale).format(value);
          return (l10n.studentPublicProfileStatPoints(formatted), formatted);
        }(),
      if (stats.streak case final value?)
        (l10n.studentPublicProfileStatStreak(value), '$value'),
      if (stats.courses case final value?)
        (l10n.studentPublicProfileStatCourses(value), '$value'),
    ];
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        for (final (text, number) in items) _boldNumber(context, text, number),
      ],
    );
  }
}

/// In đậm phần số trong chuỗi đã dịch, phần còn lại màu phụ.
Widget _boldNumber(BuildContext context, String text, String number) {
  final tt = Theme.of(context).textTheme;
  final cs = Theme.of(context).colorScheme;
  final base = tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant);
  final strong = tt.bodyMedium?.copyWith(
    color: cs.onSurface,
    fontWeight: FontWeight.w800,
  );
  final at = text.indexOf(number);
  if (at < 0) return Text(text, style: base);
  return Text.rich(
    TextSpan(
      style: base,
      children: [
        if (at > 0) TextSpan(text: text.substring(0, at)),
        TextSpan(text: number, style: strong),
        if (at + number.length < text.length)
          TextSpan(text: text.substring(at + number.length)),
      ],
    ),
  );
}

class _LevelBar extends StatelessWidget {
  const _LevelBar({required this.level, required this.progress});

  final int level;
  final int progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final small = tt.labelSmall?.copyWith(color: cs.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.studentPublicProfileStatLevel(level),
                  style: small?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                l10n.studentPublicProfileLevelNext(progress, level + 1),
                style: small,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppProgressBar(
            key: const ValueKey('public_profile_level_progress'),
            value: progress / 100,
            height: 4,
            color: cs.primary,
            semanticLabel: l10n.studentPublicProfileLevel,
          ),
        ],
      ),
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Text(
      AppLocalizations.of(context)!.studentPublicProfileEmpty,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

class _Entries extends StatelessWidget {
  const _Entries({required this.entries, required this.leading});

  final List<PublicProfileEntry> entries;
  final Widget leading;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const _EmptyTab();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, entry) in entries.indexed) ...[
          if (i > 0)
            const CommunityRowDivider(
              indent: AppSpacing.lg + 24 + AppSpacing.md,
            ),
          AppListRow(
            leading: leading,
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

class _ActivityTab extends StatelessWidget {
  const _ActivityTab({required this.minutes, required this.activity});

  final List<int> minutes;
  final List<PublicProfileActivity> activity;

  @override
  Widget build(BuildContext context) {
    // Hồ sơ rút gọn trả [] → ẩn biểu đồ
    if (minutes.isEmpty && activity.isEmpty) return const _EmptyTab();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (minutes.isNotEmpty) WeeklyStudyMinutesChart(minutes: minutes),
          if (minutes.isNotEmpty && activity.isNotEmpty)
            const SizedBox(height: AppSpacing.xl),
          if (activity.isNotEmpty) ActivityHeatmap(activity: activity),
        ],
      ),
    );
  }
}
