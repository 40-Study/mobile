import 'package:flutter/material.dart';

/// Phương thức thanh toán học viên chọn ở bước xác nhận đơn
enum StudentPaymentMethod {
  qrTransfer('qr_transfer'),
  bankTransfer('bank_transfer');

  const StudentPaymentMethod(this.apiValue);

  /// Giá trị gửi lên POST /orders/:id/payment-intent
  final String apiValue;
}

/// Mở màn thanh toán QR cho đơn [orderId]
Future<void> openStudentPayment(
  BuildContext context, {
  required String orderId,
  required StudentPaymentMethod method,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(
    builder: (_) => _PendingPayment(orderId: orderId, method: method),
  ),
);

/// Mở chi tiết đơn [orderId]
Future<void> openStudentOrderDetail(
  BuildContext context, {
  required String orderId,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(builder: (_) => const _PendingPayment(orderId: '')),
);

// Placeholder tạm, thay bằng màn thật ở commit sau
class _PendingPayment extends StatelessWidget {
  const _PendingPayment({required this.orderId, this.method});

  final String orderId;
  final StudentPaymentMethod? method;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: const Center(child: CircularProgressIndicator()),
  );
}
