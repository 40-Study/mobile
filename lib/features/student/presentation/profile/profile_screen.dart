import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/account/presentation/shared_account_content.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/student/presentation/absence/student_absence_requests_screen.dart';
import 'package:study/features/student/presentation/commerce/orders/open_student_orders.dart';
import 'package:study/features/student/presentation/discussions/open_discussions.dart';
import 'package:study/features/student/presentation/evaluations/open_session_evaluations.dart';
import 'package:study/features/student/presentation/friends/open_friends.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/features/student/presentation/learning/quiz_history/student_quiz_history_screen.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_screen.dart';
import 'package:study/features/student/presentation/profile/widgets/widgets.dart';
import 'package:study/features/student/presentation/public_profile/open_certificate_verify.dart';
import 'package:study/features/student/presentation/public_profile/open_public_profile.dart';
import 'package:study/features/student/presentation/widgets/student_tab_header.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => SharedAccountContent(
    headerBuilder: (context, user, activeProfile) => StudentTabHeader(
      title: AppLocalizations.of(context)!.studentNavAccount,
      bottom: _AccountIdentity(user: user, activeProfile: activeProfile),
    ),
    roleSettings: (context) => [
      if (_currentUserId(context) case final userId?)
        SettingItem(
          key: const Key('profile_view_public'),
          icon: Icons.public_rounded,
          iconColor: Theme.of(context).colorScheme.primary,
          title: AppLocalizations.of(context)!.studentViewPublicProfile,
          subtitle: AppLocalizations.of(context)!.studentViewPublicProfileHint,
          onTap: () => openPublicProfile(context, userId),
        ),
      SettingItem(
        key: const Key('profile_session_evaluations'),
        icon: Icons.insights_rounded,
        iconColor: Theme.of(context).colorScheme.primary,
        title: AppLocalizations.of(context)!.studentEvalTitle,
        subtitle: AppLocalizations.of(context)!.studentEvalEntryHint,
        onTap: () => openSessionEvaluations(context),
      ),
      SettingItem(
        key: const Key('profile_absence_requests'),
        icon: Icons.event_busy_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        title: AppLocalizations.of(context)!.studentAbsenceTitle,
        subtitle: AppLocalizations.of(context)!.studentAbsenceAccountHint,
        onTap: () => openStudentAbsenceRequests(context),
      ),
      SettingItem(
        key: const Key('profile_my_orders'),
        icon: Icons.receipt_long_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        title: AppLocalizations.of(context)!.studentOrdersTitle,
        subtitle: AppLocalizations.of(context)!.studentOrdersHint,
        onTap: () => openStudentOrders(context),
      ),
      SettingItem(
        icon: Icons.web_rounded,
        iconColor: Theme.of(context).colorScheme.primary,
        title: AppLocalizations.of(context)!.portfolio,
        subtitle: AppLocalizations.of(context)!.viewPortfolio,
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: (_) => const PortfolioScreen()),
        ),
      ),
    ],
    roleSections: (context) => [
      _learningSection(context),
      _communitySection(context),
    ],
  );

  // User id từ AuthBloc; null nếu chưa login
  String? _currentUserId(BuildContext context) {
    final auth = context.read<AuthBloc>().state;
    return auth is AuthAuthenticated && auth.user.id.isNotEmpty
        ? auth.user.id
        : null;
  }

  // Nhóm Học tập: lịch sử làm quiz
  Widget _learningSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsSection(
      title: l10n.drawerGroupStudy,
      items: [
        SettingItem(
          key: const Key('profile_quiz_history'),
          icon: Icons.task_alt_rounded,
          iconColor: Theme.of(context).colorScheme.primary,
          title: l10n.studentQuizHistoryTitle,
          subtitle: l10n.studentQuizHistoryAccountHint,
          onTap: () => openStudentQuizHistory(context),
        ),
      ],
    );
  }

  // Lối vào Cộng đồng: mở đúng các màn như drawer của shell
  Widget _communitySection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = context.tokens.success;
    final auth = context.read<AuthBloc>().state;
    return SettingsSection(
      title: l10n.drawerGroupCommunity,
      items: [
        if (friendsAvailableFor(auth))
          SettingItem(
            icon: Icons.people_outline,
            iconColor: tone,
            title: l10n.studentFriendsTitle,
            subtitle: l10n.accountCommunityFriendsHint,
            onTap: () => openFriends(context),
          ),
        if (groupsAvailableFor(auth))
          SettingItem(
            icon: Icons.groups_outlined,
            iconColor: tone,
            title: l10n.studentGroupsTitle,
            subtitle: l10n.accountCommunityGroupsHint,
            onTap: () => openGroups(context),
          ),
        SettingItem(
          icon: Icons.forum_outlined,
          iconColor: tone,
          title: l10n.studentDiscussionForumTitle,
          subtitle: l10n.accountCommunityForumHint,
          onTap: () => openDiscussionForum(context),
        ),
        SettingItem(
          icon: Icons.verified_outlined,
          iconColor: tone,
          title: l10n.studentCertVerifyTitle,
          subtitle: l10n.accountCommunityCertHint,
          onTap: () => openCertificateVerify(context),
        ),
      ],
    );
  }
}

/// Hàng gọn trong header: avatar · tên + email · nhãn vai trò.
class _AccountIdentity extends StatelessWidget {
  const _AccountIdentity({required this.user, this.activeProfile});

  final UserModel user;
  final ProfileModel? activeProfile;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final onBand = tokens.onRoleBand(AppRole.student, cs);
    final name = user.fullName ?? user.username ?? l10n.studentDefaultUserName;
    final role = activeProfile?.displayName ?? l10n.roleStudent;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: onBand.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: CachedAvatar(
              url: user.avatarUrl,
              radius: 24,
              backgroundColor: cs.primaryContainer,
              name: name,
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleMedium?.copyWith(
                    color: onBand,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (user.email.isNotEmpty)
                  Text(
                    user.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(
                      color: onBand.withValues(alpha: 0.85),
                    ),
                  ),
              ],
            ),
          ),
          AppSpacing.hGap8,
          Flexible(
            flex: 0,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.3,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: onBand.withValues(alpha: 0.18),
                  borderRadius: AppRadius.borderFull,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    role,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.labelSmall?.copyWith(
                      color: onBand,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
