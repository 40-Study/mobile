import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';

enum ContestListStatus { initial, loading, success, failure }

@immutable
class ContestListState extends Equatable {
  const ContestListState({
    this.tab = ContestListTab.all,
    this.status = ContestListStatus.initial,
    this.items = const [],
    this.page = 0,
    this.totalPages = 0,
    this.failure,
    this.loadingMore = false,
    this.loadMoreFailure,
  });

  final ContestListTab tab;
  final ContestListStatus status;
  final List<ContestSummary> items;
  final int page;
  final int totalPages;
  final Failure? failure;
  final bool loadingMore;
  final Failure? loadMoreFailure;

  bool get hasMore => page < totalPages && page < ContestListCubit.maxPages;

  ContestListState copyWith({
    ContestListTab? tab,
    ContestListStatus? status,
    List<ContestSummary>? items,
    int? page,
    int? totalPages,
    Failure? Function()? failure,
    bool? loadingMore,
    Failure? Function()? loadMoreFailure,
  }) => ContestListState(
    tab: tab ?? this.tab,
    status: status ?? this.status,
    items: items != null ? List.of(items) : this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    failure: failure != null ? failure() : this.failure,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreFailure: loadMoreFailure != null
        ? loadMoreFailure()
        : this.loadMoreFailure,
  );

  @override
  List<Object?> get props => [
    tab,
    status,
    items,
    page,
    totalPages,
    failure,
    loadingMore,
    loadMoreFailure,
  ];
}

class ContestListCubit extends Cubit<ContestListState> {
  ContestListCubit(this._repository) : super(const ContestListState());

  final ContestRepository _repository;

  /// Giới hạn an toàn khi tải thêm (12 × 50 = 600 cuộc thi).
  static const maxPages = 50;

  // Tăng mỗi lần load → bỏ response cũ (đổi tab nhanh)
  int _request = 0;

  Future<void> load([ContestListTab? tab]) async {
    final target = tab ?? state.tab;
    final request = ++_request;
    // Refresh cùng tab: giữ danh sách cũ để lỗi không xoá dữ liệu đang xem
    final keep = target == state.tab ? state : null;
    emit(
      ContestListState(
        tab: target,
        status: ContestListStatus.loading,
        items: keep?.items ?? const [],
        page: keep?.page ?? 0,
        totalPages: keep?.totalPages ?? 0,
      ),
    );
    final result = await _repository.list(target);
    if (isClosed || request != _request) return;
    result.when(
      success: (page) => emit(
        ContestListState(
          tab: target,
          status: ContestListStatus.success,
          items: page.items,
          page: page.page,
          totalPages: page.totalPages,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          // Còn dữ liệu cũ → vẫn hiển thị danh sách kèm lỗi
          status: state.items.isNotEmpty
              ? ContestListStatus.success
              : ContestListStatus.failure,
          failure: () => failure,
        ),
      ),
    );
  }

  Future<void> retry() async {
    if (state.status == ContestListStatus.loading) return;
    await load();
  }

  Future<void> loadMore() async {
    if (state.status != ContestListStatus.success ||
        state.loadingMore ||
        !state.hasMore) {
      return;
    }
    final request = _request;
    final tab = state.tab;
    emit(state.copyWith(loadingMore: true, loadMoreFailure: () => null));
    final result = await _repository.list(tab, page: state.page + 1);
    // Đã đổi tab/reload trong lúc chờ → bỏ
    if (isClosed || request != _request) return;
    result.when(
      success: (page) {
        final seen = state.items.map((e) => e.id).toSet();
        emit(
          state.copyWith(
            items: [...state.items, ...page.items.where((e) => seen.add(e.id))],
            page: page.page,
            totalPages: page.totalPages,
            loadingMore: false,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(loadingMore: false, loadMoreFailure: () => failure),
      ),
    );
  }
}
