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

ParentChildOrder _order(
  String id,
  String course,
  ParentOrderStatus status, {
  int year = 2026,
}) => ParentChildOrder(
  id: id,
  orderNumber: id,
  childId: 'c1',
  status: status,
  paymentState: ParentPaymentState.failed,
  items: [ParentOrderItem(id: id, courseName: course, finalPrice: 100)],
  totalAmount: 100,
  createdAt: DateTime(year, 11),
);

void main() {
  group('PaymentHistoryScreen', () {
    testWidgets('should page, group by year and open detail', (tester) async {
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
                  orders: [
                    _order('b', 'Văn', ParentOrderStatus.cancelled, year: 2025),
                  ],
                  page: 2,
                  totalPages: 2,
                ),
        ),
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

      expect(find.text('Tháng 11'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Hết hạn'), findsNothing);

      await tester.tap(find.text('Xem thêm'));
      await tester.pumpAndSettle();
      expect(find.text('Xem thêm'), findsNothing);
      // Đơn năm cũ nằm ở chip năm riêng
      expect(find.text('Văn'), findsNothing);
      await tester.tap(find.widgetWithText(ChoiceChip, '2025'));
      await tester.pumpAndSettle();
      expect(find.text('Văn'), findsOneWidget);
      expect(find.text('Toán'), findsNothing);
      await tester.tap(find.text('Văn'));
      expect(opened?.id, 'b');
    });
  });
}
