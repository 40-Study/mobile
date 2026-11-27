import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/checkout/payment_checkout_screen.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

class _Repo extends Mock implements ParentPaymentRepository {}

const _invoice = ParentInvoiceModel(
  id: 'inv-1',
  invoiceCode: '#INV-1',
  childId: 'c1',
  childName: 'Nguyễn An',
  childInitials: 'NA',
  className: '6A',
  title: 'An — Học phí',
  courseName: 'Toán',
  teacherName: 'GV',
  durationText: '8 buổi',
  dueDateText: '01/12/2026',
  status: PaymentInvoiceStatus.unpaid,
  statusLabel: 'Chưa đóng',
  lineItems: [InvoiceLineItem(name: 'Học phí', amount: 1000000)],
  originalAmount: 1000000,
  totalAmount: 1000000,
);

void main() {
  setUpAll(() => registerFallbackValue(PaymentMethodType.vietQr));

  group('PaymentCheckoutScreen', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    Future<void> pumpScreen(
      WidgetTester tester, {
      void Function(PaymentTransactionResult)? onCompleted,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: PaymentCheckoutScreen(
            invoice: _invoice,
            repository: repo,
            onPaymentCompleted: onCompleted,
          ),
        ),
      );
      await tester.pump();
    }

    for (final preview in [false, true]) {
      testWidgets('should hide transfer instructions with preview=$preview', (
        tester,
      ) async {
        when(() => repo.isOnlinePaymentAvailable).thenReturn(preview);
        when(() => repo.isDemoMode).thenReturn(preview);
        await pumpScreen(tester);

        expect(find.text('Số tài khoản'), findsNothing);
        expect(find.text('Chủ tài khoản'), findsNothing);
        expect(find.text('Nội dung CK'), findsNothing);
        expect(find.textContaining('Quét mã'), findsNothing);
        expect(
          find.byIcon(Icons.qr_code_2_rounded),
          preview ? findsOneWidget : findsNothing,
        );
        expect(find.byIcon(Icons.copy_rounded), findsNothing);
        expect(
          find.text('VietQR mô phỏng'),
          preview ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('should disable pay button when payment unavailable', (
      tester,
    ) async {
      when(() => repo.isOnlinePaymentAvailable).thenReturn(false);
      when(() => repo.isDemoMode).thenReturn(false);

      await pumpScreen(tester);

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(find.text('Chưa khả dụng'), findsOneWidget);
      expect(find.text('Thanh toán trực tuyến chưa khả dụng.'), findsOneWidget);
      verifyNever(
        () => repo.submitPayment(
          invoiceId: any(named: 'invoiceId'),
          method: any(named: 'method'),
          idempotencyKey: any(named: 'idempotencyKey'),
          vatInfo: any(named: 'vatInfo'),
        ),
      );
    });

    testWidgets('should submit only once when pay is tapped twice', (
      tester,
    ) async {
      when(() => repo.isOnlinePaymentAvailable).thenReturn(true);
      when(() => repo.isDemoMode).thenReturn(true);
      final completer = Completer<PaymentTransactionResult>();
      when(
        () => repo.submitPayment(
          invoiceId: any(named: 'invoiceId'),
          method: any(named: 'method'),
          idempotencyKey: any(named: 'idempotencyKey'),
          vatInfo: any(named: 'vatInfo'),
        ),
      ).thenAnswer((_) => completer.future);

      await pumpScreen(tester, onCompleted: (_) {});
      expect(find.textContaining('DEMO'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Mô phỏng thanh toán'),
        findsOneWidget,
      );
      expect(find.text('Xác nhận đã chuyển khoản'), findsNothing);

      final payButton = find.byType(FilledButton);
      await tester.ensureVisible(payButton);
      await tester.tap(payButton);
      await tester.pump();
      await tester.tap(payButton, warnIfMissed: false);
      await tester.pump();

      verify(
        () => repo.submitPayment(
          invoiceId: 'inv-1',
          method: any(named: 'method'),
          idempotencyKey: any(named: 'idempotencyKey'),
          vatInfo: any(named: 'vatInfo'),
        ),
      ).called(1);

      completer.completeError(Exception('network'));
      await tester.pump();
    });

    testWidgets('should reuse idempotency key when retrying after error', (
      tester,
    ) async {
      when(() => repo.isOnlinePaymentAvailable).thenReturn(true);
      when(() => repo.isDemoMode).thenReturn(true);
      final keys = <String>[];
      when(
        () => repo.submitPayment(
          invoiceId: any(named: 'invoiceId'),
          method: any(named: 'method'),
          idempotencyKey: any(named: 'idempotencyKey'),
          vatInfo: any(named: 'vatInfo'),
        ),
      ).thenAnswer((inv) async {
        keys.add(inv.namedArguments[#idempotencyKey] as String);
        throw Exception('network');
      });

      await pumpScreen(tester);
      final payButton = find.byType(FilledButton);
      await tester.ensureVisible(payButton);
      await tester.tap(payButton);
      await tester.pumpAndSettle();
      await tester.tap(payButton);
      await tester.pumpAndSettle();

      expect(keys, hasLength(2));
      expect(keys.toSet(), hasLength(1));
    });
  });
}
