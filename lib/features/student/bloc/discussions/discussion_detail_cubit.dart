import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';

enum DiscussionDetailStatus { initial, loading, success, failure }

enum DiscussionCommentStatus { idle, submitting, success, failure }

@immutable
class DiscussionDetailState extends Equatable {
  const DiscussionDetailState({
    this.status = DiscussionDetailStatus.initial,
    this.detail,
    this.failure,
    this.commentStatus = DiscussionCommentStatus.idle,
    this.commentFailure,
    this.votingIds = const {},
    this.deletingIds = const {},
    this.postDeleted = false,
    this.actionFailure,
    this.actionSerial = 0,
  });

  final DiscussionDetailStatus status;
  final DiscussionDetail? detail;
  final Failure? failure;
  final DiscussionCommentStatus commentStatus;
  final Failure? commentFailure;

  /// Id bài/comment đang vote → chặn bấm lặp.
  final Set<String> votingIds;
  final Set<String> deletingIds;

  /// Bài gốc đã xoá → UI pop màn.
  final bool postDeleted;

  /// Lỗi vote/xoá gần nhất; [actionSerial] tăng để snackbar hiện cả lỗi lặp.
  final Failure? actionFailure;
  final int actionSerial;

  DiscussionDetailState copyWith({
    DiscussionDetailStatus? status,
    DiscussionDetail? Function()? detail,
    Failure? Function()? failure,
    DiscussionCommentStatus? commentStatus,
    Failure? Function()? commentFailure,
    Set<String>? votingIds,
    Set<String>? deletingIds,
    bool? postDeleted,
    Failure? Function()? actionFailure,
    int? actionSerial,
  }) => DiscussionDetailState(
    status: status ?? this.status,
    detail: detail != null ? detail() : this.detail,
    failure: failure != null ? failure() : this.failure,
    commentStatus: commentStatus ?? this.commentStatus,
    commentFailure: commentFailure != null
        ? commentFailure()
        : this.commentFailure,
    votingIds: votingIds != null ? Set.unmodifiable(votingIds) : this.votingIds,
    deletingIds: deletingIds != null
        ? Set.unmodifiable(deletingIds)
        : this.deletingIds,
    postDeleted: postDeleted ?? this.postDeleted,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
    actionSerial: actionSerial ?? this.actionSerial,
  );

  @override
  List<Object?> get props => [
    status,
    detail,
    failure,
    commentStatus,
    commentFailure,
    votingIds,
    deletingIds,
    postDeleted,
    actionFailure,
    actionSerial,
  ];
}

class DiscussionDetailCubit extends Cubit<DiscussionDetailState> {
  DiscussionDetailCubit(this._repository, this._slug)
    : super(const DiscussionDetailState());

  final DiscussionsRepository _repository;
  final String _slug;

  // Tăng mỗi lần tải → bỏ response cũ về muộn
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    emit(
      state.copyWith(
        status: DiscussionDetailStatus.loading,
        failure: () => null,
      ),
    );
    await _fetch(request);
  }

  /// Tải lại giữ nội dung cũ (pull-to-refresh, sau vote/comment).
  Future<void> refresh() => _fetch(++_request);

  Future<void> _fetch(int request) async {
    final result = await _repository.getPost(_slug);
    if (isClosed || request != _request || state.postDeleted) return;
    result.when(
      success: (detail) => emit(
        state.copyWith(
          status: DiscussionDetailStatus.success,
          detail: () => detail,
          failure: () => null,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          // Đã có nội dung thì giữ, chỉ báo lỗi
          status: state.detail == null
              ? DiscussionDetailStatus.failure
              : DiscussionDetailStatus.success,
          failure: () => failure,
        ),
      ),
    );
  }

  Future<void> addComment(String content) async {
    final text = content.trim();
    if (text.isEmpty ||
        state.detail == null ||
        state.commentStatus == DiscussionCommentStatus.submitting) {
      return;
    }
    emit(
      state.copyWith(
        commentStatus: DiscussionCommentStatus.submitting,
        commentFailure: () => null,
      ),
    );
    final result = await _repository.addComment(_slug, content: text);
    if (isClosed) return;
    final failure = result.errorOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          commentStatus: DiscussionCommentStatus.failure,
          commentFailure: () => failure,
        ),
      );
      return;
    }
    emit(state.copyWith(commentStatus: DiscussionCommentStatus.success));
    await refresh();
  }

  /// Upvote/bỏ upvote bài hoặc comment; số liệu lấy lại từ server.
  Future<void> toggleUpvote(String id) async {
    final voted = _findVoted(id);
    if (voted == null || state.votingIds.contains(id)) return;
    emit(state.copyWith(votingIds: {...state.votingIds, id}));
    final result = voted
        ? await _repository.removeVote(id)
        : await _repository.upvote(id);
    if (isClosed) return;
    final failure = result.errorOrNull;
    if (failure != null) _emitActionFailure(failure);
    // Kể cả lỗi (vd đã vote ở thiết bị khác) → đồng bộ lại theo server
    await refresh();
    if (isClosed) return;
    emit(state.copyWith(votingIds: {...state.votingIds}..remove(id)));
  }

  /// Xoá bài gốc hoặc comment của mình (UI đã xác nhận).
  Future<void> delete(String id) async {
    final detail = state.detail;
    if (detail == null || state.deletingIds.contains(id)) return;
    emit(state.copyWith(deletingIds: {...state.deletingIds, id}));
    final result = await _repository.delete(id);
    if (isClosed) return;
    final failure = result.errorOrNull;
    final remaining = {...state.deletingIds}..remove(id);
    if (failure != null) {
      emit(state.copyWith(deletingIds: remaining));
      _emitActionFailure(failure);
      return;
    }
    if (id == detail.post.id) {
      emit(state.copyWith(deletingIds: remaining, postDeleted: true));
      return;
    }
    emit(state.copyWith(deletingIds: remaining));
    await refresh();
  }

  void _emitActionFailure(Failure failure) => emit(
    state.copyWith(
      actionFailure: () => failure,
      actionSerial: state.actionSerial + 1,
    ),
  );

  // null = id không thuộc bài đang xem
  bool? _findVoted(String id) {
    final detail = state.detail;
    if (detail == null) return null;
    if (detail.post.id == id) return detail.post.hasUpvoted;
    for (final c in detail.comments) {
      if (c.id == id) return c.hasUpvoted;
      for (final r in c.replies) {
        if (r.id == id) return r.hasUpvoted;
      }
    }
    return null;
  }
}
