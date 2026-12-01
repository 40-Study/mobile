import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/groups/group_list_cubits.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';

enum GroupInviteStatus { initial, loading, success, failure }

@immutable
class GroupInviteState extends Equatable {
  const GroupInviteState({
    this.status = GroupInviteStatus.initial,
    this.friends = const [],
    this.total = 0,
    this.page = 0,
    this.keyword = '',
    this.failure,
    this.isLoadingMore = false,
    this.loadMoreFailure,
    this.selected = const {},
    this.submitting = false,
    this.result,
    this.resultSeq = 0,
    this.resultNames = const {},
    this.submitFailure,
    this.submitSeq = 0,
  });

  final GroupInviteStatus status;
  final List<FriendUser> friends;
  final int total;
  final int page;
  final String keyword;
  final Failure? failure;
  final bool isLoadingMore;
  final Failure? loadMoreFailure;

  /// userId → tên, để hiện kết quả (backend chỉ trả id).
  final Map<String, String> selected;
  final bool submitting;
  final GroupInviteResult? result;
  final int resultSeq;
  final Map<String, String> resultNames;
  final Failure? submitFailure;
  final int submitSeq;

  bool get hasMore => friends.length < total && page < groupMaxPages;

  /// Đã chọn đủ [groupInviteMax] → khoá người chưa chọn.
  bool get isSelectionFull => selected.length >= groupInviteMax;

  bool get canSubmit => selected.isNotEmpty && !submitting;

  GroupInviteState copyWith({
    GroupInviteStatus? status,
    List<FriendUser>? friends,
    int? total,
    int? page,
    String? keyword,
    Failure? Function()? failure,
    bool? isLoadingMore,
    Failure? Function()? loadMoreFailure,
    Map<String, String>? selected,
    bool? submitting,
    GroupInviteResult? result,
    int? resultSeq,
    Map<String, String>? resultNames,
    Failure? Function()? submitFailure,
    int? submitSeq,
  }) => GroupInviteState(
    status: status ?? this.status,
    friends: friends != null ? List.unmodifiable(friends) : this.friends,
    total: total ?? this.total,
    page: page ?? this.page,
    keyword: keyword ?? this.keyword,
    failure: failure != null ? failure() : this.failure,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailure: loadMoreFailure != null
        ? loadMoreFailure()
        : this.loadMoreFailure,
    selected: selected != null ? Map.unmodifiable(selected) : this.selected,
    submitting: submitting ?? this.submitting,
    result: result ?? this.result,
    resultSeq: resultSeq ?? this.resultSeq,
    resultNames: resultNames != null
        ? Map.unmodifiable(resultNames)
        : this.resultNames,
    submitFailure: submitFailure != null ? submitFailure() : this.submitFailure,
    submitSeq: submitSeq ?? this.submitSeq,
  );

  @override
  List<Object?> get props => [
    status,
    List.of(friends),
    total,
    page,
    keyword,
    failure,
    isLoadingMore,
    loadMoreFailure,
    Map.of(selected),
    submitting,
    result,
    resultSeq,
    Map.of(resultNames),
    submitFailure,
    submitSeq,
  ];
}

/// G4: mời bạn bè vào nhóm (giống web: nguồn là `GET /friends`).
class GroupInviteCubit extends Cubit<GroupInviteState> {
  GroupInviteCubit(
    this._groups,
    this._friends,
    this.groupId, {
    this.debounce = groupKeywordDebounce,
  }) : super(const GroupInviteState());

  final GroupsRepository _groups;
  final FriendsRepository _friends;
  final String groupId;
  final Duration debounce;
  Timer? _debounce;

  // Bỏ response cũ khi đã tìm lại
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    emit(
      state.copyWith(
        status: GroupInviteStatus.loading,
        failure: () => null,
        isLoadingMore: false,
        loadMoreFailure: () => null,
      ),
    );
    final result = await _friends.listFriends(keyword: state.keyword);
    if (isClosed || request != _request) return;
    result.when(
      success: (p) => emit(
        state.copyWith(
          status: GroupInviteStatus.success,
          friends: [for (final f in p.items) f.user],
          total: p.total,
          page: 1,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(status: GroupInviteStatus.failure, failure: () => f),
      ),
    );
  }

  Future<void> loadMore() async {
    if (state.status != GroupInviteStatus.success ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    final request = _request;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailure: () => null));
    final result = await _friends.listFriends(
      page: state.page + 1,
      keyword: state.keyword,
    );
    if (isClosed || request != _request) return;
    result.when(
      success: (p) {
        final seen = state.friends.map((u) => u.id).toSet();
        emit(
          state.copyWith(
            friends: [
              ...state.friends,
              for (final f in p.items)
                if (seen.add(f.user.id)) f.user,
            ],
            total: p.total,
            page: p.items.isEmpty ? groupMaxPages : state.page + 1,
            isLoadingMore: false,
          ),
        );
      },
      failure: (f) =>
          emit(state.copyWith(isLoadingMore: false, loadMoreFailure: () => f)),
    );
  }

  void keywordChanged(String keyword) {
    final kw = keyword.trim();
    _debounce?.cancel();
    if (kw == state.keyword) return;
    _debounce = Timer(debounce, () {
      if (isClosed) return;
      emit(state.copyWith(keyword: kw));
      load();
    });
  }

  /// Chọn / bỏ chọn; tối đa [groupInviteMax] người mỗi lần.
  void toggle(FriendUser user) {
    if (state.submitting) return;
    final next = Map.of(state.selected);
    if (next.remove(user.id) == null) {
      if (next.length >= groupInviteMax) return;
      next[user.id] = user.displayName;
    }
    emit(state.copyWith(selected: next));
  }

  Future<void> submit() async {
    // Prevent duplicate request
    if (!state.canSubmit) return;
    emit(state.copyWith(submitting: true, submitFailure: () => null));
    final result = await _groups.invite(groupId, state.selected.keys.toList());
    if (isClosed) return;
    result.when(
      success: (r) {
        emit(
          state.copyWith(
            submitting: false,
            result: r,
            resultSeq: state.resultSeq + 1,
            // Giữ tên để hiện lý do từ chối theo người
            resultNames: state.selected,
            selected: const {},
          ),
        );
      },
      failure: (f) => emit(
        state.copyWith(
          submitting: false,
          submitFailure: () => f,
          submitSeq: state.submitSeq + 1,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
