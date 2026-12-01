import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';
import 'package:study/features/student/presentation/friends/friend_relationship_button.dart';
import 'package:study/features/student/presentation/friends/open_friends.dart';
import 'package:study/features/student/presentation/messages/open_messages.dart';
import 'package:study/features/student/presentation/public_profile/public_profile_widgets.dart';
import 'package:study/features/student/presentation/public_profile/weekly_study_chart.dart';
import 'package:study/l10n/app_localizations.dart';

class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentPublicProfileTitle)),
      body:
          BlocBuilder<
            PublicProfileCubit,
            PublicLookupState<StudentPublicProfile>
          >(
            builder: (context, state) => switch (state.status) {
              PublicLookupStatus.initial || PublicLookupStatus.loading =>
                const Center(child: CircularProgressIndicator()),
              PublicLookupStatus.failure => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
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
              PublicLookupStatus.success => _ProfileContent(
                userId: userId,
                profile: state.data!,
              ),
              PublicLookupStatus.invalidInput => Center(
                child: Text(l10n.studentPublicProfileNotFound),
              ),
            },
          ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.userId, required this.profile});

  final String userId;
  final StudentPublicProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stats = profile.stats;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(profile.name, style: Theme.of(context).textTheme.headlineSmall),
        // Kết bạn / nhắn tin: chỉ học viên dùng được (khớp web)
        if (friendsAvailableIn(context)) ...[
          const SizedBox(height: 8),
          FriendRelationshipButton(
            userId: userId,
            displayName: profile.name,
            onMessageTap: () => openDirectConversation(context, userId),
          ),
        ],
        const SizedBox(height: 12),
        if (profile.isPrivate)
          Text(l10n.studentPublicProfilePrivate)
        else ...[
          if (profile.joinedAt case final date?)
            Text(
              l10n.studentPublicProfileJoined(publicProfileDate(context, date)),
            ),
          const SizedBox(height: 16),
          if (stats == null)
            Text(l10n.studentPublicProfileEmpty)
          else
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (stats.level case final value?)
                  _Stat(
                    label: l10n.studentPublicProfileLevel,
                    value: switch (stats.levelProgress) {
                      final progress? => l10n.studentPublicProfileLevelValue(
                        value,
                        progress,
                      ),
                      null => '$value',
                    },
                  ),
                if (stats.points case final value?)
                  _Stat(
                    label: l10n.studentPublicProfilePoints,
                    value: '$value',
                  ),
                if (stats.streak case final value?)
                  _Stat(
                    label: l10n.studentPublicProfileStreak,
                    value: '$value',
                  ),
                if (stats.courses case final value?)
                  _Stat(
                    label: l10n.studentPublicProfileCourseCount,
                    value: '$value',
                  ),
              ],
            ),
          // Hồ sơ rút gọn trả [] → ẩn biểu đồ
          if (stats != null && stats.weeklyStudyMinutes.isNotEmpty)
            WeeklyStudyMinutesChart(minutes: stats.weeklyStudyMinutes),
          _Entries(
            title: l10n.studentPublicProfileAchievements,
            entries: profile.achievements,
            icon: Icons.emoji_events_outlined,
          ),
          _Entries(
            title: l10n.studentPublicProfileCourses,
            entries: profile.courses,
            icon: Icons.school_outlined,
          ),
          if (profile.activity.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              l10n.studentPublicProfileActivity,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final item in profile.activity)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(publicProfileDate(context, item.date)),
                subtitle: Text(
                  l10n.studentPublicProfileActivityCount(item.count),
                ),
              ),
          ],
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Chip(label: Text('$label: $value'));
}

class _Entries extends StatelessWidget {
  const _Entries({
    required this.title,
    required this.entries,
    required this.icon,
  });
  final String title;
  final List<PublicProfileEntry> entries;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 20),
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      if (entries.isEmpty)
        Text(AppLocalizations.of(context)!.studentPublicProfileEmpty)
      else
        for (final entry in entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon),
            title: Text(entry.title),
            subtitle: entry.date == null
                ? null
                : Text(publicProfileDate(context, entry.date!)),
          ),
    ],
  );
}
