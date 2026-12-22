import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/push/push_session.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:flutter/services.dart';
import 'package:study/features/auth/data/models/organization_model.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/presentation/ai/teacher_ai_assistant_screen.dart';
import 'package:study/features/teacher/presentation/classes/teacher_classes_screen.dart';
import 'package:study/features/teacher/presentation/courses/teacher_courses_screen.dart';
import 'package:study/features/teacher/presentation/home/teacher_home_screen.dart';
import 'package:study/features/teacher/presentation/profile/teacher_profile_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_preview_banner.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/messages/messages_unread_cubit.dart';
import 'package:study/features/student/bloc/notification/notification_badge_cubit.dart';
import 'package:study/features/student/presentation/messages/messages_unread_badge.dart';
import 'package:study/features/student/presentation/settings/settings_screen.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_contests_screen.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_messages_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignments_screen.dart';
import 'package:study/features/teacher/presentation/stats/teacher_analytics_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_absence_requests_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_students_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_drawer.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_top_bar.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/bloc/shell/teacher_shell_badges_cubit.dart';
import 'package:study/features/teacher/bloc/workplace/teacher_workplace_cubit.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository_preview.dart';

// Lời chào dùng full_name; trống thì fallback username
String? _displayName(String? fullName, String? username) {
  final name = fullName?.trim() ?? '';
  return name.isNotEmpty ? name : username;
}

class TeacherShell extends StatefulWidget {
  const TeacherShell({super.key, this.api, this.workplace, this.onAdvanced});
  final TeacherApi? api;

  /// Nguồn nơi làm việc (test/preview); null thì dùng bản thật theo [api].
  final TeacherWorkplaceRepository? workplace;
  final VoidCallback? onAdvanced;
  @override
  State<TeacherShell> createState() => _TeacherShellState();
}

class _TeacherShellState extends State<TeacherShell> {
  late final TeacherApi _api =
      widget.api ??
      (TeacherPreviewApi.enabled
          ? TeacherPreviewApi()
          : teacherRepo<TeacherApi>(null, (api) => api));

  /// API cho repository: test/preview dùng [_api]; bản thật để null → DI.
  TeacherApi? get _repoApi =>
      widget.api ?? (_api is TeacherPreviewApi ? _api : null);
  late final TeacherWorkplaceCubit _workplace = TeacherWorkplaceCubit(
    widget.workplace ??
        (_api is TeacherPreviewApi
            ? const TeacherWorkplacePreviewRepository()
            : teacherRepo<TeacherWorkplaceRepository>(
                _repoApi,
                TeacherWorkplaceRepositoryImpl.new,
              )),
  );
  late final TeacherShellBadgesCubit _badges = TeacherShellBadgesCubit(
    requests: teacherRepo<TeacherRequestsRepository>(
      _repoApi,
      TeacherRequestsRepositoryImpl.new,
    ),
    todo: teacherRepo<TeacherAssignmentTodoRepository>(
      _repoApi,
      TeacherAssignmentTodoRepositoryImpl.new,
    ),
  );
  int _index = 0;
  final Set<int> _visited = {0};
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  // Badge chuông dùng chung NotificationScreen; test không có repo thì bỏ qua
  late final NotificationBadgeCubit? _badge =
      diContainer.isRegistered<StudentRepository>()
      ? (NotificationBadgeCubit(
          diContainer<StudentRepository>(),
          refreshSignals: pushForegroundSignals(),
        )..refresh())
      : null;
  int _seenRevision = 0;
  static List<String> _labels(AppLocalizations l10n) => [
    l10n.teacherNavToday,
    l10n.teacherNavSchedule,
    l10n.teacherNavClasses,
    l10n.teacherNavCourses,
    l10n.teacherNavAccount,
  ];
  static const _icons = [
    Icons.today_outlined,
    Icons.calendar_month_outlined,
    Icons.groups_outlined,
    Icons.menu_book_outlined,
    Icons.person_outline,
  ];
  static const _selectedIcons = [
    Icons.today_rounded,
    Icons.calendar_month_rounded,
    Icons.groups_rounded,
    Icons.menu_book_rounded,
    Icons.person_rounded,
  ];
  @override
  void initState() {
    super.initState();
    _initialize();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshFullName());
  }

  // Login response của BE thiếu full_name → lấy /auth/me để hiện đúng tên
  Future<void> _refreshFullName() async {
    if (!mounted) return;
    final auth = context.read<AuthBloc?>();
    final repo = context.read<AuthRepository?>();
    final state = auth?.state;
    if (repo == null ||
        state is! AuthAuthenticated ||
        (state.user.fullName ?? '').trim().isNotEmpty) {
      return;
    }
    try {
      final user = await repo.getMe();
      if (mounted && (user.fullName ?? '').trim().isNotEmpty) {
        auth!.add(AuthUserUpdated(user));
      }
    } catch (_) {
      // Giữ username làm fallback nếu /auth/me lỗi
    }
  }

  Future<void> _initialize() async {
    await _workplace.initialize();
    if (mounted && _workplace.state.failure == null) _loadBadges();
  }

  /// Badge "Bài tập" (/todo/count) + đơn xin vắng chờ duyệt; lỗi thì ẩn.
  void _loadBadges() {
    unawaited(_badges.loadPendingAbsence());
    unawaited(_badges.loadTodoBadge());
  }

  void _onTodoCounts(TeacherTodoCount counts) {
    if (mounted) _badges.todoCountsChanged(counts);
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context).push(
      teacherRoute<void>(
        context,
        builder: (context) => NotificationScreen(
          onSettings: () => Navigator.of(context).push(
            teacherRoute<void>(
              context,
              builder: (_) => const NotificationSettingsScreen(),
            ),
          ),
        ),
      ),
    );
    await _badge?.refresh();
  }

  void _push(Widget screen) => teacherPush<void>(context, screen);

  @override
  void dispose() {
    _badge?.close();
    _badges.close();
    _workplace.close();
    super.dispose();
  }

  void _tab(int value) => setState(() {
    _index = value;
    _visited.add(value);
  });

  Future<void> _selectWorkplace() async {
    final workplace = _workplace.state;
    if (workplace.busy) return;
    var search = '';
    final selection = await showModalBottomSheet<(OrganizationModel?,)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final l10n = AppLocalizations.of(context)!;
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * .65,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.teacherWorkplaceTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(l10n.teacherWorkplaceScopeHint),
                        if (workplace.organizations.length > 5)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: TextField(
                              decoration: InputDecoration(
                                labelText: l10n.teacherWorkplaceSearchLabel,
                              ),
                              onChanged: (text) => update(() => search = text),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: teacherDivided(context, [
                        if (l10n.teacherWorkplacePersonal
                            .toLowerCase()
                            .contains(search.toLowerCase()))
                          _WorkplaceRow(
                            icon: Icons.person_outline_rounded,
                            title: l10n.teacherWorkplacePersonal,
                            selected: workplace.activeOrg == null,
                            onTap: () => Navigator.pop(context, (null,)),
                          ),
                        for (final org in workplace.organizations.where(
                          (org) => org.name.toLowerCase().contains(
                            search.toLowerCase(),
                          ),
                        ))
                          _WorkplaceRow(
                            icon: Icons.business_outlined,
                            title: org.name,
                            selected: workplace.activeOrg?.id == org.id,
                            onTap: () => Navigator.pop(context, (org,)),
                          ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (selection == null || !mounted) return;
    final failure = await _workplace.select(selection.$1);
    if (!mounted) return;
    if (failure != null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.teacherWorkplaceSwitchFailed(
              teacherFailureMessage(failure, l10n: l10n),
            ),
          ),
        ),
      );
      return;
    }
    if (_workplace.state.failure == null) _loadBadges();
  }

  Widget _scopeBody(
    TeacherWorkplaceState workplace,
    String label,
    String? organizationId,
  ) {
    if (!workplace.initialized) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!workplace.scopeLoaded) {
      final l10n = AppLocalizations.of(context)!;
      final failure = workplace.failure;
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TeacherErrorView(
            failure: failure,
            error: failure == null
                ? FormatException(l10n.teacherWorkplaceLoadFailed)
                : null,
            onRetry: _initialize,
          ),
          if (workplace.activeOrg != null)
            OutlinedButton(
              onPressed: workplace.busy ? null : _selectWorkplace,
              child: Text(l10n.teacherWorkplaceReselect),
            ),
          Text(l10n.teacherWorkplaceErrorHint, textAlign: TextAlign.center),
        ],
      );
    }
    if (_seenRevision != workplace.revision) {
      _seenRevision = workplace.revision;
      _visited.removeWhere((tab) => tab < 4);
      _visited.add(_index < 4 ? _index : 0);
    }
    final selected = _index < 4 ? _index : 0;
    final tabs = <Widget>[
      if (_visited.contains(0))
        BlocBuilder<AuthBloc, AuthState>(
          builder: (context, auth) => TeacherHomeScreen(
            api: _api,
            organizationId: organizationId,
            workplaceLabel: label,
            greetingName: auth is AuthAuthenticated
                ? _displayName(auth.user.fullName, auth.user.username)
                : null,
            onTodoCounts: _onTodoCounts,
            onSchedule: () => _tab(1),
            onClasses: () => _tab(2),
            onCourses: () => _tab(3),
          ),
        )
      else
        const SizedBox.shrink(),
      if (_visited.contains(1))
        TeacherScheduleScreen(
          api: _api,
          organizationId: organizationId,
          workplaceLabel: label,
        )
      else
        const SizedBox.shrink(),
      if (_visited.contains(2))
        TeacherClassesScreen(
          api: _api,
          organizationId: organizationId,
          workplaceLabel: label,
        )
      else
        const SizedBox.shrink(),
      if (_visited.contains(3))
        TeacherCoursesScreen(api: _api)
      else
        const SizedBox.shrink(),
    ];
    return KeyedSubtree(
      key: ValueKey(workplace.revision),
      child: IndexedStack(
        index: selected,
        // IndexedStack chỉ ẩn tab, không tắt ticker: tab ẩn dừng animation
        children: [
          for (final (i, tab) in tabs.indexed)
            TickerMode(enabled: i == selected, child: tab),
        ],
      ),
    );
  }

  List<TeacherDrawerGroup> _drawerGroups(
    AppLocalizations l10n,
    TeacherWorkplaceState workplace,
    TeacherShellBadgesState badges,
  ) => [
    TeacherDrawerGroup(l10n.teacherDrawerTeaching, [
      TeacherDrawerItem(
        key: const Key('teacher_drawer_assignments'),
        icon: Icons.assignment_outlined,
        label: l10n.teacherDrawerAssignments,
        badge: badges.todoBadge,
        onTap: () => _push(
          TeacherAssignmentsScreen(
            api: _api,
            organizationId: workplace.activeOrg?.id,
            todoBadge: _badges.state.todoBadge,
            onTodoCounts: _onTodoCounts,
          ),
        ),
      ),
      TeacherDrawerItem(
        key: const Key('teacher_drawer_live'),
        icon: Icons.videocam_outlined,
        label: l10n.teacherDrawerLive,
        onTap: () => _push(TeacherLiveSessionsScreen(api: _api)),
      ),
      TeacherDrawerItem(
        key: const Key('teacher_drawer_contests'),
        icon: Icons.emoji_events_outlined,
        label: l10n.teacherDrawerContests,
        onTap: () => _push(TeacherContestsScreen(api: _api)),
      ),
    ]),
    TeacherDrawerGroup(l10n.teacherDrawerStudents, [
      TeacherDrawerItem(
        key: const Key('teacher_drawer_students'),
        icon: Icons.school_outlined,
        label: l10n.teacherDrawerManageStudents,
        onTap: () => _push(TeacherStudentsScreen(api: _api)),
      ),
      TeacherDrawerItem(
        key: const Key('teacher_drawer_absence'),
        icon: Icons.event_note_outlined,
        label: l10n.teacherDrawerAbsence,
        badge: badges.pendingAbsence,
        onTap: () async {
          await teacherPush<void>(
            context,
            TeacherAbsenceRequestsScreen(api: _api),
          );
          // Duyệt xong → cập nhật badge
          if (mounted) unawaited(_badges.loadPendingAbsence());
        },
      ),
    ]),
    TeacherDrawerGroup(l10n.teacherDrawerReports, [
      TeacherDrawerItem(
        key: const Key('teacher_drawer_stats'),
        icon: Icons.insights_outlined,
        label: l10n.teacherDrawerStats,
        onTap: () => _push(
          TeacherAnalyticsScreen(
            api: _api,
            organizationId: workplace.activeOrg?.id,
          ),
        ),
      ),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    Widget shell = BlocBuilder<TeacherWorkplaceCubit, TeacherWorkplaceState>(
      bloc: _workplace,
      builder: _buildScaffold,
    );
    // Badge chuông giữ đúng thứ tự cũ: tạo + refresh ở lần build đầu
    final badge = _badge;
    shell = MultiBlocProvider(
      providers: [
        BlocProvider<TeacherWorkplaceCubit>.value(value: _workplace),
        BlocProvider<TeacherShellBadgesCubit>.value(value: _badges),
        if (badge != null)
          BlocProvider<NotificationBadgeCubit>.value(value: badge),
      ],
      child: shell,
    );

    return diContainer.isRegistered<MessagesUnreadCubit>()
        ? MessagesUnreadScope(child: shell)
        : shell;
  }

  Widget _buildScaffold(BuildContext context, TeacherWorkplaceState workplace) {
    final l10n = AppLocalizations.of(context)!;
    final labels = _labels(l10n);
    final label = workplace.activeOrg?.name ?? l10n.teacherWorkplacePersonal;
    final now = DateTime.now();
    // The account subtree has a stable position outside organization revision:
    // scope changes never recreate ProfileCubit or reset account scroll.
    final content = IndexedStack(
      index: _index == 4 ? 1 : 0,
      children: [
        TickerMode(
          enabled: _index != 4,
          child: Column(
            children: [
              if (workplace.busy) const LinearProgressIndicator(minHeight: 3),
              Expanded(
                child: AbsorbPointer(
                  absorbing: workplace.busy,
                  child: _scopeBody(workplace, label, workplace.activeOrg?.id),
                ),
              ),
            ],
          ),
        ),
        TickerMode(
          enabled: _index == 4,
          child: _visited.contains(4)
              ? const TeacherProfileScreen()
              : const SizedBox.shrink(),
        ),
      ],
    );
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final greetingName = context.select<AuthBloc, String?>(
      (bloc) => switch (bloc.state) {
        AuthAuthenticated(:final user) => _displayName(
          user.fullName,
          user.username,
        ),
        _ => null,
      },
    );
    // Hôm nay: tiêu đề là lời chào, dòng nhỏ là thứ · ngày
    final title = _index == 0 && (greetingName ?? '').trim().isNotEmpty
        ? l10n.teacherHomeGreetingName(greetingName!.trim())
        : labels[_index];
    final scaffold = Scaffold(
      key: _scaffoldKey,
      drawer: BlocBuilder<TeacherShellBadgesCubit, TeacherShellBadgesState>(
        bloc: _badges,
        builder: (context, badges) => TeacherDrawer(
          name: greetingName ?? '',
          subtitle: l10n.teacherDrawerRole(label),
          groups: _drawerGroups(l10n, workplace, badges),
        ),
      ),
      body: Column(
        children: [
          TeacherTopBar(
            title: title,
            // Cảnh theo mùa chỉ ở tab Hôm nay
            showSeasonScene: _index == 0,
            eyebrow: _index == 0 ? teacherShortDay(now) : null,
            // Nơi làm việc chỉ ở 3 tab phụ thuộc phạm vi
            workplaceLabel: _index < 3 ? label : null,
            onWorkplaceTap: !workplace.initialized || workplace.busy
                ? null
                : _selectWorkplace,
            onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
            onMessagesTap: () => _push(TeacherMessagesScreen(api: _api)),
            onNotificationsTap: _openNotifications,
            // Trợ lý AI chỉ ở tab Hôm nay; bản xem trước không gọi AI thật
            onAssistantTap: _index == 0 && _api is! TeacherPreviewApi
                ? () => openTeacherAiAssistant(
                    context,
                    api: _api,
                    workplaceLabel: label,
                  )
                : null,
          ),
          if (_api is TeacherPreviewApi && _index != 4)
            const TeacherPreviewBanner(),
          // TopBar đã nhận inset trên → bỏ padding top để màn con
          // (Scaffold/AppBar/SafeArea) không chừa thêm dải trống
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: SafeArea(
                top: false,
                bottom: wide,
                child: wide
                    ? Row(
                        children: [
                          NavigationRail(
                            selectedIndex: _index,
                            labelType: NavigationRailLabelType.all,
                            onDestinationSelected: _tab,
                            destinations: List.generate(
                              5,
                              (i) => NavigationRailDestination(
                                icon: Icon(_icons[i]),
                                selectedIcon: Icon(_selectedIcons[i]),
                                label: Text(labels[i]),
                              ),
                            ),
                          ),
                          const VerticalDivider(width: 1),
                          Expanded(child: content),
                        ],
                      )
                    : content,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _tab,
              destinations: List.generate(
                5,
                (i) => NavigationDestination(
                  key: Key('teacher_nav_$i'),
                  icon: Icon(_icons[i]),
                  selectedIcon: Icon(_selectedIcons[i]),
                  label: labels[i],
                ),
              ),
            ),
    );
    // Scope cho teacherRoute biết mà gắn banner ở màn push sâu
    return TeacherPreviewScope(
      enabled: _api is TeacherPreviewApi,
      child: scaffold,
    );
  }
}

/// Dòng chọn nơi làm việc: icon · tên · ✓ khi đang chọn.
class _WorkplaceRow extends StatelessWidget {
  const _WorkplaceRow({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 56,
      leading: Icon(icon, color: cs.onSurfaceVariant),
      title: Text(
        title,
        style: selected ? const TextStyle(fontWeight: FontWeight.w700) : null,
      ),
      trailing: selected ? Icon(Icons.check_rounded, color: cs.primary) : null,
      selected: selected,
      onTap: onTap,
    );
  }
}
