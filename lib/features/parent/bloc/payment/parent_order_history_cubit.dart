import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

enum ParentOrderHistoryStatus { loading, success, failure }

@immutable
class ParentOrderHistoryState extends Equatable {
  const ParentOrderHistoryState({
    this.status = ParentOrderHistoryStatus.loading,
    this.filter,
    this.orders = const [],
    this.nextPages = const {},
    this.isLoadingMore = false,
    this.failure,
  });

  final ParentOrderHistoryStatus status;

  /// null = tất cả trạng thái; lọc ở server (`?status=`)
  final ParentOrderStatus? filter;
  final List<ParentChildOrder> orders;

  /// childId → trang kế tiếp còn chưa tải
  final Map<String, int> nextPages;
  final bool isLoadingMore;
  final Failure? failure;

  bool get hasMore => nextPages.isNotEmpty;

  ParentOrderHistoryState copyWith({
    ParentOrderHistoryStatus? status,
    ParentOrderStatus? Function()? filter,
    List<ParentChildOrder>? orders,
    Map<String, int>? nextPages,
    bool? isLoadingMore,
    Failure? Function()? failure,
  }) => ParentOrderHistoryState(
    status: status ?? this.status,
    filter: filter != null ? filter() : this.filter,
    orders: orders != null ? List.of(orders) : this.orders,
    nextPages: nextPages != null ? Map.of(nextPages) : this.nextPages,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    filter,
    orders,
    nextPages,
    isLoadingMore,
    failure,
  ];
}

/// "Tất cả đơn": lọc status ở server + "Xem thêm" theo trang của từng con.
class ParentOrderHistoryCubit extends Cubit<ParentOrderHistoryState> {
  ParentOrderHistoryCubit(
    this._repository,
    this._children, {
    this.pageSize = 20,
  }) : super(const ParentOrderHistoryState());

  final ParentPaymentRepository _repository;
  final List<FamilyScopeChild> _children;
  final int pageSize;
  int _requestId = 0;

  Future<void> started() => _reload(state.filter);

  Future<void> filterChanged(ParentOrderStatus? filter) => _reload(filter);

  Future<void> _reload(ParentOrderStatus? filter) async {
    final requestId = ++_requestId;
    emit(ParentOrderHistoryState(filter: filter));
    final pages = {for (final c in _children) c.id: 1};
    await _fetch(requestId, pages, const []);
  }

  Future<void> moreRequested() async {
    // Prevent duplicate request khi đang tải thêm
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != ParentOrderHistoryStatus.success) {
      return;
    }
    final requestId = ++_requestId;
    emit(state.copyWith(isLoadingMore: true, failure: () => null));
    await _fetch(requestId, state.nextPages, state.orders);
  }

  Future<void> _fetch(
    int requestId,
    Map<String, int> pages,
    List<ParentChildOrder> existing,
  ) async {
    final targets = _children.where((c) => pages.containsKey(c.id)).toList();
    final results = await Future.wait(
      targets.map(
        (c) => _repository.getChildOrders(
          c.id,
          childName: c.name,
          status: state.filter,
          page: pages[c.id]!,
          limit: pageSize,
        ),
      ),
    );
    if (isClosed || requestId != _requestId) return;

    final orders = List.of(existing);
    final next = <String, int>{};
    Failure? failure;
    for (var i = 0; i < targets.length; i++) {
      final child = targets[i];
      results[i].when(
        success: (page) {
          orders.addAll(page.orders);
          if (page.hasMore) next[child.id] = page.page + 1;
        },
        failure: (f) {
          // Con chặn quyền đã báo ở màn chính → bỏ qua
          final denied =
              f is ServerFailure &&
              f.statusCode == 403 &&
              f.code == kChildPaymentPermissionDeniedCode;
          if (!denied) {
            failure ??= f;
            next[child.id] = pages[child.id]!;
          }
        },
      );
    }
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final loadedAny = orders.isNotEmpty || failure == null;
    emit(
      state.copyWith(
        status: loadedAny
            ? ParentOrderHistoryStatus.success
            : ParentOrderHistoryStatus.failure,
        orders: orders,
        nextPages: next,
        isLoadingMore: false,
        failure: () => failure,
      ),
    );
  }
}
