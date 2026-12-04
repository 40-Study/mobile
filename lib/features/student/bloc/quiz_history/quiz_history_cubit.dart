import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/data/quiz_history/quiz_history_repository.dart';

enum QuizHistoryStatus { initial, loading, success, failure }

/// Lọc ngay trên máy theo mode của lượt làm.
enum QuizHistoryFilter {
  all,
  official,
  practice;

  bool matches(QuizHistoryItem item) => switch (this) {
    QuizHistoryFilter.all => true,
    QuizHistoryFilter.official => item.mode == QuizAttemptMode.official,
    QuizHistoryFilter.practice => item.mode == QuizAttemptMode.practice,
  };
}

@immutable
class QuizHistoryState extends Equatable {
  const QuizHistoryState({
    this.status = QuizHistoryStatus.initial,
    this.items = const [],
    this.filter = QuizHistoryFilter.all,
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
    this.failedOnLoadMore = false,
  });

  final QuizHistoryStatus status;

  /// Mọi lượt đã tải (chưa lọc), mới nhất trước.
  final List<QuizHistoryItem> items;
  final QuizHistoryFilter filter;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;
  final bool failedOnLoadMore;

  bool get isLoading =>
      status == QuizHistoryStatus.initial ||
      status == QuizHistoryStatus.loading;

  List<QuizHistoryItem> get visibleItems =>
      items.where(filter.matches).toList(growable: false);

  QuizHistoryState copyWith({
    QuizHistoryStatus? status,
    List<QuizHistoryItem>? items,
    QuizHistoryFilter? filter,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? Function()? failure,
    bool? failedOnLoadMore,
  }) => QuizHistoryState(
    status: status ?? this.status,
    items: items == null ? this.items : List.unmodifiable(items),
    filter: filter ?? this.filter,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: failure == null ? this.failure : failure(),
    failedOnLoadMore: failedOnLoadMore ?? this.failedOnLoadMore,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    filter,
    page,
    hasMore,
    loadingMore,
    failure,
    failedOnLoadMore,
  ];
}

/// Lịch sử làm quiz: tải trang, "Xem thêm", kéo xuống tải lại, lọc mode.
class QuizHistoryCubit extends Cubit<QuizHistoryState> {
  QuizHistoryCubit(this._repository) : super(const QuizHistoryState());

  final QuizHistoryRepository _repository;
  int _request = 0;

  Future<void> load() => _fetch(refresh: true);

  Future<void> loadMore() => _fetch(refresh: false);

  void changeFilter(QuizHistoryFilter filter) {
    if (isClosed || filter == state.filter) return;
    emit(state.copyWith(filter: filter));
  }

  Future<void> _fetch({required bool refresh}) async {
    if (isClosed) return;
    if (!refresh &&
        (!state.hasMore ||
            state.loadingMore ||
            state.status == QuizHistoryStatus.loading)) {
      return;
    }
    final request = ++_request;
    final page = refresh ? 1 : state.page + 1;
    emit(
      state.copyWith(
        status: refresh ? QuizHistoryStatus.loading : state.status,
        loadingMore: !refresh,
        failure: () => null,
        failedOnLoadMore: false,
      ),
    );
    final result = await _repository.fetch(page: page);
    // Bỏ phản hồi cũ khi đã kéo tải lại giữa chừng
    if (isClosed || request != _request) return;
    result.when(
      success: (data) {
        final merged = refresh ? data.items : [...state.items, ...data.items];
        // Lượt mới chen vào đầu làm trang sau lặp lại lượt cũ → gộp theo id
        final unique = {for (final item in merged) item.id: item};
        emit(
          state.copyWith(
            status: QuizHistoryStatus.success,
            items: unique.values.toList(),
            page: data.page,
            hasMore: data.hasMore,
            loadingMore: false,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          status: refresh ? QuizHistoryStatus.failure : state.status,
          loadingMore: false,
          failure: () => failure,
          failedOnLoadMore: !refresh,
        ),
      ),
    );
  }
}
