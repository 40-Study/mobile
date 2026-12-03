import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';

/// Chip lọc; backend chỉ lọc 1 status/lần nên nhóm nhiều status thì gộp tay
enum StudentOrdersFilter {
  all(null),
  awaiting(['pending', 'processing']),
  completed(['completed']),
  cancelled(['cancelled', 'expired', 'failed']),
  refunded(['refunded']);

  const StudentOrdersFilter(this.statuses);

  final List<String>? statuses;

  /// Phân trang được khi chỉ hỏi 1 status (hoặc tất cả)
  bool get paged => statuses == null || statuses!.length == 1;
}

enum StudentOrdersStatus { loading, success, failure }

@immutable
class StudentOrdersState extends Equatable {
  const StudentOrdersState({
    this.filter = StudentOrdersFilter.all,
    this.status = StudentOrdersStatus.loading,
    this.pinned = const [],
    this.orders = const [],
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
  });

  final StudentOrdersFilter filter;
  final StudentOrdersStatus status;

  /// Đơn chờ thanh toán ghim đầu list ở tab Tất cả
  final List<StudentOrder> pinned;
  final List<StudentOrder> orders;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;

  bool get isEmpty => pinned.isEmpty && orders.isEmpty;

  StudentOrdersState copyWith({
    StudentOrdersFilter? filter,
    StudentOrdersStatus? status,
    List<StudentOrder>? pinned,
    List<StudentOrder>? orders,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? Function()? failure,
  }) => StudentOrdersState(
    filter: filter ?? this.filter,
    status: status ?? this.status,
    pinned: pinned == null ? this.pinned : List.unmodifiable(pinned),
    orders: orders == null ? this.orders : List.unmodifiable(orders),
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [
    filter,
    status,
    pinned,
    orders,
    page,
    hasMore,
    loadingMore,
    failure,
  ];
}

class StudentOrdersCubit extends Cubit<StudentOrdersState> {
  StudentOrdersCubit(this._repository) : super(const StudentOrdersState());

  final StudentPaymentRepository _repository;
  int _requestId = 0;

  Future<void> load() => _load(state.filter);

  Future<void> filterChanged(StudentOrdersFilter filter) async {
    if (filter == state.filter && state.status != StudentOrdersStatus.failure) {
      return;
    }
    await _load(filter);
  }

  static List<StudentOrder> _newestFirst(Iterable<StudentOrder> orders) =>
      orders.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Future<void> _load(StudentOrdersFilter filter) async {
    final requestId = ++_requestId;
    emit(
      StudentOrdersState(filter: filter, status: StudentOrdersStatus.loading),
    );
    final statuses = filter.statuses;
    // Tất cả: 1 trang chung + đơn chờ (pending/processing) để ghim đầu
    final pinnedStatuses = filter == StudentOrdersFilter.all
        ? StudentOrdersFilter.awaiting.statuses!
        : const <String>[];
    final mainStatuses = statuses == null || statuses.length == 1
        ? [statuses?.single]
        : statuses;
    final results = await Future.wait([
      for (final s in pinnedStatuses) _repository.myOrders(status: s),
      for (final s in mainStatuses) _repository.myOrders(status: s),
    ]);
    if (isClosed || requestId != _requestId) return;
    final failure = results.map((r) => r.errorOrNull).nonNulls.firstOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          status: StudentOrdersStatus.failure,
          failure: () => failure,
        ),
      );
      return;
    }
    final pages = results.map((r) => r.valueOrNull!).toList();
    final pinned = _newestFirst(
      pages.take(pinnedStatuses.length).expand((p) => p.orders),
    );
    final main = pages.skip(pinnedStatuses.length).toList();
    final orders = filter == StudentOrdersFilter.all
        ? main.single.orders.where((o) => !o.status.isAwaitingPayment)
        : _newestFirst(main.expand((p) => p.orders));
    emit(
      state.copyWith(
        status: StudentOrdersStatus.success,
        pinned: pinned,
        orders: orders.toList(),
        page: 1,
        hasMore: filter.paged && main.single.hasMore,
      ),
    );
  }

  /// Trang kế tiếp khi cuộn cuối list
  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.loadingMore ||
        state.status != StudentOrdersStatus.success) {
      return;
    }
    final requestId = _requestId;
    final filter = state.filter;
    emit(state.copyWith(loadingMore: true));
    final result = await _repository.myOrders(
      page: state.page + 1,
      status: filter.statuses?.single,
    );
    if (isClosed || requestId != _requestId) return;
    result.when(
      success: (page) {
        final seen = {
          ...state.orders.map((o) => o.id),
          ...state.pinned.map((o) => o.id),
        };
        final fresh = page.orders.where(
          (o) =>
              !seen.contains(o.id) &&
              (filter != StudentOrdersFilter.all ||
                  !o.status.isAwaitingPayment),
        );
        emit(
          state.copyWith(
            orders: [...state.orders, ...fresh],
            page: state.page + 1,
            hasMore: page.hasMore,
            loadingMore: false,
          ),
        );
      },
      // Lỗi trang sau: giữ list, cho phép cuộn lại để thử
      failure: (_) => emit(state.copyWith(loadingMore: false)),
    );
  }
}
