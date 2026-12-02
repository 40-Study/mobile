import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/presentation/home/parent_home_screen.dart';
import 'package:study/features/parent/presentation/learning/parent_learning_screen.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/payment/parent_payment_screen.dart';
import 'package:study/features/parent/presentation/profile/parent_profile_screen.dart';
import 'package:study/features/parent/presentation/schedule/parent_schedule_screen.dart';
import 'package:study/features/student/bloc/notification/notification_badge_cubit.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';

enum ParentTab { home, schedule, learning, payment, profile }

class ParentShell extends StatefulWidget {
  const ParentShell({super.key});

  @override
  State<ParentShell> createState() => _ParentShellState();
}

class _ParentShellState extends State<ParentShell> with WidgetsBindingObserver {
  late final PageController _pageController;
  // /api/notifications theo user nên dùng chung cubit với student
  late final NotificationBadgeCubit _badgeCubit;
  ParentTab _currentTab = ParentTab.home;

  List<Widget> _buildScreens(BuildContext context, bool hasUnread) {
    void openNotifications() => _openNotifications(context);
    return [
      ParentHomeScreen(
        onNavigateToProfile: () => _onNavTap(4),
        onNavigateToSchedule: () => _onNavTap(1),
        onNavigateToLearning: () => _onNavTap(2),
        hasUnreadNotifications: hasUnread,
        onNotificationTap: openNotifications,
      ),
      ParentScheduleScreen(
        onNavigateToProfile: () => _onNavTap(4),
        hasUnreadNotifications: hasUnread,
        onNotificationTap: openNotifications,
      ),
      ParentLearningScreen(
        onNavigateToProfile: () => _onNavTap(4),
        hasUnreadNotifications: hasUnread,
        onNotificationTap: openNotifications,
      ),
      ParentPaymentScreen(
        onNavigateToProfile: () => _onNavTap(4),
        hasUnreadNotifications: hasUnread,
        onNotificationTap: openNotifications,
      ),
      const ParentProfileScreen(),
    ];
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _badgeCubit = NotificationBadgeCubit(diContainer<StudentRepository>())
      ..refresh();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _badgeCubit.close();
    _pageController.dispose();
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

  void _onPageChanged(int index) {
    setState(() => _currentTab = ParentTab.values[index]);
  }

  void _onNavTap(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Badge tin nhắn dùng chung cho header các tab
    return ParentMessagesScope(child: _buildShell(context));
  }

  Widget _buildShell(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _badgeCubit),
        BlocProvider(create: (_) => diContainer<ParentHomeBloc>()),
        BlocProvider(create: (_) => diContainer<ParentScheduleBloc>()),
        BlocProvider(create: (_) => diContainer<ParentLearningBloc>()),
      ],
      child: Scaffold(
        body: BlocBuilder<NotificationBadgeCubit, int>(
          builder: (context, unread) => PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: _buildScreens(context, unread > 0),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentTab.index,
          onDestinationSelected: _onNavTap,
          destinations: [
            NavigationDestination(
              key: const Key('parent_nav_home'),
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: l10n.parentHome,
            ),
            NavigationDestination(
              key: const Key('parent_nav_schedule'),
              icon: const Icon(Icons.calendar_today_outlined),
              selectedIcon: const Icon(Icons.calendar_today_rounded),
              label: l10n.parentNavSchedule,
            ),
            NavigationDestination(
              key: const Key('parent_nav_learning'),
              icon: const Icon(Icons.school_outlined),
              selectedIcon: const Icon(Icons.school_rounded),
              label: l10n.parentLearning,
            ),
            NavigationDestination(
              key: const Key('parent_nav_payment'),
              icon: const Icon(Icons.credit_card_outlined),
              selectedIcon: const Icon(Icons.credit_card_rounded),
              label: l10n.parentP4HeaderTitle,
            ),
            NavigationDestination(
              key: const Key('parent_nav_profile'),
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person_rounded),
              label: l10n.profileTitle,
            ),
          ],
        ),
      ),
    );
  }
}
