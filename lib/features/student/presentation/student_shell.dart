import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/achievement/achievement_bloc.dart';
import 'package:study/features/student/bloc/home/home_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_badge_cubit.dart';
import 'package:study/features/student/bloc/schedule/schedule_bloc.dart';
import 'package:study/features/student/presentation/contests/open_contests.dart';
import 'package:study/features/student/bloc/messages/messages_unread_cubit.dart';
import 'package:study/features/student/presentation/discussions/open_discussions.dart';
import 'package:study/features/student/presentation/friends/friend_requests_badge.dart';
import 'package:study/features/student/presentation/friends/open_friends.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/features/student/presentation/messages/messages_unread_badge.dart';
import 'package:study/features/student/presentation/messages/open_messages.dart';
import 'package:study/features/student/presentation/leaderboard/open_leaderboard.dart';
import 'package:study/features/student/presentation/public_profile/open_certificate_verify.dart';
import 'package:study/features/student/presentation/wallet/open_wallet.dart';
import 'package:study/features/student/presentation/achievement/achievement_screen.dart';
import 'package:study/features/student/presentation/bookmark/bookmark_screen.dart';
import 'package:study/features/student/presentation/home/home_screen.dart';
import 'package:study/features/student/presentation/learning/learning_screen.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/features/student/presentation/profile/profile_screen.dart';
import 'package:study/features/student/presentation/schedule/schedule_screen.dart';
import 'package:study/features/student/presentation/search/search_screen.dart';
import 'package:study/features/student/presentation/settings/help_center_screen.dart';
import 'package:study/features/student/presentation/settings/settings_screen.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/app_drawer.dart';
import 'package:study/l10n/app_localizations.dart';

enum StudentTab { home, learning, schedule, achievement, profile }

class StudentShell extends StatefulWidget {
  const StudentShell({super.key, this.initialTab = StudentTab.home});

  final StudentTab initialTab;

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell>
    with WidgetsBindingObserver {
  late StudentTab _currentTab;
  late final NotificationBadgeCubit _badgeCubit;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  PageController? _pageController;

  PageController get _controller =>
      _pageController ??= PageController(initialPage: _currentTab.index);

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
    _badgeCubit = NotificationBadgeCubit(diContainer<StudentRepository>())
      ..refresh();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _badgeCubit.close();
    _pageController?.dispose();
    super.dispose();
  }

  // Sync badge khi app quay lại foreground
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _badgeCubit.refresh();
  }

  // Mở NotificationScreen rồi refresh badge sau khi đọc/xóa
  Future<void> _openNotifications(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const NotificationScreen()),
    );
    if (mounted) await _badgeCubit.refresh();
  }

  // Tính năng học sinh mở từ drawer (mỗi gói export hàm open* riêng)
  List<AppDrawerEntry> _extraDrawerEntries(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    AppDrawerEntry entry(
      IconData icon,
      String label,
      Future<void> Function(BuildContext) open,
    ) => AppDrawerEntry(
      icon: icon,
      label: label,
      onTap: () {
        Navigator.pop(context);
        open(context);
      },
    );
    final auth = context.read<AuthBloc>().state;
    return [
      entry(Icons.chat_bubble_outline, l10n.studentMsgTitle, openMessages),
      if (friendsAvailableFor(auth))
        AppDrawerEntry(
          icon: Icons.people_outline,
          label: l10n.studentFriendsTitle,
          // Badge số lời mời kết bạn đến
          leading: FriendRequestsBadge(
            child: Icon(
              Icons.people_outline,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          onTap: () {
            Navigator.pop(context);
            openFriends(context);
          },
        ),
      if (groupsAvailableFor(auth))
        entry(Icons.groups_outlined, l10n.studentGroupsTitle, openGroups),
      entry(
        Icons.forum_outlined,
        l10n.studentDiscussionForumTitle,
        openDiscussionForum,
      ),
      entry(
        Icons.leaderboard_outlined,
        l10n.studentLeaderboardTitle,
        openLeaderboard,
      ),
      entry(
        Icons.emoji_events_outlined,
        l10n.studentContestsTitle,
        openContests,
      ),
      entry(Icons.toll_outlined, l10n.studentCoinsTitle, openCoins),
      entry(
        Icons.local_offer_outlined,
        l10n.studentVoucherTitle,
        openMyVouchers,
      ),
      entry(
        Icons.verified_outlined,
        l10n.studentCertVerifyTitle,
        (ctx) => openCertificateVerify(ctx),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Select chỉ user data cần cho drawer, tránh rebuild khi AuthBloc emit state khác
    final fallbackName = AppLocalizations.of(context)!.studentDefaultUserName;
    final userData = context
        .select<AuthBloc, ({String name, String email, String? avatar})>((
          bloc,
        ) {
          final state = bloc.state;
          if (state is AuthAuthenticated) {
            return (
              name: state.user.fullName ?? state.user.username ?? fallbackName,
              email: state.user.email,
              avatar: state.user.avatarUrl,
            );
          }
          return (name: fallbackName, email: '', avatar: null);
        });

    final shell = BlocProvider.value(
      value: _badgeCubit,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: context.surfaceBg,
        drawer: BlocBuilder<NotificationBadgeCubit, int>(
          builder: (context, notifCount) {
            return AppDrawer(
              userName: userData.name,
              userEmail: userData.email,
              userAvatar: userData.avatar,
              notificationCount: notifCount,
              extraSectionTitle: AppLocalizations.of(
                context,
              )!.drawerStudyCommunitySection,
              extraEntries: _extraDrawerEntries(context),
              onNotificationsTap: () {
                Navigator.pop(context);
                _openNotifications(context);
              },
              onBookmarksTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const BookmarkScreen(),
                  ),
                );
              },
              onSearchTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
                );
              },
              onSettingsTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const SettingsScreen(),
                  ),
                );
              },
              onHelpTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const HelpCenterScreen(),
                  ),
                );
              },
              onLogoutTap: () {
                Navigator.pop(context);
                context.read<AuthBloc>().add(AuthLoggedOut());
              },
            );
          },
        ),
        body: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => diContainer<HomeBloc>()),
            BlocProvider(create: (_) => diContainer<LearningBloc>()),
            BlocProvider(create: (_) => diContainer<ScheduleBloc>()),
            BlocProvider(create: (_) => diContainer<AchievementBloc>()),
          ],
          child: PageView(
            controller: _controller,
            onPageChanged: (index) {
              setState(() {
                _currentTab = StudentTab.values[index];
              });
            },
            children: List.generate(
              StudentTab.values.length,
              (index) => _buildTab(context, index, userData.name),
            ),
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: cs.outlineVariant.withValues(alpha: 0.5),
                width: 0.5,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: NavigationBar(
            selectedIndex: _currentTab.index,
            onDestinationSelected: _selectTab,
            destinations: [
              NavigationDestination(
                key: const Key('student_nav_home'),
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: AppLocalizations.of(context)!.studentNavHome,
              ),
              NavigationDestination(
                key: const Key('student_nav_learning'),
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book_rounded),
                label: AppLocalizations.of(context)!.studentNavLearning,
              ),
              NavigationDestination(
                key: const Key('student_nav_schedule'),
                icon: const Icon(Icons.calendar_today_outlined),
                selectedIcon: const Icon(Icons.calendar_month_rounded),
                label: AppLocalizations.of(context)!.studentNavSchedule,
              ),
              NavigationDestination(
                key: const Key('student_nav_achievements'),
                icon: const Icon(Icons.emoji_events_outlined),
                selectedIcon: const Icon(Icons.emoji_events_rounded),
                label: AppLocalizations.of(context)!.studentNavAchievements,
              ),
              NavigationDestination(
                key: const Key('student_nav_account'),
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person_rounded),
                label: AppLocalizations.of(context)!.studentNavAccount,
              ),
            ],
          ),
        ),
      ),
    );
    // Badge tin nhắn: scope dùng chung cho header các tab
    return diContainer.isRegistered<MessagesUnreadCubit>()
        ? MessagesUnreadScope(child: shell)
        : shell;
  }

  void _selectTab(int index) {
    final nextTab = StudentTab.values[index];
    if (nextTab == _currentTab) return;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildTab(BuildContext context, int index, String userName) {
    return switch (StudentTab.values[index]) {
      StudentTab.home => BlocBuilder<NotificationBadgeCubit, int>(
        builder: (context, unread) => HomeScreen(
          userName: userName,
          onDrawerTap: () => _scaffoldKey.currentState?.openDrawer(),
          onNavigateToTab: _selectTab,
          hasUnreadNotifications: unread > 0,
          onNotificationTap: () => _openNotifications(context),
        ),
      ),
      StudentTab.learning => const LearningScreen(),
      StudentTab.schedule => const ScheduleScreen(),
      StudentTab.achievement => const AchievementScreen(),
      StudentTab.profile => const ProfileScreen(),
    };
  }
}
