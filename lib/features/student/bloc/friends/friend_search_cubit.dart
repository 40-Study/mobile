import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';

/// Debounce dài hơn ô lọc vì backend chỉ cho 30 lượt tìm/phút.
const friendSearchDebounce = Duration(milliseconds: 500);

enum FriendSearchStatus { idle, loading, success, failure }

@immutable
class FriendSearchState extends Equatable {
  const FriendSearchState({
    this.status = FriendSearchStatus.idle,
    this.query = '',
    this.results = const [],
    this.failure,
  });

  /// idle = query rỗng hoặc chưa đủ [friendSearchMinChars] ký tự.
  final FriendSearchStatus status;
  final String query;
  final List<FriendSearchUser> results;
  final Failure? failure;

  bool get isTooShort =>
      query.isNotEmpty && query.runes.length < friendSearchMinChars;

  @override
  List<Object?> get props => [status, query, List.of(results), failure];
}

/// B3: tìm học viên để kết bạn (debounce + bỏ response cũ).
class FriendSearchCubit extends Cubit<FriendSearchState> {
  FriendSearchCubit(this._repository, {this.debounce = friendSearchDebounce})
    : super(const FriendSearchState());

  final FriendsRepository _repository;
  final Duration debounce;
  Timer? _timer;
  int _request = 0;

  // Request đang bay → retry không gửi chồng
  bool _inFlight = false;

  void queryChanged(String raw) {
    final query = raw.trim();
    if (query == state.query && state.status != FriendSearchStatus.idle) {
      return;
    }
    _timer?.cancel();
    // Invalidate request đang bay của query cũ
    _request++;
    _inFlight = false;
    if (query.runes.length < friendSearchMinChars) {
      emit(FriendSearchState(query: query));
      return;
    }
    emit(FriendSearchState(status: FriendSearchStatus.loading, query: query));
    _timer = Timer(debounce, () {
      if (!isClosed) _search(query);
    });
  }

  /// Thử lại ngay (sau lỗi/429).
  Future<void> retry() async {
    if (state.query.runes.length < friendSearchMinChars) return;
    if (_inFlight || _timer?.isActive == true) return;
    _timer?.cancel();
    emit(
      FriendSearchState(status: FriendSearchStatus.loading, query: state.query),
    );
    await _search(state.query);
  }

  Future<void> _search(String query) async {
    final request = ++_request;
    _inFlight = true;
    final result = await _repository.search(query);
    if (request == _request) _inFlight = false;
    if (isClosed || request != _request) return;
    result.when(
      success: (users) => emit(
        FriendSearchState(
          status: FriendSearchStatus.success,
          query: query,
          results: List.unmodifiable(users),
        ),
      ),
      failure: (f) => emit(
        FriendSearchState(
          status: FriendSearchStatus.failure,
          query: query,
          failure: f,
        ),
      ),
    );
  }

  /// Chạy lại query đang hiện (realtime/poll) để cập nhật quan hệ; im lặng,
  /// lỗi (kể cả 429) thì giữ kết quả cũ.
  Future<void> refreshSilently() async {
    if (isClosed ||
        state.status != FriendSearchStatus.success ||
        state.results.isEmpty ||
        _inFlight ||
        _timer?.isActive == true) {
      return;
    }
    final query = state.query;
    final request = ++_request;
    _inFlight = true;
    final result = await _repository.search(query);
    if (request == _request) _inFlight = false;
    if (isClosed || request != _request) return;
    final users = result.valueOrNull;
    if (users == null) return;
    emit(
      FriendSearchState(
        status: FriendSearchStatus.success,
        query: query,
        results: List.unmodifiable(users),
      ),
    );
  }

  /// Đồng bộ quan hệ của 1 kết quả sau action ở nút/tab khác.
  void updateRelationship(String userId, FriendRelationship relationship) {
    final index = state.results.indexWhere((r) => r.user.id == userId);
    if (index < 0 || state.results[index].relationship == relationship) return;
    final results = [...state.results];
    results[index] = FriendSearchUser(
      user: results[index].user,
      relationship: relationship,
    );
    emit(
      FriendSearchState(
        status: state.status,
        query: state.query,
        results: List.unmodifiable(results),
        failure: state.failure,
      ),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
