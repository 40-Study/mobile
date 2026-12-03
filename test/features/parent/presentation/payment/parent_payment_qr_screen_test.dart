import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/qr/parent_payment_qr_screen.dart';
import 'package:study/features/parent/presentation/payment/result/parent_payment_result_screen.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

import '../../../../integration/student/support/student_it_harness.dart';

class _Repo extends Mock implements ParentPaymentRepository {}

final _now = DateTime(2026, 12, 2, 9);

final _order = ParentChildOrder(
  id: 'o1',
  orderNumber: 'DH1',
  childId: 'c1',
  childName: 'An',
  status: ParentOrderStatus.pending,
  paymentState: ParentPaymentState.pending,
  totalAmount: 1200000,
  createdAt: DateTime(2026, 12, 2),
  expiresAt: DateTime(2026, 12, 2, 23, 59),
);

ParentPaymentIntent _intent({String bank = 'MB Bank'}) => ParentPaymentIntent(
  orderId: 'o1',
  paymentCode: 'PAY261202090000abcd1234',
  amount: 1200000,
  expiresAt: _now.add(const Duration(minutes: 14, seconds: 52)),
  bankName: bank,
  accountNumber: '080123456789',
  accountName: 'CTCP 40STUDY',
  transferContent: '40STUDY PAY261202090000abcd1234',
);

void main() {
  group('ParentPaymentQrScreen', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(
        () => repo.createPaymentIntent(
          'c1',
          'o1',
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenAnswer((_) async => Result.success(_intent()));
    });

    Future<void> pump(WidgetTester tester) async {
      setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        studentApp(
          ParentPaymentQrScreen(
            order: _order,
            repository: repo,
            clock: () => _now,
            idempotencyKeyFactory: () => 'key-1',
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('should show amount, VietQR, countdown and copy rows', (
      tester,
    ) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pump(tester);

      expect(find.text('1.200.000 đ'), findsOneWidget);
      expect(find.byKey(const Key('parent_payment_qr_image')), findsOneWidget);
      expect(find.text('Hết hạn sau 14:52'), findsOneWidget);
      expect(find.text('Chuyển xong thì bấm nút bên dưới.'), findsOneWidget);
      expect(find.text('080123456789'), findsOneWidget);
      expect(find.text('1.200.000'), findsOneWidget);
      expect(find.text('40STUDY PAY261202090000abcd1234'), findsOneWidget);
      expect(find.text('Tôi đã chuyển khoản'), findsOneWidget);

      await tester.tap(find.byTooltip('Sao chép Số tiền'));
      await tester.pump();
      expect(copied, ['1200000']);
      expect(find.text('Đã sao chép Số tiền'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('should fall back to text when bank has no VietQR BIN', (
      tester,
    ) async {
      when(
        () => repo.createPaymentIntent(
          'c1',
          'o1',
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenAnswer((_) async => Result.success(_intent(bank: 'Vietcombank')));
      await pump(tester);

      expect(find.byKey(const Key('parent_payment_qr_image')), findsNothing);
      expect(
        find.text('Chuyển khoản theo thông tin bên dưới.'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('should show checking then next auto check delay', (
      tester,
    ) async {
      final check = Completer<ApiResult<ParentOrderPaymentStatus>>();
      when(() => repo.checkPayment('c1', 'o1')).thenAnswer((_) => check.future);
      await pump(tester);

      await tester.tap(find.text('Tôi đã chuyển khoản'));
      await tester.pump();
      expect(find.text('Đang kiểm tra…'), findsWidgets);

      check.complete(
        const Result.success(
          ParentOrderPaymentStatus(
            status: ParentOrderStatus.processing,
            paymentState: ParentPaymentState.pending,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(
        find.text('Chưa thấy giao dịch. App sẽ kiểm tra lại sau 15 giây.'),
        findsOneWidget,
      );
      expect(find.text('Kiểm tra lại'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('should open success result when payment is found', (
      tester,
    ) async {
      when(() => repo.checkPayment('c1', 'o1')).thenAnswer(
        (_) async => const Result.success(
          ParentOrderPaymentStatus(
            status: ParentOrderStatus.completed,
            paymentState: ParentPaymentState.success,
          ),
        ),
      );
      await pump(tester);

      await tester.tap(find.text('Tôi đã chuyển khoản'));
      await tester.pumpAndSettle();

      expect(find.byType(ParentPaymentResultScreen), findsOneWidget);
      expect(find.text('Đã thanh toán'), findsOneWidget);
      expect(find.byType(ParentPaymentQrScreen), findsNothing);
    });

    testWidgets('should not overflow at 320 px with large text', (
      tester,
    ) async {
      setViewport(tester, const Size(320, 640), textScale: 2);
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(
          studentApp(
            ParentPaymentQrScreen(
              order: _order,
              repository: repo,
              clock: () => _now,
            ),
            themeMode: mode,
          ),
        );
        await tester.pump();
        await tester.pump();
        expectNoRenderErrors(tester);
        for (final outcome in ParentPaymentOutcome.values) {
          await tester.pumpWidget(
            studentApp(
              ParentPaymentResultScreen(
                outcome: outcome,
                order: _order,
                repository: repo,
              ),
              themeMode: mode,
            ),
          );
          await tester.pump();
          expectNoRenderErrors(tester);
        }
      }
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('should show create error with retry', (tester) async {
      when(
        () => repo.createPaymentIntent(
          'c1',
          'o1',
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      await pump(tester);

      expect(find.text('Không tạo được mã thanh toán'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });
  });

  group('ParentPaymentResultScreen', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    Future<void> pump(
      WidgetTester tester,
      ParentPaymentOutcome outcome, {
      Future<void> Function(Uint8List, String)? saver,
    }) async {
      setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        studentApp(
          ParentPaymentResultScreen(
            outcome: outcome,
            order: _order,
            repository: repo,
            amount: 1200000,
            receiptSaver: saver ?? (_, _) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('success should show amount, order and download receipt', (
      tester,
    ) async {
      final saved = <String>[];
      when(
        () => repo.getReceipt('c1', 'o1'),
      ).thenAnswer((_) async => Result.success(Uint8List.fromList([37, 80])));
      await pump(
        tester,
        ParentPaymentOutcome.success,
        saver: (bytes, name) async => saved.add(name),
      );

      expect(find.text('Đã thanh toán'), findsOneWidget);
      expect(find.text('1.200.000 đ'), findsOneWidget);
      expect(find.text('DH1'), findsOneWidget);
      await tester.tap(find.text('Tải biên lai'));
      await tester.pumpAndSettle();
      expect(saved, ['bien-lai-DH1.pdf']);
    });

    testWidgets('success should show snackbar when receipt fails', (
      tester,
    ) async {
      when(() => repo.getReceipt('c1', 'o1')).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 500)),
      );
      await pump(tester, ParentPaymentOutcome.success);

      await tester.tap(find.text('Tải biên lai'));
      await tester.pumpAndSettle();
      expect(find.text('Không tải được biên lai.'), findsOneWidget);
    });

    testWidgets('expired should warn not to transfer again', (tester) async {
      await pump(tester, ParentPaymentOutcome.expired);

      expect(find.text('Mã QR đã hết hạn'), findsOneWidget);
      expect(find.text('Đã chuyển thì đừng chuyển lại.'), findsOneWidget);
      expect(find.text('Xem đơn'), findsOneWidget);
    });

    testWidgets('check failed should offer retry', (tester) async {
      await pump(tester, ParentPaymentOutcome.checkFailed);

      expect(find.text('Chưa kiểm tra được'), findsOneWidget);
      expect(find.text('Kiểm tra lại'), findsOneWidget);
    });
  });
}
