import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';

@immutable
class FriendSummaryState extends Equatable {
  const FriendSummaryState({this.summary, this.failure});

  /// null khi chưa tải được → tab không hiện số.
  final FriendSummary? summary;
  final Failure? failure;

  @override
  List<Object?> get props => [summary, failure];
}

/// B1: số bạn / lời mời cho nhãn tab; lỗi thì giữ số cũ.
class FriendSummaryCubit extends Cubit<FriendSummaryState> {
  /// [changes]: realtime/poll/resume → tải lại (badge lời mời, nhãn tab).
  FriendSummaryCubit(this._repository, {Stream<FriendChange>? changes})
    : super(const FriendSummaryState()) {
    _changes = changes?.listen((_) => load());
  }

  final FriendsRepository _repository;
  StreamSubscription<FriendChange>? _changes;
  int _request = 0;

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }

  Future<void> load() async {
    final request = ++_request;
    final result = await _repository.summary();
    if (isClosed || request != _request) return;
    result.when(
      success: (s) => emit(FriendSummaryState(summary: s)),
      failure: (f) =>
          emit(FriendSummaryState(summary: state.summary, failure: f)),
    );
  }
}
