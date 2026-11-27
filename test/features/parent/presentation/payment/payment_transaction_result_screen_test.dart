import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/result/payment_transaction_result_screen.dart';
import 'package:study/features/parent/presentation/payment/result/widgets/transaction_detail_card.dart';
import 'package:study/features/parent/repository/parent_payment_repository_impl.dart';

PaymentTransactionResult _result({
  required PaymentTransactionStatus status,
  required bool isDemo,
}) => PaymentTransactionResult(
  transactionId: 'TXN-1',
  invoiceId: 'inv-1',
  amount: 1000000,
  status: status,
  statusTitle: 'Tiêu đề',
  message: 'Nội dung',
  paymentMethod: PaymentMethodType.vietQr,
  timestamp: DateTime(2026, 11, 27),
  idempotencyKey: 'k-1',
  isDemo: isDemo,
);

void main() {
  group('PaymentTransactionResultScreen', () {
    testWidgets('should label demo result and hide receipt', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: PaymentTransactionResultScreen(
            initialResult: _result(
              status: PaymentTransactionStatus.success,
              isDemo: true,
            ),
          ),
        ),
      );

      expect(find.textContaining('KẾT QUẢ DEMO'), findsOneWidget);
      expect(find.text('Xem biên lai điện tử (PDF)'), findsNothing);
    });

    testWidgets('should keep pending after demo status check', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: PaymentTransactionResultScreen(
            initialResult: _result(
              status: PaymentTransactionStatus.pending,
              isDemo: true,
            ),
            repository: ParentPaymentRepositoryImpl(
              enablePreviewFallback: true,
            ),
          ),
        ),
      );

      expect(
        find.byType(PopupMenuButton<PaymentTransactionStatus>),
        findsNothing,
      );
      final checkButton = find.widgetWithText(
        FilledButton,
        'Kiểm tra lại trạng thái',
      );
      await tester.ensureVisible(checkButton);
      await tester.tap(checkButton);
      await tester.pump();
      expect(tester.widget<FilledButton>(checkButton).onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(checkButton).onPressed, isNotNull);
      expect(
        find.textContaining('Demo: chưa có server đối soát'),
        findsWidgets,
      );

      expect(find.text('Kiểm tra lại trạng thái'), findsOneWidget);
      expect(find.text('Xem biên lai điện tử (PDF)'), findsNothing);
      expect(find.textContaining('KẾT QUẢ DEMO'), findsOneWidget);
    });
  });
  group('TransactionDetailCard', () {
    for (final succeeds in [true, false]) {
      testWidgets('should await clipboard confirmation (success=$succeeds)', (
        tester,
      ) async {
        final write = Completer<void>();
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') await write.future;
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: Scaffold(
              body: TransactionDetailCard(
                result: _result(
                  status: PaymentTransactionStatus.pending,
                  isDemo: false,
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byIcon(Icons.copy_rounded).first);
        await tester.pump();
        expect(find.byType(SnackBar), findsNothing);

        if (succeeds) {
          write.complete();
        } else {
          write.completeError(PlatformException(code: 'denied'));
        }
        await tester.pumpAndSettle();
        expect(
          find.text('Đã sao chép.'),
          succeeds ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Không sao chép được.'),
          succeeds ? findsNothing : findsOneWidget,
        );
      });
    }
  });
}
