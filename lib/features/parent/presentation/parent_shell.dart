import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/push/push_session.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_event.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_state.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_event.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_state.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/ai/parent_ai_assistant_screen.dart';
import 'package:study/features/parent/presentation/home/parent_greeting.dart';
import 'package:study/features/parent/presentation/home/parent_home_screen.dart';
import 'package:study/features/parent/presentation/learning/parent_learning_screen.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/payment/parent_payment_screen.dart';
import 'package:study/features/parent/presentation/profile/parent_profile_screen.dart';
import 'package:study/features/parent/presentation/schedule/parent_schedule_screen.dart';
import 'package:study/features/parent/presentation/search/parent_search_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_drawer.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/presentation/widgets/parent_top_bar.dart';
import 'package:study/features/student/bloc/notification/notification_badge_cubit.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';

enum ParentTab { home, schedule, learning, payment, profile }

/// Shell phụ huynh: [ParentTopBar] chung + 5 tab vuốt ngang + menu ☰.
///
/// Mỗi tab được bọc [ParentTabHeroScope] (cấu hình thanh trên của tab). Tab
/// dựng `ParentTabScaffold` (v7) → shell thôi vẽ thanh riêng cho tab đó,
/// hero của tab vẽ thanh biến thể teal và tự lo status bar.
///
/// Cấp [ParentChildScopeCubit] (con đang xem dùng chung) cho cả cây tab;
/// màn push ra ngoài dùng `parentScopedRoute` để mang cubit theo.
class ParentShell extends StatefulWidget {
  const ParentShell({super.key});

  @override
  State<ParentShell> createState() => _ParentShellState();
}

class _ParentShellState extends State<ParentShell> with WidgetsBindingObserver {
  late final PageController _pageController;
  // /api/notifications theo user nên dùng chung cubit với student
  late final NotificationBadgeCubit _badgeCubit;
  late final ParentChildScopeCubit _scopeCubit;
  ParentTab _currentTab = ParentTab.home;
  // Mở drawer từ hero trong tab (tab có Scaffold riêng không có drawer)
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  // Ref-count hero mỗi tab: attach mới có thể tới trước detach cũ
  final Map<ParentTab, int> _heroCounts = {};
  // Callback cố định mỗi tab để scope không báo lại mỗi build
  late final Map<ParentTab, ValueChanged<bool>> _heroCallbacks = {
    for (final tab in ParentTab.values)
      tab: (attached) => _onHeroAttached(tab, attached),
  };

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _badgeCubit = NotificationBadgeCubit(
      diContainer<StudentRepository>(),
      refreshSignals: pushForegroundSignals(),
    )..refresh();
    _scopeCubit = ParentChildScopeCubit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _badgeCubit.close();
    _scopeCubit.close();
    _pageController.dispose();
    super.dispose();
  }

  // Sync badge khi app quay lại foreground
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _badgeCubit.refresh();
  }

  // Mở Thông báo (mang scope để đổi con theo thông báo) rồi refresh badge
  Future<void> _openNotifications(BuildContext context) async {
    await Navigator.of(
      context,
    ).push(parentScopedRoute<void>(context, (_) => const NotificationScreen()));
    if (mounted) await _badgeCubit.refresh();
  }

  void _onHeroAttached(ParentTab tab, bool attached) {
    if (!mounted) return;
    final before = _hasHero(tab);
    final count = (_heroCounts[tab] ?? 0) + (attached ? 1 : -1);
    _heroCounts[tab] = count < 0 ? 0 : count;
    if (_hasHero(tab) != before) setState(() {});
  }

  bool _hasHero(ParentTab tab) => (_heroCounts[tab] ?? 0) > 0;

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
    // Badge tin nhắn cho mục Tin nhắn trong menu
    return ParentTheme(
      child: ParentMessagesScope(
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: _badgeCubit),
            BlocProvider.value(value: _scopeCubit),
            BlocProvider(create: (_) => diContainer<ParentHomeBloc>()),
            BlocProvider(create: (_) => diContainer<ParentScheduleBloc>()),
            BlocProvider(create: (_) => diContainer<ParentLearningBloc>()),
          ],
          child: _ParentChildScopeSync(child: Builder(builder: _buildScaffold)),
        ),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      drawer: ParentDrawer(
        onOpenTuition: () => _onNavTap(ParentTab.payment.index),
        onOpenNotifications: () => _openNotifications(context),
        onOpenLearning: () => _onNavTap(ParentTab.learning.index),
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, auth) {
          final user = auth is AuthAuthenticated ? auth.user : null;
          ParentTopBar bar(ParentTab tab) => _tabTopBar(
            context,
            tab,
            userName: user?.fullName ?? user?.username,
            onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
            onNotificationTap: () => _openNotifications(context),
          );
          Widget page(ParentTab tab, Widget child) => ParentTabHeroScope(
            topBar: bar(tab),
            onHeroAttached: _heroCallbacks[tab]!,
            // Thanh shell đã lo status bar; tab có hero tự lo
            child: MediaQuery.removePadding(
              context: context,
              removeTop: !_hasHero(tab),
              child: child,
            ),
          );
          return Column(
            children: [
              if (!_hasHero(_currentTab)) bar(_currentTab),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  children: [
                    page(
                      ParentTab.home,
                      ParentHomeScreen(
                        onNavigateToSchedule: () =>
                            _onNavTap(ParentTab.schedule.index),
                        onNavigateToLearning: () =>
                            _onNavTap(ParentTab.learning.index),
                      ),
                    ),
                    page(ParentTab.schedule, const ParentScheduleScreen()),
                    page(ParentTab.learning, const ParentLearningScreen()),
                    page(ParentTab.payment, const ParentPaymentScreen()),
                    page(
                      ParentTab.profile,
                      ParentProfileScreen(
                        onOpenLearning: () =>
                            _onNavTap(ParentTab.learning.index),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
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
            label: l10n.parentNavAccount,
          ),
        ],
      ),
    );
  }
}

/// Cấu hình thanh trên (tiêu đề + chip con + tìm kiếm + chuông) theo tab.
ParentTopBar _tabTopBar(
  BuildContext context,
  ParentTab tab, {
  required String? userName,
  required VoidCallback onMenuTap,
  required VoidCallback onNotificationTap,
}) {
  final l10n = AppLocalizations.of(context)!;
  final locale = Localizations.localeOf(context).toLanguageTag();
  void search() => openParentSearch(context);
  return switch (tab) {
    ParentTab.home => ParentTopBar(
      // Tên dài bị cắt khi ghép lời chào → lời chào lên eyebrow, title chỉ tên
      title: userName == null || userName.trim().isEmpty
          ? getDynamicGreeting(l10n, userName)
          : userName.trim(),
      eyebrow: userName == null || userName.trim().isEmpty
          ? DateFormat('EEEE, d/M', locale).format(DateTime.now())
          : '${DateFormat('EEEE, d/M', locale).format(DateTime.now())} · '
                '${parentTimeGreeting(l10n)}',
      allowAllChildren: true,
      onAssistantTap: () => openParentAiAssistant(context),
      onSearchTap: search,
      onMenuTap: onMenuTap,
      onNotificationTap: onNotificationTap,
    ),
    ParentTab.schedule => ParentTopBar(
      title: l10n.parentScheduleTitle,
      onSearchTap: search,
      onMenuTap: onMenuTap,
      onNotificationTap: onNotificationTap,
    ),
    ParentTab.learning => ParentTopBar(
      title: l10n.parentLearningTitle,
      onSearchTap: search,
      onMenuTap: onMenuTap,
      onNotificationTap: onNotificationTap,
    ),
    ParentTab.payment => ParentTopBar(
      title: l10n.parentP4HeaderTitle,
      onSearchTap: search,
      onMenuTap: onMenuTap,
      onNotificationTap: onNotificationTap,
    ),
    ParentTab.profile => ParentTopBar(
      title: l10n.parentNavAccount,
      showChildBar: false,
      onSearchTap: search,
      onMenuTap: onMenuTap,
      onNotificationTap: onNotificationTap,
    ),
  };
}

/// Đồng bộ [ParentChildScopeCubit] với các bloc tab tự giữ selectedChildId.
///
/// List con lấy từ ParentHomeBloc; Trang chủ nhận cả "cả nhà" (null),
/// Lịch học/Học tập nhận con lẻ `singleChildId`. Học phí tự nghe scope.
class _ParentChildScopeSync extends StatelessWidget {
  const _ParentChildScopeSync({required this.child});

  final Widget child;

  static Set<String> _ids(List<FamilyScopeChild> children) =>
      children.map((c) => c.id).toSet();

  void _pushHome(BuildContext context, ParentChildScopeState scope) {
    final home = context.read<ParentHomeBloc>();
    final s = home.state;
    if (s is! ParentHomeSuccess) return;
    final target = scope.selectedChildId;
    if (s.selectedChildId == target) return;
    if (target != null && !s.children.any((c) => c.id == target)) return;
    home.add(ParentHomeChildSelected(target));
  }

  void _pushSchedule(BuildContext context, ParentChildScopeState scope) {
    final bloc = context.read<ParentScheduleBloc>();
    final s = bloc.state;
    final target = scope.singleChildId;
    if (s.isLoading || target == null || s.selectedChildId == target) return;
    // Chỉ đẩy id bloc đã biết, tránh vòng lặp resolve qua lại
    if (!s.children.any((c) => c.id == target)) return;
    bloc.add(ParentScheduleChildChanged(target));
  }

  void _pushLearning(BuildContext context, ParentChildScopeState scope) {
    final bloc = context.read<ParentLearningBloc>();
    final s = bloc.state;
    final target = scope.singleChildId;
    if (s.isLoading || target == null || s.selectedChildId == target) return;
    if (!s.children.any((c) => c.id == target)) return;
    bloc.add(ParentLearningChildSelected(target));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ParentHomeBloc, ParentHomeState>(
          listenWhen: (prev, curr) =>
              curr is ParentHomeSuccess &&
              (prev is! ParentHomeSuccess ||
                  !setEquals(_ids(prev.children), _ids(curr.children))),
          listener: (context, state) {
            final scope = context.read<ParentChildScopeCubit>()
              ..childrenLoaded((state as ParentHomeSuccess).children);
            _pushHome(context, scope.state);
          },
        ),
        BlocListener<ParentChildScopeCubit, ParentChildScopeState>(
          listener: (context, scope) {
            _pushHome(context, scope);
            _pushSchedule(context, scope);
            _pushLearning(context, scope);
          },
        ),
        BlocListener<ParentScheduleBloc, ParentScheduleState>(
          listenWhen: (prev, curr) =>
              prev.isLoading != curr.isLoading ||
              prev.selectedChildId != curr.selectedChildId,
          listener: (context, _) => _pushSchedule(
            context,
            context.read<ParentChildScopeCubit>().state,
          ),
        ),
        BlocListener<ParentLearningBloc, ParentLearningState>(
          listenWhen: (prev, curr) =>
              prev.isLoading != curr.isLoading ||
              prev.selectedChildId != curr.selectedChildId,
          listener: (context, _) => _pushLearning(
            context,
            context.read<ParentChildScopeCubit>().state,
          ),
        ),
      ],
      child: child,
    );
  }
}
