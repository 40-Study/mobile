import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';

enum ParentPaymentQrStatus {
  /// Đang tạo phiên (payment-intent)
  creating,

  /// Tạo phiên lỗi; xem [ParentPaymentQrState.canRetryCreate]
  createFailure,

  /// Có mã, chờ phụ huynh chuyển khoản
  waiting,

  /// Đang gọi check-payment / payment-status
  checking,

  /// Chưa thấy tiền, đã hẹn kiểm tra lại (backoff)
  notFound,

  /// Hết lượt tự kiểm tra — chờ bấm "Kiểm tra lại"
  exhausted,

  /// Lần kiểm tra do người dùng bấm bị lỗi mạng/ngân hàng
  checkFailure,

  /// Kết quả cuối: đã thanh toán
  success,

  /// Kết quả cuối: mã/đơn hết hạn
  expired,
}

@immutable
class ParentPaymentQrState extends Equatable {
  const ParentPaymentQrState({
    required this.order,
    this.status = ParentPaymentQrStatus.creating,
    this.intent,
    this.paymentStatus,
    this.nextCheckDelay,
    this.canRetryCreate = true,
    this.failure,
  });

  final ParentChildOrder order;
  final ParentPaymentQrStatus status;
  final ParentPaymentIntent? intent;

  /// Kết quả kiểm tra gần nhất (bank_unavailable, late_payment_received…)
  final ParentOrderPaymentStatus? paymentStatus;

  /// Khoảng chờ tới lần tự kiểm tra kế tiếp (status notFound)
  final Duration? nextCheckDelay;
  final bool canRetryCreate;
  final Failure? failure;

  bool get isFinal =>
      status == ParentPaymentQrStatus.success ||
      status == ParentPaymentQrStatus.expired;

  ParentPaymentQrState copyWith({
    ParentPaymentQrStatus? status,
    ParentPaymentIntent? Function()? intent,
    ParentOrderPaymentStatus? Function()? paymentStatus,
    Duration? Function()? nextCheckDelay,
    bool? canRetryCreate,
    Failure? Function()? failure,
  }) => ParentPaymentQrState(
    order: order,
    status: status ?? this.status,
    intent: intent != null ? intent() : this.intent,
    paymentStatus: paymentStatus != null ? paymentStatus() : this.paymentStatus,
    nextCheckDelay: nextCheckDelay != null
        ? nextCheckDelay()
        : this.nextCheckDelay,
    canRetryCreate: canRetryCreate ?? this.canRetryCreate,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    order,
    status,
    intent,
    paymentStatus,
    nextCheckDelay,
    canRetryCreate,
    failure,
  ];
}
