import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/history/payment_history_screen.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

import '../../../../integration/student/support/student_it_harness.dart';

class _Repo extends Mock implements ParentPaymentRepository {}

ParentChildOrder _order(String id, String course, ParentOrderStatus status) =>
    ParentChildOrder(
      id: id,
      orderNumber: id,
      childId: 'c1',
      status: status,
      paymentState: ParentPaymentState.failed,
      items: [ParentOrderItem(id: id, courseName: course, finalPrice: 100)],
      totalAmount: 100,
      createdAt: DateTime(2026, 11),
    );

void main() {
  group('PaymentHistoryScreen', () {
    testWidgets('should filter on server, page and open detail', (
      tester,
    ) async {
      final repo = _Repo();
      when(
        () => repo.getChildOrders(
          'c1',
          childName: any(named: 'childName'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (i) async => Result.success(
          i.namedArguments[#page] == 1
              ? ParentOrderPage(
                  orders: [_order('a', 'Toán', ParentOrderStatus.completed)],
                  totalPages: 2,
                )
              : ParentOrderPage(
                  orders: [_order('b', 'Văn', ParentOrderStatus.cancelled)],
                  page: 2,
                  totalPages: 2,
                ),
        ),
      );
      when(
        () => repo.getChildOrders(
          'c1',
          childName: any(named: 'childName'),
          status: ParentOrderStatus.expired,
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(ParentOrderPage(orders: [])),
      );
      ParentChildOrder? opened;
      await tester.pumpWidget(
        studentApp(
          PaymentHistoryScreen(
            repository: repo,
            children: [FamilyScopeChild.sample(id: 'c1', name: 'An')],
            onOpenOrder: (o) => opened = o,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Toán'), findsOneWidget);
      expect(find.text('Văn'), findsNothing);

      await tester.tap(find.text('Xem thêm'));
      await tester.pumpAndSettle();
      expect(find.text('Văn'), findsOneWidget);
      expect(find.text('Xem thêm'), findsNothing);
      await tester.tap(find.text('Văn'));
      expect(opened?.id, 'b');

      await tester.tap(find.widgetWithText(ChoiceChip, 'Hết hạn'));
      await tester.pumpAndSettle();
      expect(find.text('Không có đơn nào ở trạng thái này.'), findsOneWidget);
    });
  });
}
