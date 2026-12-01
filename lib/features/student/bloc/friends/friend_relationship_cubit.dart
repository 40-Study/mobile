import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/friends/friend_errors.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';

/// hidden = SELF / không phải học viên / vai không dùng bạn bè.
enum FriendRelationshipStatus { initial, loading, ready, hidden, failure }

@immutable
class FriendRelationshipState extends Equatable {
  const FriendRelationshipState({
    this.status = FriendRelationshipStatus.initial,
    this.relationship,
    this.busy = false,
    this.failure,
    this.actionFailure,
    this.actionSeq = 0,
  });

  final FriendRelationshipStatus status;
  final FriendRelationship? relationship;

  /// Đang chạy action → khoá mọi nút.
  final bool busy;
  final Failure? failure;
  final Failure? actionFailure;

  /// Tăng mỗi lần action lỗi để listener luôn bắt.
  final int actionSeq;

  FriendRelationStatus? get relation => relationship?.status;

  FriendRelationshipState copyWith({
    FriendRelationshipStatus? status,
    FriendRelationship? relationship,
    bool? busy,
    Failure? Function()? failure,
    Failure? Function()? actionFailure,
    int? actionSeq,
  }) => FriendRelationshipState(
    status: status ?? this.status,
    relationship: relationship ?? this.relationship,
    busy: busy ?? this.busy,
    failure: failure != null ? failure() : this.failure,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
    actionSeq: actionSeq ?? this.actionSeq,
  );

  @override
  List<Object?> get props => [
    status,
    relationship,
    busy,
    failure,
    actionFailure,
    actionSeq,
  ];
}

/// B4: quan hệ với một user + các action (gửi/huỷ/chấp nhận/từ chối/huỷ kết bạn/chặn/bỏ chặn).
class FriendRelationshipCubit extends Cubit<FriendRelationshipState> {
  /// [initial] có sẵn (vd từ kết quả tìm kiếm) → không cần gọi API.
  FriendRelationshipCubit(
    this._repository,
    this.userId, {
    FriendRelationship? initial,
    Stream<FriendChange>? changes,
  }) : _seeded = initial != null,
       super(
         initial == null ? const FriendRelationshipState() : _stateFor(initial),
       ) {
    _changes = changes?.listen(_onChange);
  }

  final FriendsRepository _repository;
  final String userId;
  final bool _seeded;
  StreamSubscription<FriendChange>? _changes;
  int _request = 0;

  // Nút tự load (hồ sơ) → mọi thay đổi; nút seed từ search → chỉ khi đúng user
  // để 20 kết quả không cùng gọi API
  void _onChange(FriendChange change) {
    if (change.userId == userId || !_seeded) load();
  }

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }

  static FriendRelationshipState _stateFor(
    FriendRelationship relationship, {
    int actionSeq = 0,
    Failure? actionFailure,
  }) => FriendRelationshipState(
    status: relationship.status == FriendRelationStatus.self
        ? FriendRelationshipStatus.hidden
        : FriendRelationshipStatus.ready,
    relationship: relationship,
    actionSeq: actionSeq,
    actionFailure: actionFailure,
  );

  Future<void> load() async {
    // Action đang chạy sẽ tự cập nhật quan hệ → không load chồng
    if (isClosed || state.busy) return;
    final request = ++_request;
    emit(
      state.copyWith(
        status: state.relationship == null
            ? FriendRelationshipStatus.loading
            : state.status,
        failure: () => null,
      ),
    );
    final result = await _repository.relationship(userId);
    if (isClosed || request != _request) return;
    result.when(
      success: (r) => emit(
        _stateFor(
          r,
          actionSeq: state.actionSeq,
          actionFailure: state.actionFailure,
        ),
      ),
      failure: (f) => emit(
        FriendRelationshipState(
          status: _hides(f)
              ? FriendRelationshipStatus.hidden
              : FriendRelationshipStatus.failure,
          failure: f,
          actionSeq: state.actionSeq,
        ),
      ),
    );
  }

  // 404 không phải học viên / 403 vai không dùng bạn bè → ẩn nút như web
  static bool _hides(Failure f) => switch (f.friendError) {
    FriendErrorKind.userNotFound || FriendErrorKind.roleNotAllowed => true,
    _ => false,
  };

  Future<void> sendRequest() => _act(
    FriendRelationStatus.none,
    () => _repository.sendRequest(userId),
    (r) => FriendRelationship(
      status: r.accepted
          ? FriendRelationStatus.friends
          : FriendRelationStatus.pendingOut,
      requestId: r.accepted ? null : r.requestId,
    ),
  );

  Future<void> cancelRequest() => _actOnRequest(
    FriendRelationStatus.pendingOut,
    _repository.cancelRequest,
    FriendRelationStatus.none,
  );

  Future<void> acceptRequest() => _actOnRequest(
    FriendRelationStatus.pendingIn,
    _repository.acceptRequest,
    FriendRelationStatus.friends,
  );

  Future<void> declineRequest() => _actOnRequest(
    FriendRelationStatus.pendingIn,
    _repository.declineRequest,
    FriendRelationStatus.none,
  );

  Future<void> unfriend() => _act(
    FriendRelationStatus.friends,
    () => _repository.unfriend(userId),
    (_) => const FriendRelationship(status: FriendRelationStatus.none),
  );

  /// Chặn được từ mọi trạng thái trừ đã chặn.
  Future<void> block() => _act(
    null,
    () => _repository.block(userId),
    (_) => const FriendRelationship(status: FriendRelationStatus.blockedByMe),
  );

  Future<void> unblock() => _act(
    FriendRelationStatus.blockedByMe,
    () => _repository.unblock(userId),
    (_) => const FriendRelationship(status: FriendRelationStatus.none),
  );

  Future<void> _actOnRequest(
    FriendRelationStatus from,
    Future<ApiResult<void>> Function(String requestId) call,
    FriendRelationStatus to,
  ) {
    final requestId = state.relationship?.requestId;
    // Thiếu id lời mời → không đoán, bỏ qua
    if (requestId == null) return Future.value();
    return _act(
      from,
      () => call(requestId),
      (_) => FriendRelationship(status: to),
    );
  }

  /// [from] null = mọi trạng thái sẵn sàng trừ blockedByMe.
  Future<void> _act<R>(
    FriendRelationStatus? from,
    Future<ApiResult<R>> Function() call,
    FriendRelationship Function(R value) next,
  ) async {
    // Cubit có thể đóng trong lúc chờ dialog xác nhận
    if (isClosed) return;
    // Prevent duplicate request
    if (state.busy || state.status != FriendRelationshipStatus.ready) return;
    final current = state.relation;
    if (from == null
        ? current == FriendRelationStatus.blockedByMe
        : current != from) {
      return;
    }
    // Invalidate load đang bay để không ghi đè kết quả action
    _request++;
    emit(state.copyWith(busy: true));
    final result = await call();
    if (isClosed) return;
    result.when(
      success: (value) => emit(
        _stateFor(
          next(value),
          actionSeq: state.actionSeq,
          actionFailure: state.actionFailure,
        ),
      ),
      failure: (f) {
        emit(
          state.copyWith(
            busy: false,
            actionFailure: () => f,
            actionSeq: state.actionSeq + 1,
          ),
        );
        // Server đã đổi quan hệ (hoặc không còn gửi được) → đồng bộ lại
        if (f.isFriendStale ||
            f.friendError == FriendErrorKind.requestNotAllowed) {
          load();
        }
      },
    );
  }
}
