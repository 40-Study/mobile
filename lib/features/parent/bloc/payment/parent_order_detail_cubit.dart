import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

enum ParentOrderDetailStatus { loading, success, failure }

@immutable
class ParentOrderDetailState extends Equatable {
  const ParentOrderDetailState({
    required this.order,
    this.status = ParentOrderDetailStatus.loading,
    this.paymentStatus,
    this.failure,
  });

  /// Luôn có đơn (từ danh sách) để hiện ngay; detail tải về thì thay thế
  final ParentChildOrder order;
  final ParentOrderDetailStatus status;
  final ParentOrderPaymentStatus? paymentStatus;
  final Failure? failure;

  ParentOrderDetailState copyWith({
    ParentChildOrder? order,
    ParentOrderDetailStatus? status,
    ParentOrderPaymentStatus? Function()? paymentStatus,
    Failure? Function()? failure,
  }) => ParentOrderDetailState(
    order: order ?? this.order,
    status: status ?? this.status,
    paymentStatus: paymentStatus != null ? paymentStatus() : this.paymentStatus,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [order, status, paymentStatus, failure];
}

/// Chi tiết 1 đơn của con + trạng thái thanh toán (chỉ đọc).
class ParentOrderDetailCubit extends Cubit<ParentOrderDetailState> {
  ParentOrderDetailCubit(this._repository, ParentChildOrder initialOrder)
    : super(ParentOrderDetailState(order: initialOrder));

  final ParentPaymentRepository _repository;
  int _requestId = 0;

  Future<void> started() => _load();

  Future<void> refreshed() => _load();

  Future<void> _load() async {
    final requestId = ++_requestId;
    final current = state.order;
    emit(
      state.copyWith(
        status: ParentOrderDetailStatus.loading,
        failure: () => null,
      ),
    );
    final result = await _repository.getChildOrder(
      current.childId,
      current.id,
      childName: current.childName,
    );
    if (isClosed || requestId != _requestId) return;
    final failure = result.errorOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          status: ParentOrderDetailStatus.failure,
          failure: () => failure,
        ),
      );
      return;
    }
    var order = result.valueOrNull ?? current;

    // Chỉ hỏi payment-status khi đơn còn chờ / đang đối soát
    ParentOrderPaymentStatus? paymentStatus;
    if (order.paymentState == ParentPaymentState.pending ||
        order.paymentState == ParentPaymentState.unknown) {
      final statusResult = await _repository.getPaymentStatus(
        order.childId,
        order.id,
      );
      if (isClosed || requestId != _requestId) return;
      paymentStatus = statusResult.valueOrNull;
      // payment-status mới hơn detail → gộp cả success/failed/unknown
      if (paymentStatus != null) {
        order = order.copyWith(
          status: paymentStatus.status == ParentOrderStatus.unknown
              ? null
              : paymentStatus.status,
          paymentState: paymentStatus.paymentState,
          paidAt: paymentStatus.paidAt,
        );
      }
    }
    emit(
      state.copyWith(
        order: order,
        status: ParentOrderDetailStatus.success,
        paymentStatus: () => paymentStatus,
      ),
    );
  }
}
