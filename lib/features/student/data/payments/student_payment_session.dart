import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';

import 'student_payment_models.dart';
import 'student_payment_repository.dart';

/// Một lượt chuyển khoản: đơn khoá học hoặc gói xu, cùng màn QR
abstract interface class StudentPaymentSession {
  /// Có thể huỷ từ màn QR (chỉ đơn khoá học)
  bool get cancellable;

  Future<ApiResult<StudentPaymentIntent>> start();

  /// [manual] = user bấm "Tôi đã chuyển"; tự kiểm tra thì false
  Future<ApiResult<StudentPaymentCheck>> check({required bool manual});

  Future<ApiResult<void>> cancel();
}

class OrderPaymentSession implements StudentPaymentSession {
  OrderPaymentSession(this._repository, this.orderId, this.paymentMethod);

  final StudentPaymentRepository _repository;
  final String orderId;
  final String paymentMethod;

  @override
  bool get cancellable => true;

  // Kèm GET đơn để có mã đơn + khoá; lỗi phần này thì bỏ qua
  @override
  Future<ApiResult<StudentPaymentIntent>> start() async {
    final (intent, order) = await (
      _repository.createPaymentIntent(orderId, paymentMethod),
      _repository.order(orderId),
    ).wait;
    return intent.map((i) => i.withOrder(order.valueOrNull));
  }

  // Manual → POST check-payment (ghi nhận đã chuyển); auto → GET payment-status
  @override
  Future<ApiResult<StudentPaymentCheck>> check({required bool manual}) => manual
      ? _repository.checkPayment(orderId)
      : _repository.paymentStatus(orderId);

  @override
  Future<ApiResult<void>> cancel() => _repository.cancelOrder(orderId);
}

class CoinPaymentSession implements StudentPaymentSession {
  CoinPaymentSession(this._repository, this.purchase);

  final StudentPaymentRepository _repository;
  final CoinPurchase purchase;

  @override
  bool get cancellable => false;

  @override
  Future<ApiResult<StudentPaymentIntent>> start() async {
    if (purchase.status == CoinPurchaseStatus.completed) {
      return const Result.failure(
        ServerFailure(code: 'ERR_ORDER_ALREADY_PAID'),
      );
    }
    final intent = purchase.intent;
    return intent == null
        ? const Result.failure(ServerFailure(code: 'ERR_ORDER_NOT_PAYABLE'))
        : Result.success(intent);
  }

  // Coin chỉ có verify (tra ngân hàng) cho cả hai kiểu kiểm tra
  @override
  Future<ApiResult<StudentPaymentCheck>> check({required bool manual}) async {
    final result = await _repository.verifyCoinPurchase(purchase.id);
    return result.when(
      success: (p) => Result.success(
        StudentPaymentCheck(
          outcome: switch (p.status) {
            CoinPurchaseStatus.completed => StudentPaymentOutcome.paid,
            CoinPurchaseStatus.pending ||
            CoinPurchaseStatus.unknown => StudentPaymentOutcome.waiting,
            CoinPurchaseStatus.failed ||
            CoinPurchaseStatus.refunded => StudentPaymentOutcome.failed,
          },
        ),
      ),
      failure: (f) => f.code == 'ERR_PAYMENT_PROVIDER_UNAVAILABLE'
          // 503: chưa tra được ngân hàng, không phải lỗi cuối
          ? const Result.success(
              StudentPaymentCheck(
                outcome: StudentPaymentOutcome.waiting,
                bankUnavailable: true,
              ),
            )
          : Result.failure(f),
    );
  }

  @override
  Future<ApiResult<void>> cancel() async =>
      const Result.failure(UnknownFailure());
}
