import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/friends/friend_lists_cubits.dart';
import 'package:study/features/student/bloc/friends/friend_paged_cubit.dart';
import 'package:study/features/student/bloc/friends/friend_search_cubit.dart';
import 'package:study/features/student/bloc/friends/friend_summary_cubit.dart';
import 'package:study/features/student/bloc/friends/friends_live_refresh.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/features/student/presentation/friends/friend_relationship_button.dart';
import 'package:study/features/student/presentation/friends/friend_widgets.dart';
import 'package:study/features/student/presentation/friends/open_friends.dart';
import 'package:study/features/student/presentation/public_profile/open_public_profile.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Màn Bạn bè: Bạn bè · Lời mời · Tìm người · Đã chặn (giống web `/friends`).
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({
    super.key,
    required this.repository,
    this.initialTab = FriendsTab.friends,
    this.onMessageTap,
    this.searchDebounce = friendSearchDebounce,
    this.keywordDebounce = friendKeywordDebounce,
    this.realtimeChanges,
    this.pollInterval = friendsPollInterval,
    this.resyncDebounce = friendsResyncDebounce,
    this.resyncMinGap = friendsResyncMinGap,
  });

  final FriendsRepository repository;
  final FriendsTab initialTab;
  final FriendMessageCallback? onMessageTap;
  final Duration searchDebounce;
  final Duration keywordDebounce;

  /// Sự kiện realtime (`FriendsRealtime.changes`); null = chỉ poll/resume.
  final Stream<FriendChange>? realtimeChanges;

  /// null = tắt poll (test).
  final Duration? pollInterval;
  final Duration resyncDebounce;
  final Duration resyncMinGap;

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  late final FriendsLiveRefresh _live = FriendsLiveRefresh(
    realtime: widget.realtimeChanges,
    pollInterval: widget.pollInterval,
    debounce: widget.resyncDebounce,
    minGap: widget.resyncMinGap,
  );
  late final AppLifecycleListener _lifecycle;
  bool _foreground = true;
  bool _routeCurrent = true;

  @override
  void initState() {
    super.initState();
    // Nền/ẩn → dừng poll; quay lại → resync (bù sự kiện lỡ)
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        switch (state) {
          case AppLifecycleState.resumed:
            _foreground = true;
          case AppLifecycleState.hidden:
          case AppLifecycleState.paused:
          case AppLifecycleState.detached:
            _foreground = false;
          case AppLifecycleState.inactive:
            return;
        }
        _syncActive();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Màn khác đè lên (hồ sơ, dialog full) → route không còn current
    _routeCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    _syncActive();
  }

  void _syncActive() => _live.setActive(_foreground && _routeCurrent);

  @override
  void dispose() {
    _lifecycle.dispose();
    _live.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repository = widget.repository;
    // Cubit tạo lazy, tab tự load lần đầu khi mở
    return RepositoryProvider.value(
      value: _live,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                FriendSummaryCubit(repository, changes: _live.changes)..load(),
          ),
          BlocProvider(
            create: (_) =>
                FriendListCubit(repository, debounce: widget.keywordDebounce),
          ),
          BlocProvider(create: (_) => _IncomingRequestsCubit(repository)),
          BlocProvider(create: (_) => _OutgoingRequestsCubit(repository)),
          BlocProvider(
            create: (_) =>
                FriendSearchCubit(repository, debounce: widget.searchDebounce),
          ),
          BlocProvider(create: (_) => BlockedUsersCubit(repository)),
        ],
        child: DefaultTabController(
          length: FriendsTab.values.length,
          initialIndex: widget.initialTab.index,
          child: _LiveTabsRefresh(
            changes: _live.changes,
            child: _FriendsSync(
              child: _FriendsScaffold(
                repository: repository,
                onMessageTap: widget.onMessageTap,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sự kiện realtime/poll/resume → làm mới các tab đã mở.
class _LiveTabsRefresh extends StatefulWidget {
  const _LiveTabsRefresh({required this.changes, required this.child});

  final Stream<FriendChange> changes;
  final Widget child;

  @override
  State<_LiveTabsRefresh> createState() => _LiveTabsRefreshState();
}

class _LiveTabsRefreshState extends State<_LiveTabsRefresh> {
  StreamSubscription<FriendChange>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.changes.listen(_onChange);
  }

  void _onChange(FriendChange change) {
    if (!mounted) return;
    final friends = context.read<FriendListCubit>();
    final incoming = context.read<_IncomingRequestsCubit>();
    final outgoing = context.read<_OutgoingRequestsCubit>();
    final blocked = context.read<BlockedUsersCubit>();
    // Quan hệ trong kết quả tìm có thể đã đổi; requestAccepted đã có userId
    if (change.kind != FriendChangeKind.requestAccepted) {
      context.read<FriendSearchCubit>().refreshSilently();
    }
    switch (change.kind) {
      case FriendChangeKind.requestReceived:
        incoming.refreshIfLoaded();
      case FriendChangeKind.requestAccepted:
        outgoing.refreshIfLoaded();
        friends.refreshIfLoaded();
        final userId = change.userId;
        if (userId != null) {
          _searchRelation(context, userId, FriendRelationStatus.friends);
        }
      case FriendChangeKind.blockChanged:
      case FriendChangeKind.resync:
        friends.refreshIfLoaded();
        incoming.refreshIfLoaded();
        outgoing.refreshIfLoaded();
        blocked.refreshIfLoaded();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// Subclass riêng để BlocProvider phân biệt 2 hướng lời mời theo type
class _IncomingRequestsCubit extends FriendRequestsCubit {
  _IncomingRequestsCubit(FriendsRepository repo)
    : super(repo, FriendRequestDirection.incoming);
}

class _OutgoingRequestsCubit extends FriendRequestsCubit {
  _OutgoingRequestsCubit(FriendsRepository repo)
    : super(repo, FriendRequestDirection.outgoing);
}

/// Đồng bộ chéo sau action + báo lỗi action bằng SnackBar.
class _FriendsSync extends StatelessWidget {
  const _FriendsSync({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    List<BlocListener<C, FriendPagedState<T>>>
    sync<C extends FriendPagedCubit<T>, T>(
      void Function(BuildContext context, FriendAction action, T item) onChange,
    ) => [
      BlocListener<C, FriendPagedState<T>>(
        listenWhen: (a, b) =>
            a.actionSeq != b.actionSeq && b.actionFailure != null,
        listener: (context, s) => showFriendFailure(context, s.actionFailure!),
      ),
      BlocListener<C, FriendPagedState<T>>(
        listenWhen: (a, b) =>
            a.changeSeq != b.changeSeq &&
            b.lastAction != null &&
            b.lastActionItem != null,
        listener: (context, s) =>
            onChange(context, s.lastAction!, s.lastActionItem as T),
      ),
    ];

    return MultiBlocListener(
      listeners: [
        ...sync<FriendListCubit, FriendItem>((context, action, item) {
          context.read<FriendSummaryCubit>().load();
          if (action == FriendAction.block) {
            context.read<BlockedUsersCubit>().refreshIfLoaded();
          }
          _searchRelation(
            context,
            item.user.id,
            action == FriendAction.block
                ? FriendRelationStatus.blockedByMe
                : FriendRelationStatus.none,
          );
        }),
        ...sync<_IncomingRequestsCubit, FriendRequest>((context, action, item) {
          context.read<FriendSummaryCubit>().load();
          if (action == FriendAction.accept) {
            context.read<FriendListCubit>().refreshIfLoaded();
          }
          _searchRelation(
            context,
            item.user.id,
            action == FriendAction.accept
                ? FriendRelationStatus.friends
                : FriendRelationStatus.none,
          );
        }),
        ...sync<_OutgoingRequestsCubit, FriendRequest>((context, _, item) {
          context.read<FriendSummaryCubit>().load();
          _searchRelation(context, item.user.id, FriendRelationStatus.none);
        }),
        ...sync<BlockedUsersCubit, FriendBlock>(
          (context, _, item) =>
              _searchRelation(context, item.user.id, FriendRelationStatus.none),
        ),
      ],
      child: child,
    );
  }
}

// Action ở tab khác → cập nhật kết quả tìm kiếm đang hiện
void _searchRelation(
  BuildContext context,
  String userId,
  FriendRelationStatus status,
) => context.read<FriendSearchCubit>().updateRelationship(
  userId,
  FriendRelationship(status: status),
);

/// Giữ state tab (ô nhập, segment, scroll) khi chuyển tab.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class _FriendsScaffold extends StatelessWidget {
  const _FriendsScaffold({required this.repository, this.onMessageTap});

  final FriendsRepository repository;
  final FriendMessageCallback? onMessageTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.studentFriendsTitle),
        bottom: TabBar(
          dividerColor: Theme.of(context).colorScheme.outlineVariant,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            BlocSelector<FriendSummaryCubit, FriendSummaryState, int?>(
              selector: (s) => s.summary?.friendsCount,
              builder: (_, count) => Tab(
                text: count == null
                    ? l10n.studentFriendsTabFriends
                    : l10n.studentFriendsTabFriendsCount(count),
              ),
            ),
            BlocSelector<FriendSummaryCubit, FriendSummaryState, int>(
              selector: (s) => s.summary?.incomingRequests ?? 0,
              builder: (_, count) => Tab(
                text: count > 0
                    ? l10n.studentFriendsTabRequestsCount(count)
                    : l10n.studentFriendsTabRequests,
              ),
            ),
            Tab(text: l10n.studentFriendsTabSearch),
            Tab(text: l10n.studentFriendsTabBlocked),
          ],
        ),
      ),
      body: TabBarView(
        children: [
          _KeepAlive(child: _FriendsTab(onMessageTap: onMessageTap)),
          const _KeepAlive(child: _RequestsTab()),
          _KeepAlive(child: _SearchTab(repository: repository)),
          const _KeepAlive(child: _BlockedTab()),
        ],
      ),
    );
  }
}

/// Load lần đầu khi tab được build.
class _AutoLoad extends StatefulWidget {
  const _AutoLoad({super.key, required this.cubit, required this.child});

  final FriendPagedCubit<dynamic> cubit;
  final Widget child;

  @override
  State<_AutoLoad> createState() => _AutoLoadState();
}

class _AutoLoadState extends State<_AutoLoad> {
  @override
  void initState() {
    super.initState();
    if (widget.cubit.state.status == FriendPagedStatus.initial) {
      widget.cubit.load();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

void _openProfile(BuildContext context, FriendUser user) =>
    openPublicProfile(context, user.id);

class _FriendsTab extends StatelessWidget {
  const _FriendsTab({this.onMessageTap});

  final FriendMessageCallback? onMessageTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FriendListCubit>();
    return _AutoLoad(
      cubit: cubit,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: TextField(
              key: const ValueKey('friend-filter'),
              onChanged: cubit.keywordChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.studentFriendFilterHint,
                prefixIcon: const Icon(Icons.search_rounded),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: FriendPagedList<FriendItem>(
              onRefresh: context.read<FriendSummaryCubit>().load,
              cubit: cubit,
              empty:
                  BlocSelector<
                    FriendListCubit,
                    FriendPagedState<FriendItem>,
                    String
                  >(
                    selector: (s) => s.keyword,
                    builder: (context, keyword) => keyword.isNotEmpty
                        ? FriendMessageView(
                            icon: Icons.search_off_rounded,
                            message: l10n.studentFriendEmptyFiltered,
                          )
                        : FriendMessageView(
                            icon: Icons.people_outline_rounded,
                            message: l10n.studentFriendEmpty,
                            actionLabel: l10n.studentFriendFindPeople,
                            onAction: () => DefaultTabController.of(
                              context,
                            ).animateTo(FriendsTab.search.index),
                          ),
                  ),
              itemBuilder: (context, item, busy) => FriendUserTile(
                key: ValueKey('friend-${item.user.id}'),
                user: item.user,
                onTap: () => _openProfile(context, item.user),
                trailing: busy
                    ? const Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : _FriendMenu(item: item, onMessageTap: onMessageTap),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _FriendMenuAction { message, unfriend, block }

class _FriendMenu extends StatelessWidget {
  const _FriendMenu({required this.item, this.onMessageTap});

  final FriendItem item;
  final FriendMessageCallback? onMessageTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FriendListCubit>();
    final name = item.user.displayName;
    return PopupMenuButton<_FriendMenuAction>(
      key: ValueKey('friend-menu-${item.user.id}'),
      tooltip: l10n.studentFriendMoreActions,
      onSelected: (action) async {
        switch (action) {
          case _FriendMenuAction.message:
            onMessageTap?.call(context, item.user);
          case _FriendMenuAction.unfriend:
            if (await confirmUnfriend(context, name)) {
              await cubit.unfriend(item.user.id);
            }
          case _FriendMenuAction.block:
            if (await confirmBlock(context, name)) {
              await cubit.block(item.user.id);
            }
        }
      },
      itemBuilder: (_) => [
        if (onMessageTap != null)
          PopupMenuItem(
            value: _FriendMenuAction.message,
            child: Text(l10n.studentFriendMessage),
          ),
        PopupMenuItem(
          value: _FriendMenuAction.unfriend,
          child: Text(l10n.studentFriendUnfriend),
        ),
        PopupMenuItem(
          value: _FriendMenuAction.block,
          child: Text(l10n.studentFriendBlock),
        ),
      ],
    );
  }
}

class _RequestsTab extends StatefulWidget {
  const _RequestsTab();

  @override
  State<_RequestsTab> createState() => _RequestsTabState();
}

class _RequestsTabState extends State<_RequestsTab> {
  var _direction = FriendRequestDirection.incoming;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final incoming = _direction == FriendRequestDirection.incoming;
    final cubit = incoming
        ? context.read<_IncomingRequestsCubit>()
        : context.read<_OutgoingRequestsCubit>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<FriendRequestDirection>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: FriendRequestDirection.incoming,
                  label: Text(l10n.studentFriendRequestsIncoming),
                ),
                ButtonSegment(
                  value: FriendRequestDirection.outgoing,
                  label: Text(l10n.studentFriendRequestsOutgoing),
                ),
              ],
              selected: {_direction},
              onSelectionChanged: (s) => setState(() => _direction = s.first),
            ),
          ),
        ),
        Expanded(
          child: _AutoLoad(
            key: ValueKey(_direction),
            cubit: cubit,
            child: FriendPagedList<FriendRequest>(
              onRefresh: context.read<FriendSummaryCubit>().load,
              cubit: cubit,
              empty: FriendMessageView(
                icon: Icons.mark_email_unread_outlined,
                message: incoming
                    ? l10n.studentFriendRequestsIncomingEmpty
                    : l10n.studentFriendRequestsOutgoingEmpty,
              ),
              itemBuilder: (context, request, busy) => FriendUserTile(
                key: ValueKey('request-${request.id}'),
                user: request.user,
                onTap: () => _openProfile(context, request.user),
                actions: incoming
                    ? [
                        FilledButton(
                          key: ValueKey('request-accept-${request.id}'),
                          onPressed: busy
                              ? null
                              : () => cubit.accept(request.id),
                          child: Text(l10n.studentFriendAccept),
                        ),
                        OutlinedButton(
                          key: ValueKey('request-decline-${request.id}'),
                          onPressed: busy
                              ? null
                              : () => cubit.decline(request.id),
                          child: Text(l10n.studentFriendDecline),
                        ),
                      ]
                    : [
                        OutlinedButton(
                          key: ValueKey('request-cancel-${request.id}'),
                          onPressed: busy
                              ? null
                              : () => cubit.cancel(request.id),
                          child: Text(l10n.studentFriendCancel),
                        ),
                      ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchTab extends StatelessWidget {
  const _SearchTab({required this.repository});

  final FriendsRepository repository;

  void _syncAll(BuildContext context) {
    context.read<FriendSummaryCubit>().load();
    context.read<FriendListCubit>().refreshIfLoaded();
    context.read<_IncomingRequestsCubit>().refreshIfLoaded();
    context.read<_OutgoingRequestsCubit>().refreshIfLoaded();
    context.read<BlockedUsersCubit>().refreshIfLoaded();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FriendSearchCubit>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: TextField(
            key: const ValueKey('friend-search'),
            onChanged: cubit.queryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.studentFriendSearchHint,
              prefixIcon: const Icon(Icons.person_search_rounded),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<FriendSearchCubit, FriendSearchState>(
            builder: (context, state) {
              final failure = state.failure;
              switch (state.status) {
                case FriendSearchStatus.idle:
                  return FriendMessageView(
                    icon: Icons.person_search_outlined,
                    message: l10n.studentFriendSearchMinChars(
                      friendSearchMinChars,
                    ),
                  );
                case FriendSearchStatus.loading:
                  return const CommunitySkeletonList(count: 4);
                case FriendSearchStatus.failure:
                  return FriendFailureView(
                    failure: failure!,
                    onRetry: cubit.retry,
                  );
                case FriendSearchStatus.success:
                  if (state.results.isEmpty) {
                    return FriendMessageView(
                      icon: Icons.search_off_rounded,
                      message: l10n.studentFriendSearchEmpty,
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    children: [
                      for (final (i, result) in state.results.indexed) ...[
                        if (i > 0) const CommunityRowDivider(indent: 72),
                        FriendUserTile(
                          key: ValueKey('search-${result.user.id}'),
                          user: result.user,
                          onTap: () => _openProfile(context, result.user),
                          actions: [
                            FriendRelationshipButton(
                              key: ValueKey(
                                // Key theo quan hệ: đổi ngoài → cubit mới
                                'search-rel-${result.user.id}-'
                                '${result.relationship.status.name}-'
                                '${result.relationship.requestId}',
                              ),
                              userId: result.user.id,
                              displayName: result.user.displayName,
                              initialRelationship: result.relationship,
                              repository: repository,
                              changes: context
                                  .read<FriendsLiveRefresh>()
                                  .changes,
                              onChanged: (rel) {
                                cubit.updateRelationship(result.user.id, rel);
                                _syncAll(context);
                              },
                            ),
                          ],
                        ),
                      ],
                    ],
                  );
              }
            },
          ),
        ),
      ],
    );
  }
}

class _BlockedTab extends StatelessWidget {
  const _BlockedTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<BlockedUsersCubit>();
    return _AutoLoad(
      cubit: cubit,
      child: FriendPagedList<FriendBlock>(
        onRefresh: context.read<FriendSummaryCubit>().load,
        cubit: cubit,
        empty: FriendMessageView(
          icon: Icons.block_outlined,
          message: l10n.studentFriendBlockedEmpty,
        ),
        itemBuilder: (context, block, busy) => FriendUserTile(
          key: ValueKey('blocked-${block.user.id}'),
          user: block.user,
          actions: [
            OutlinedButton(
              key: ValueKey('blocked-unblock-${block.user.id}'),
              onPressed: busy ? null : () => cubit.unblock(block.user.id),
              child: Text(l10n.studentFriendUnblock),
            ),
          ],
        ),
      ),
    );
  }
}
