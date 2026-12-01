import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/presentation/friends/friends_screen.dart';

enum FriendsTab { friends, requests, search, blocked }

/// Nhắn tin với một người bạn (điều phối nối vào màn tin nhắn).
typedef FriendMessageCallback =
    void Function(BuildContext context, FriendUser user);

/// Bạn bè chỉ cho học viên: khớp web `canUseFriends` (vai đang dùng đúng
/// `STUDENT`), backend trả `FRIEND_ROLE_NOT_ALLOWED` cho vai khác.
bool friendsAvailableFor(AuthState? state) =>
    state is AuthAuthenticated && state.roleName?.trim() == 'STUDENT';

/// Đọc AuthBloc trên cây (nếu có).
bool friendsAvailableIn(BuildContext context) =>
    friendsAvailableFor(context.read<AuthBloc?>()?.state);

/// Mở màn Bạn bè; vai không dùng được → không làm gì.
Future<void> openFriends(
  BuildContext context, {
  FriendsTab initialTab = FriendsTab.friends,
  FriendMessageCallback? onMessageTap,
}) {
  final auth = context.read<AuthBloc?>()?.state;
  if (auth != null && !friendsAvailableFor(auth)) return Future.value();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => FriendsScreen(
        repository: diContainer<FriendsRepository>(),
        initialTab: initialTab,
        onMessageTap: onMessageTap,
        realtimeChanges: diContainer.isRegistered<FriendsRealtime>()
            ? diContainer<FriendsRealtime>().changes
            : null,
      ),
    ),
  );
}

/// Mở thẳng tab Tìm người.
Future<void> openFriendSearch(BuildContext context) =>
    openFriends(context, initialTab: FriendsTab.search);
