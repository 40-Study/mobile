import 'package:flutter/material.dart';

import 'student_orders_screen.dart';

/// Mở "Đơn hàng của tôi"
Future<void> openStudentOrders(BuildContext context) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const StudentOrdersScreen()),
    );
