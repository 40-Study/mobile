import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/friends/friend_summary_cubit.dart';
import 'package:study/features/student/bloc/friends/friends_live_refresh.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/l10n/app_localizations.dart';

/// Badge số lời mời kết bạn đến (`/friends/summary`), gắn vào mục Bạn bè.
///
/// Tự làm mới khi có `friend_request`/`friend_accepted`, nối lại WS hoặc app
/// resume. Vai không dùng bạn bè → chỉ hiện [child], không gọi API.
class FriendRequestsBadge extends StatefulWidget {
  const FriendRequestsBadge({
    super.key,
    required this.child,
    this.repository,
    this.realtimeChanges,
    this.resyncDebounce = friendsResyncDebounce,
    this.resyncMinGap = friendsResyncMinGap,
  });

  final Widget child;

  /// Mặc định lấy từ DI; test truyền giả.
  final FriendsRepository? repository;
  final Stream<FriendChange>? realtimeChanges;
  final Duration resyncDebounce;
  final Duration resyncMinGap;

  @override
  State<FriendRequestsBadge> createState() => _FriendRequestsBadgeState();
}

class _FriendRequestsBadgeState extends State<FriendRequestsBadge> {
  FriendsLiveRefresh? _live;
  AppLifecycleListener? _lifecycle;
  FriendSummaryCubit? _cubit;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthBloc?>()?.state;
    if (auth != null && !_studentOnly(auth)) return;
    final live = FriendsLiveRefresh(
      realtime:
          widget.realtimeChanges ??
          (diContainer.isRegistered<FriendsRealtime>()
              ? diContainer<FriendsRealtime>().changes
              : null),
      // Badge không poll; chỉ realtime + resume
      pollInterval: null,
      debounce: widget.resyncDebounce,
      minGap: widget.resyncMinGap,
    );
    _live = live;
    _lifecycle = AppLifecycleListener(onResume: live.resumed);
    _cubit = FriendSummaryCubit(
      widget.repository ?? diContainer<FriendsRepository>(),
      changes: live.changes,
    )..load();
  }

  // Giống friendsAvailableFor, tránh import vòng với open_friends
  static bool _studentOnly(AuthState s) =>
      s is AuthAuthenticated && s.roleName?.trim() == 'STUDENT';

  @override
  void dispose() {
    _lifecycle?.dispose();
    _cubit?.close();
    _live?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    if (cubit == null) return widget.child;
    final l10n = AppLocalizations.of(context)!;
    return BlocSelector<FriendSummaryCubit, FriendSummaryState, int>(
      bloc: cubit,
      selector: (s) => s.summary?.incomingRequests ?? 0,
      builder: (context, count) => Semantics(
        label: count > 0 ? l10n.studentFriendRequestsBadge(count) : null,
        child: Badge(
          key: const ValueKey('friend-requests-badge'),
          isLabelVisible: count > 0,
          label: Text(count > 99 ? '99+' : '$count'),
          child: widget.child,
        ),
      ),
    );
  }
}
