import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/presentation/commerce/orders/student_order_detail_screen.dart';
import 'package:study/features/student/presentation/commerce/payment/open_student_payment.dart';
import 'package:study/features/student/presentation/commerce/payment/student_payment_qr_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../support/student_payment_fake.dart';

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: child,
);

class _Timer implements Timer {
  @override
  void cancel() {}
  @override
  bool get isActive => true;
  @override
  int get tick => 0;
}

void main() {
  group('StudentPaymentQrScreen', () {
    testWidgets('should show QR, amount and check once on confirm', (
      tester,
    ) async {
      final repo = FakeStudentPaymentRepository();
      await tester.pumpWidget(
        _app(
          StudentPaymentQrScreen(
            orderId: 'order-1',
            method: StudentPaymentMethod.qrTransfer,
            repository: repo,
            timerFactory: (_, _) => _Timer(),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('student_payment_qr_image')), findsOneWidget);
      expect(find.text('1.790.000 đ'), findsOneWidget);
      expect(find.textContaining('DH24120017'), findsOneWidget);
      expect(repo.calls.where((c) => c == 'check'), isEmpty);

      await tester.tap(find.byKey(const Key('student_payment_confirm')));
      await tester.pump();
      expect(repo.calls.where((c) => c == 'check').length, 1);
      expect(find.byKey(const Key('student_payment_recheck')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('bank transfer should show copy rows without QR', (
      tester,
    ) async {
      final repo = FakeStudentPaymentRepository();
      await tester.pumpWidget(
        _app(
          StudentPaymentQrScreen(
            orderId: 'order-1',
            method: StudentPaymentMethod.bankTransfer,
            repository: repo,
            timerFactory: (_, _) => _Timer(),
          ),
        ),
      );
      await tester.pump();
      expect(repo.calls, contains('intent:bank_transfer'));
      expect(find.byKey(const Key('student_payment_qr_image')), findsNothing);
      expect(find.text('40STUDY PAYABC'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('StudentOrderDetailScreen', () {
    testWidgets('pending order should offer continue and cancel', (
      tester,
    ) async {
      final repo = FakeStudentPaymentRepository();
      await tester.pumpWidget(
        _app(StudentOrderDetailScreen(orderId: 'order-1', repository: repo)),
      );
      await tester.pump();
      expect(
        find.byKey(const Key('student_order_continue_pay')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('student_order_cancel')), findsOneWidget);

      await tester.tap(find.byKey(const Key('student_order_cancel')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('payment_confirm_sheet_ok')));
      await tester.pumpAndSettle();
      expect(repo.calls.where((c) => c == 'cancel').length, 1);
    });

    testWidgets('completed order should have no footer', (tester) async {
      final repo = FakeStudentPaymentRepository()
        ..orderResult = Result.success(
          StudentOrder(
            id: 'o',
            orderNumber: 'DH2',
            status: StudentOrderStatus.completed,
            subtotal: 1,
            discountAmount: 0,
            taxAmount: 0,
            totalAmount: 1,
            items: const [],
            createdAt: DateTime(2026),
            paidAt: DateTime(2026),
          ),
        );
      await tester.pumpWidget(
        _app(StudentOrderDetailScreen(orderId: 'o', repository: repo)),
      );
      await tester.pump();
      expect(find.byKey(const Key('student_order_continue_pay')), findsNothing);
      expect(find.text('Đã nhận tiền'), findsOneWidget);
    });
  });
}
