import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';

enum CoinHistoryStatus { loading, success, failure }

@immutable
class CoinPurchaseHistoryState extends Equatable {
  const CoinPurchaseHistoryState({
    this.status = CoinHistoryStatus.loading,
    this.purchases = const [],
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
  });

  final CoinHistoryStatus status;
  final List<CoinPurchase> purchases;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;

  CoinPurchaseHistoryState copyWith({
    CoinHistoryStatus? status,
    List<CoinPurchase>? purchases,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? Function()? failure,
  }) => CoinPurchaseHistoryState(
    status: status ?? this.status,
    purchases: purchases == null
        ? this.purchases
        : List.unmodifiable(purchases),
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [
    status,
    purchases,
    page,
    hasMore,
    loadingMore,
    failure,
  ];
}

class CoinPurchaseHistoryCubit extends Cubit<CoinPurchaseHistoryState> {
  CoinPurchaseHistoryCubit(this._repository)
    : super(const CoinPurchaseHistoryState());

  final StudentPaymentRepository _repository;
  int _requestId = 0;

  Future<void> load() async {
    final requestId = ++_requestId;
    emit(const CoinPurchaseHistoryState());
    final result = await _repository.coinPurchases();
    if (isClosed || requestId != _requestId) return;
    result.when(
      success: (p) => emit(
        state.copyWith(
          status: CoinHistoryStatus.success,
          purchases: p.purchases,
          page: 1,
          hasMore: p.hasMore,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(status: CoinHistoryStatus.failure, failure: () => f),
      ),
    );
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.loadingMore ||
        state.status != CoinHistoryStatus.success) {
      return;
    }
    final requestId = _requestId;
    emit(state.copyWith(loadingMore: true));
    final result = await _repository.coinPurchases(page: state.page + 1);
    if (isClosed || requestId != _requestId) return;
    result.when(
      success: (p) {
        final seen = state.purchases.map((e) => e.id).toSet();
        emit(
          state.copyWith(
            purchases: [
              ...state.purchases,
              ...p.purchases.where((e) => !seen.contains(e.id)),
            ],
            page: state.page + 1,
            hasMore: p.hasMore,
            loadingMore: false,
          ),
        );
      },
      failure: (_) => emit(state.copyWith(loadingMore: false)),
    );
  }
}
