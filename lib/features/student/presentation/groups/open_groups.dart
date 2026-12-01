import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/groups/group_list_cubits.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';
import 'package:study/features/student/presentation/groups/group_detail_screen.dart';
import 'package:study/features/student/presentation/groups/groups_screen.dart';
import 'package:study/features/student/presentation/messages/open_messages.dart';
import 'package:study/features/student/presentation/public_profile/open_public_profile.dart';

/// Mở màn khác theo id (chat nhóm, trang cá nhân); inject được để test.
typedef GroupOpener = Future<void> Function(BuildContext context, String id);

/// Phụ thuộc dùng chung của các màn Nhóm.
class GroupsDeps {
  const GroupsDeps({
    required this.repository,
    this.friendsRepository,
    this.viewerId,
    this.openChat = openConversation,
    this.openProfile = openPublicProfile,
    this.keywordDebounce = groupKeywordDebounce,
  });

  final GroupsRepository repository;

  /// Nguồn chọn người để mời (giống web); null → ẩn "Mời bạn bè".
  final FriendsRepository? friendsRepository;

  /// User đang đăng nhập, để ẩn thao tác lên chính mình.
  final String? viewerId;
  final GroupOpener openChat;
  final GroupOpener openProfile;
  final Duration keywordDebounce;
}

/// Nhóm chỉ cho học viên thật (web `/groups` realStudentOnly).
bool groupsAvailableFor(AuthState? state) =>
    state is AuthAuthenticated &&
    state.isStudent &&
    !state.isTeacher &&
    !state.isAdmin &&
    !state.isParent;

GroupsDeps? _deps(BuildContext context) {
  final auth = context.read<AuthBloc?>()?.state;
  if (!groupsAvailableFor(auth)) return null;
  return GroupsDeps(
    repository: diContainer<GroupsRepository>(),
    friendsRepository: diContainer<FriendsRepository>(),
    viewerId: (auth as AuthAuthenticated).user.id,
  );
}

/// Mở màn Nhóm (khám phá + nhóm của tôi); vai không dùng được → không làm gì.
Future<void> openGroups(BuildContext context) {
  final deps = _deps(context);
  if (deps == null) return Future.value();
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => GroupsScreen(deps: deps)));
}

/// Mở thẳng chi tiết nhóm theo slug (vd từ thông báo).
Future<void> openGroupDetail(BuildContext context, String slug) {
  final deps = _deps(context);
  if (deps == null || slug.trim().isEmpty) return Future.value();
  return pushGroupDetail(context, deps, slug.trim());
}

/// Push chi tiết nhóm với [deps] có sẵn (dùng nội bộ + test).
Future<void> pushGroupDetail(
  BuildContext context,
  GroupsDeps deps,
  String slug,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => GroupDetailScreen(deps: deps, slug: slug),
  ),
);
