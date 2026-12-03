import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';

enum CoinShopStatus { loading, success, failure }

@immutable
class CoinPurchaseState extends Equatable {
  const CoinPurchaseState({
    this.status = CoinShopStatus.loading,
    this.balance,
    this.packages = const [],
    this.selectedId,
    this.creating = false,
    this.failure,
    this.createFailure,
    this.created,
  });

  final CoinShopStatus status;
  final int? balance;
  final List<CoinPackage> packages;
  final String? selectedId;
  final bool creating;
  final Failure? failure;
  final Failure? createFailure;

  /// Lượt mua vừa tạo → UI mở màn QR
  final CoinPurchase? created;

  CoinPackage? get selected =>
      packages.where((p) => p.id == selectedId).firstOrNull;

  CoinPurchaseState copyWith({
    CoinShopStatus? status,
    int? Function()? balance,
    List<CoinPackage>? packages,
    String? Function()? selectedId,
    bool? creating,
    Failure? Function()? failure,
    Failure? Function()? createFailure,
    CoinPurchase? Function()? created,
  }) => CoinPurchaseState(
    status: status ?? this.status,
    balance: balance == null ? this.balance : balance(),
    packages: packages == null ? this.packages : List.unmodifiable(packages),
    selectedId: selectedId == null ? this.selectedId : selectedId(),
    creating: creating ?? this.creating,
    failure: failure == null ? this.failure : failure(),
    createFailure: createFailure == null ? this.createFailure : createFailure(),
    created: created == null ? this.created : created(),
  );

  @override
  List<Object?> get props => [
    status,
    balance,
    packages,
    selectedId,
    creating,
    failure,
    createFailure,
    created,
  ];
}

class CoinPurchaseCubit extends Cubit<CoinPurchaseState> {
  CoinPurchaseCubit(this._repository) : super(const CoinPurchaseState());

  final StudentPaymentRepository _repository;
  int _requestId = 0;

  Future<void> load() async {
    final requestId = ++_requestId;
    emit(
      state.copyWith(
        status: state.packages.isEmpty ? CoinShopStatus.loading : null,
        failure: () => null,
      ),
    );
    final (packages, balance) = await (
      _repository.coinPackages(),
      _repository.coinBalance(),
    ).wait;
    if (isClosed || requestId != _requestId) return;
    packages.when(
      success: (list) {
        // Giữ gói đang chọn; không có thì chọn gói nổi bật / đầu tiên
        final keep = list.any((p) => p.id == state.selectedId)
            ? state.selectedId
            : (list.where((p) => p.isFeatured).firstOrNull ?? list.firstOrNull)
                  ?.id;
        emit(
          state.copyWith(
            status: CoinShopStatus.success,
            packages: list,
            selectedId: () => keep,
            balance: () => balance.valueOrNull ?? state.balance,
          ),
        );
      },
      failure: (f) => emit(
        state.copyWith(status: CoinShopStatus.failure, failure: () => f),
      ),
    );
  }

  void packageSelected(String id) {
    if (state.creating || !state.packages.any((p) => p.id == id)) return;
    emit(state.copyWith(selectedId: () => id));
  }

  /// Thanh toán → POST /coins/purchases
  Future<void> purchaseRequested() async {
    final pkg = state.selected;
    // Prevent duplicate request
    if (pkg == null || state.creating) return;
    emit(
      state.copyWith(
        creating: true,
        createFailure: () => null,
        created: () => null,
      ),
    );
    final result = await _repository.createCoinPurchase(pkg.id);
    if (isClosed) return;
    result.when(
      success: (p) => emit(state.copyWith(creating: false, created: () => p)),
      failure: (f) =>
          emit(state.copyWith(creating: false, createFailure: () => f)),
    );
  }
}
