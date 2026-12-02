import 'package:flutter/material.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_screen.dart';
import 'package:study/features/parent/presentation/learning/progress/parent_progress_screen.dart';
import 'package:study/features/parent/presentation/payment/history/payment_history_screen.dart';
import 'package:study/features/parent/presentation/payment/order_detail/parent_order_detail_screen.dart';
import 'package:study/features/parent/presentation/payment/qr/parent_payment_qr_screen.dart';
import 'package:study/features/parent/presentation/payment/result/parent_payment_result_screen.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/features/parent/repository/parent_payment_repository_impl.dart';

final _order = ParentChildOrder(
  id: 'order',
  orderNumber: 'ORD-2026-01',
  childId: 'child',
  childName: 'Minh',
  status: ParentOrderStatus.pending,
  paymentState: ParentPaymentState.pending,
  items: const [
    ParentOrderItem(
      id: 'item',
      courseName: 'Toán',
      className: '10A1',
      finalPrice: 1400000,
    ),
  ],
  totalAmount: 1400000,
  createdAt: DateTime(2026, 10, 6),
  expiresAt: DateTime(2099),
);

List<Widget> createParentFlowFixtures() => [
  ParentHomeworkScreen(repository: ParentLearningRepositoryImpl()),
  ParentHomeworkDetailScreen(
    homeworkId: 'hw-minh-toan-1',
    childId: ParentLearningRepositoryImpl.studentMinhId,
    repository: ParentLearningRepositoryImpl(),
  ),
  ParentProgressScreen(repository: ParentLearningRepositoryImpl()),
  PaymentHistoryScreen(
    repository: ParentPaymentRepositoryImpl(enablePreviewFallback: false),
    children: const [],
    onOpenOrder: (_) {},
  ),
  ParentOrderDetailScreen(
    order: _order,
    repository: ParentPaymentRepositoryImpl(enablePreviewFallback: false),
  ),
  ParentPaymentQrScreen(
    order: _order,
    repository: ParentPaymentRepositoryImpl(enablePreviewFallback: false),
  ),
  ParentPaymentResultScreen(
    outcome: ParentPaymentOutcome.success,
    order: _order,
    repository: ParentPaymentRepositoryImpl(enablePreviewFallback: false),
  ),
];
