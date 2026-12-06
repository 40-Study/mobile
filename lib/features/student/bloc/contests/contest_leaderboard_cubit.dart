import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';

enum ContestLeaderboardStatus { initial, loading, success, failure }

@immutable
class ContestLeaderboardState extends Equatable {
  const ContestLeaderboardState({
    this.status = ContestLeaderboardStatus.initial,
    this.entries = const [],
    this.page = 0,
    this.totalPages = 0,
    this.finalized = false,
    this.failure,
    this.loadingMore = false,
    this.loadMoreFailure,
  });

  final ContestLeaderboardStatus status;
  final List<ContestLeaderboardEntry> entries;
  final int page;
  final int totalPages;
  final bool finalized;
  final Failure? failure;
  final bool loadingMore;
  final Failure? loadMoreFailure;

  bool get hasMore =>
      page < totalPages && page < ContestLeaderboardCubit.maxPages;

  ContestLeaderboardState copyWith({
    List<ContestLeaderboardEntry>? entries,
    int? page,
    int? totalPages,
    bool? finalized,
    bool? loadingMore,
    Failure? Function()? loadMoreFailure,
  }) => ContestLeaderboardState(
    status: status,
    entries: entries != null ? List.of(entries) : this.entries,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    finalized: finalized ?? this.finalized,
    failure: failure,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreFailure: loadMoreFailure != null
        ? loadMoreFailure()
        : this.loadMoreFailure,
  );

  @override
  List<Object?> get props => [
    status,
    entries,
    page,
    totalPages,
    finalized,
    failure,
    loadingMore,
    loadMoreFailure,
  ];
}

/// BXH; trước end_time + ân hạn server trả 403 CONTEST_LEADERBOARD_HIDDEN.
class ContestLeaderboardCubit extends Cubit<ContestLeaderboardState> {
  ContestLeaderboardCubit(this._repository)
    : super(const ContestLeaderboardState());

  final ContestRepository _repository;

  static const maxPages = 20;

  String? _contestId;
  int _request = 0;

  Future<void> load(String contestId) async {
    _contestId = contestId;
    final request = ++_request;
    emit(
      const ContestLeaderboardState(status: ContestLeaderboardStatus.loading),
    );
    final result = await _repository.leaderboard(contestId);
    if (isClosed || request != _request) return;
    result.when(
      success: (value) => emit(
        ContestLeaderboardState(
          status: ContestLeaderboardStatus.success,
          entries: value.page.items,
          page: value.page.page,
          totalPages: value.page.totalPages,
          finalized: value.finalized,
        ),
      ),
      failure: (failure) => emit(
        ContestLeaderboardState(
          status: ContestLeaderboardStatus.failure,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> retry() async {
    final id = _contestId;
    if (id == null || state.status == ContestLeaderboardStatus.loading) return;
    await load(id);
  }

  Future<void> loadMore() async {
    final id = _contestId;
    if (id == null ||
        state.status != ContestLeaderboardStatus.success ||
        state.loadingMore ||
        !state.hasMore) {
      return;
    }
    final request = _request;
    emit(state.copyWith(loadingMore: true, loadMoreFailure: () => null));
    final result = await _repository.leaderboard(id, page: state.page + 1);
    if (isClosed || request != _request) return;
    result.when(
      success: (value) => emit(
        state.copyWith(
          entries: [...state.entries, ...value.page.items],
          page: value.page.page,
          totalPages: value.page.totalPages,
          finalized: value.finalized,
          loadingMore: false,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(loadingMore: false, loadMoreFailure: () => failure),
      ),
    );
  }
}
