import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/groups/group_errors.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';

enum GroupDetailStatus { initial, loading, success, failure }

/// Thao tác thành viên đang chạy.
enum GroupMembershipAction { join, cancelRequest, leave, delete }

/// Kết quả thao tác thành viên để UI báo snackbar.
enum GroupMembershipOutcome {
  joined,
  requested,
  requestCancelled,
  left,
  deleted,
}

@immutable
class GroupDetailState extends Equatable {
  const GroupDetailState({
    this.status = GroupDetailStatus.initial,
    this.group,
    this.failure,
    this.running,
    this.actionFailure,
    this.actionSeq = 0,
    this.outcome,
    this.outcomeSeq = 0,
    this.closed = false,
  });

  final GroupDetailStatus status;
  final StudyGroup? group;

  /// Lỗi tải; còn [group] cũ thì vẫn hiện data.
  final Failure? failure;

  /// Khác null → khoá nút tham gia/rời (chống bấm lặp).
  final GroupMembershipAction? running;
  final Failure? actionFailure;
  final int actionSeq;
  final GroupMembershipOutcome? outcome;
  final int outcomeSeq;

  /// Đã rời nhóm SECRET → không còn xem được, màn đóng lại.
  final bool closed;

  bool get isBusy => running != null;

  GroupDetailState copyWith({
    GroupDetailStatus? status,
    StudyGroup? Function()? group,
    Failure? Function()? failure,
    GroupMembershipAction? Function()? running,
    Failure? Function()? actionFailure,
    int? actionSeq,
    GroupMembershipOutcome? outcome,
    int? outcomeSeq,
    bool? closed,
  }) => GroupDetailState(
    status: status ?? this.status,
    group: group != null ? group() : this.group,
    failure: failure != null ? failure() : this.failure,
    running: running != null ? running() : this.running,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
    actionSeq: actionSeq ?? this.actionSeq,
    outcome: outcome ?? this.outcome,
    outcomeSeq: outcomeSeq ?? this.outcomeSeq,
    closed: closed ?? this.closed,
  );

  @override
  List<Object?> get props => [
    status,
    group,
    failure,
    running,
    actionFailure,
    actionSeq,
    outcome,
    outcomeSeq,
    closed,
  ];
}

/// G2: chi tiết nhóm theo slug + tham gia / xin vào / rời.
class GroupDetailCubit extends Cubit<GroupDetailState> {
  GroupDetailCubit(this._repository, this.slug)
    : super(const GroupDetailState());

  final GroupsRepository _repository;
  final String slug;

  // Bỏ response cũ khi đã tải lại
  int _request = 0;

  /// Tải lần đầu hoặc tải lại (giữ data cũ khi lỗi).
  Future<void> load() async {
    final request = ++_request;
    emit(
      state.copyWith(status: GroupDetailStatus.loading, failure: () => null),
    );
    final result = await _repository.getGroup(slug);
    if (isClosed || request != _request) return;
    result.when(
      success: (group) => emit(
        state.copyWith(status: GroupDetailStatus.success, group: () => group),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: GroupDetailStatus.failure,
          failure: () => failure,
          // 404 (bị xoá / thành SECRET sau khi rời) → bỏ data cũ
          group: failure.groupError == GroupErrorKind.notFound
              ? () => null
              : null,
        ),
      ),
    );
  }

  /// Nhóm PUBLIC vào thẳng; PRIVATE gửi yêu cầu kèm [message].
  Future<void> join({String? message}) async {
    final group = state.group;
    // Prevent duplicate request
    if (group == null ||
        state.isBusy ||
        group.isMember ||
        group.hasPendingRequest) {
      return;
    }
    emit(state.copyWith(running: () => GroupMembershipAction.join));
    final result = await _repository.join(group.id, message: message);
    if (isClosed) return;
    await result.when(
      success: (outcome) async {
        final current = state.group;
        // Giữ running tới khi reload xong → không bấm lại được
        emit(
          state.copyWith(
            // Hiện "Đã gửi yêu cầu" ngay, không chờ tải lại
            group: outcome == GroupJoinOutcome.pending && current != null
                ? () => _withPending(current)
                : null,
            outcome: outcome == GroupJoinOutcome.joined
                ? GroupMembershipOutcome.joined
                : GroupMembershipOutcome.requested,
            outcomeSeq: state.outcomeSeq + 1,
          ),
        );
        // Lấy vai + id hội thoại mới
        await load();
        _finish();
      },
      failure: _actionFailed,
    );
  }

  /// Huỷ yêu cầu xin vào đang chờ; 404 (đã duyệt/từ chối) → tải lại trạng thái.
  Future<void> cancelRequest() async {
    final group = state.group;
    if (group == null || state.isBusy || !group.hasPendingRequest) return;
    emit(state.copyWith(running: () => GroupMembershipAction.cancelRequest));
    final result = await _repository.cancelJoinRequest(group.id);
    if (isClosed) return;
    await result.when(
      success: (_) async {
        final current = state.group;
        emit(
          state.copyWith(
            // Bỏ "Đã gửi yêu cầu" ngay, không chờ tải lại
            group: current != null ? () => _withoutPending(current) : null,
            outcome: GroupMembershipOutcome.requestCancelled,
            outcomeSeq: state.outcomeSeq + 1,
          ),
        );
        await load();
        _finish();
      },
      failure: _actionFailed,
    );
  }

  /// OWNER bị backend chặn ("owner cannot leave") → báo lỗi rõ.
  Future<void> leave() async {
    final group = state.group;
    if (group == null || state.isBusy || !group.isMember) return;
    emit(state.copyWith(running: () => GroupMembershipAction.leave));
    final result = await _repository.leave(group.id);
    if (isClosed) return;
    await result.when(
      success: (_) async {
        emit(
          state.copyWith(
            outcome: GroupMembershipOutcome.left,
            outcomeSeq: state.outcomeSeq + 1,
          ),
        );
        await load();
        if (isClosed) return;
        // Nhóm SECRET: rời xong thì 404 → không phải lỗi, màn tự đóng
        if (state.group == null &&
            state.failure?.groupError == GroupErrorKind.notFound) {
          emit(
            state.copyWith(
              status: GroupDetailStatus.success,
              failure: () => null,
              closed: true,
            ),
          );
        }
        _finish();
      },
      failure: _actionFailed,
    );
  }

  /// Chỉ OWNER (backend kiểm lại); thành công → đóng màn.
  Future<void> delete() async {
    final group = state.group;
    if (group == null || state.isBusy || group.myRole != GroupRole.owner) {
      return;
    }
    emit(state.copyWith(running: () => GroupMembershipAction.delete));
    final result = await _repository.deleteGroup(group.id);
    if (isClosed) return;
    await result.when(
      success: (_) async => emit(
        state.copyWith(
          running: () => null,
          closed: true,
          outcome: GroupMembershipOutcome.deleted,
          outcomeSeq: state.outcomeSeq + 1,
        ),
      ),
      failure: _actionFailed,
    );
  }

  Future<void> _actionFailed(Failure failure) async {
    emit(
      state.copyWith(
        actionFailure: () => failure,
        actionSeq: state.actionSeq + 1,
      ),
    );
    // State/quyền đổi ở server → tải lại để nút + menu quyền đúng
    if (failure.isGroupStale ||
        failure.groupError == GroupErrorKind.forbidden) {
      await load();
    }
    _finish();
  }

  void _finish() {
    if (!isClosed) emit(state.copyWith(running: () => null));
  }

  static StudyGroup _withPending(StudyGroup g) => StudyGroup(
    id: g.id,
    name: g.name,
    slug: g.slug,
    privacy: g.privacy,
    description: g.description,
    avatarUrl: g.avatarUrl,
    type: g.type,
    maxMembers: g.maxMembers,
    memberCount: g.memberCount,
    pendingRequestId: 'pending',
  );

  static StudyGroup _withoutPending(StudyGroup g) => StudyGroup(
    id: g.id,
    name: g.name,
    slug: g.slug,
    privacy: g.privacy,
    description: g.description,
    avatarUrl: g.avatarUrl,
    type: g.type,
    maxMembers: g.maxMembers,
    memberCount: g.memberCount,
    myRole: g.myRole,
    conversationId: g.conversationId,
  );
}
