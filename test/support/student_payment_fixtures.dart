import 'package:flutter/widgets.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/presentation/commerce/orders/student_order_detail_screen.dart';
import 'package:study/features/student/presentation/commerce/orders/student_orders_screen.dart';
import 'package:study/features/student/presentation/commerce/payment/open_student_payment.dart';
import 'package:study/features/student/presentation/commerce/payment/student_payment_qr_screen.dart';
import 'package:study/features/student/presentation/commerce/payment/student_payment_result_screen.dart';

import 'student_payment_fake.dart';

export 'student_payment_fake.dart';

List<Widget> createStudentPaymentFixtures() {
  final repo = FakeStudentPaymentRepository()
    ..pages = {
      null: Result.success(
        StudentOrderPage(orders: [testPaymentOrder], page: 1, totalPages: 1),
      ),
    };
  return [
    StudentPaymentQrScreen(
      orderId: 'order-1',
      method: StudentPaymentMethod.qrTransfer,
      repository: repo,
    ),
    StudentPaymentResultScreen(
      outcome: StudentPaymentResultOutcome.success,
      orderId: 'order-1',
      order: testPaymentOrder,
      repository: repo,
    ),
    StudentOrdersScreen(repository: repo),
    StudentOrderDetailScreen(orderId: 'order-1', repository: repo),
  ];
}
