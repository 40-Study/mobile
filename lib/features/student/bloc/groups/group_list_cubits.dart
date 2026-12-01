import 'dart:async';

import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/groups/group_paged_cubit.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';

const groupKeywordDebounce = Duration(milliseconds: 400);

/// G1: khám phá nhóm (tìm theo tên/mô tả, lọc quyền riêng tư).
class GroupDiscoverCubit extends GroupPagedCubit<StudyGroup> {
  GroupDiscoverCubit(this._repository, {this.debounce = groupKeywordDebounce});

  final GroupsRepository _repository;
  final Duration debounce;
  Timer? _debounce;

  @override
  Future<ApiResult<GroupPage<StudyGroup>>> fetch(
    int page,
    String keyword,
    GroupPrivacy? privacy,
  ) => _repository.listGroups(page: page, keyword: keyword, privacy: privacy);

  @override
  String idOf(StudyGroup item) => item.id;

  /// Gõ ô tìm: debounce rồi tải lại trang 1.
  void keywordChanged(String keyword) {
    final kw = keyword.trim();
    _debounce?.cancel();
    if (kw == state.keyword) return;
    _debounce = Timer(debounce, () {
      if (!isClosed) loadWithFilter(kw, state.privacy);
    });
  }

  Future<void> privacyChanged(GroupPrivacy? privacy) async {
    if (privacy == state.privacy && state.status != GroupPagedStatus.initial) {
      return;
    }
    _debounce?.cancel();
    await loadWithFilter(state.keyword, privacy);
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}

/// G1: nhóm đã tham gia / nhóm tôi sở hữu.
class MyGroupsCubit extends GroupPagedCubit<StudyGroup> {
  MyGroupsCubit(this._repository, this.kind);

  final GroupsRepository _repository;
  final MyGroupsKind kind;

  @override
  Future<ApiResult<GroupPage<StudyGroup>>> fetch(
    int page,
    String keyword,
    GroupPrivacy? privacy,
  ) => _repository.myGroups(kind, page: page);

  @override
  String idOf(StudyGroup item) => item.id;
}

/// G3 + G4: thành viên nhóm; gỡ / cấm cho OWNER/ADMIN.
class GroupMembersCubit extends GroupPagedCubit<GroupMember> {
  GroupMembersCubit(this._repository, this.groupId);

  final GroupsRepository _repository;
  final String groupId;

  @override
  Future<ApiResult<GroupPage<GroupMember>>> fetch(
    int page,
    String keyword,
    GroupPrivacy? privacy,
  ) => _repository.members(groupId, page: page);

  @override
  String idOf(GroupMember item) => item.userId;

  Future<void> remove(String userId) => runItemAction(
    userId,
    GroupItemAction.remove,
    () => _repository.removeMember(groupId, userId),
  );

  Future<void> ban(String userId) => runItemAction(
    userId,
    GroupItemAction.ban,
    () => _repository.banMember(groupId, userId),
  );

  Future<void> changeRole(String userId, GroupRole role) async {
    // Vai không đổi → không gọi API
    final current = state.items.where((m) => m.userId == userId).firstOrNull;
    if (current == null || current.role == role) return;
    await runItemAction(
      userId,
      GroupItemAction.role,
      () => _repository.updateRole(groupId, userId, role),
      update: (m) => m.withRole(role),
    );
  }
}

/// G4: người bị cấm (OWNER/ADMIN) + bỏ cấm.
class GroupBannedCubit extends GroupPagedCubit<GroupMember> {
  GroupBannedCubit(this._repository, this.groupId);

  final GroupsRepository _repository;
  final String groupId;

  @override
  Future<ApiResult<GroupPage<GroupMember>>> fetch(
    int page,
    String keyword,
    GroupPrivacy? privacy,
  ) => _repository.members(groupId, page: page, banned: true);

  @override
  String idOf(GroupMember item) => item.userId;

  Future<void> unban(String userId) => runItemAction(
    userId,
    GroupItemAction.unban,
    () => _repository.unbanMember(groupId, userId),
  );
}

/// G4: yêu cầu xin vào đang chờ; duyệt / từ chối.
class GroupRequestsCubit extends GroupPagedCubit<GroupJoinRequest> {
  GroupRequestsCubit(this._repository, this.groupId);

  final GroupsRepository _repository;
  final String groupId;

  @override
  Future<ApiResult<GroupPage<GroupJoinRequest>>> fetch(
    int page,
    String keyword,
    GroupPrivacy? privacy,
  ) => _repository.joinRequests(groupId, page: page);

  @override
  String idOf(GroupJoinRequest item) => item.id;

  Future<void> approve(String requestId) => runItemAction(
    requestId,
    GroupItemAction.approve,
    () => _repository.approveRequest(groupId, requestId),
  );

  Future<void> reject(String requestId, {String? reason}) => runItemAction(
    requestId,
    GroupItemAction.reject,
    () => _repository.rejectRequest(groupId, requestId, reason: reason),
  );
}
