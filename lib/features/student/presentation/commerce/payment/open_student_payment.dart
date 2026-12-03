import 'package:flutter/material.dart';

import '../orders/student_order_detail_screen.dart';
import 'student_payment_qr_screen.dart';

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
    builder: (_) => StudentPaymentQrScreen(orderId: orderId, method: method),
  ),
);

/// Mở chi tiết đơn [orderId]
Future<void> openStudentOrderDetail(
  BuildContext context, {
  required String orderId,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(
    builder: (_) => StudentOrderDetailScreen(orderId: orderId),
  ),
);
