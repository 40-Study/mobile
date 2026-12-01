import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/invoice_detail/payment_invoice_detail_screen.dart';
import 'package:study/features/parent/presentation/payment/invoice_detail/widgets/invoice_vat_pdf_card.dart';
import 'package:study/features/parent/presentation/widgets/parent_preview_data_banner.dart';

ParentInvoiceModel _invoice(PaymentInvoiceStatus status) => ParentInvoiceModel(
  id: 'inv-1',
  invoiceCode: '#INV-2026-01',
  childId: 'child',
  childName: 'Nguyễn Minh',
  childInitials: 'M',
  className: '10A1',
  title: 'Học phí tháng 10',
  courseName: 'Toán',
  teacherName: 'Cô Lan',
  durationText: '12 buổi',
  dueDateText: '15/10/2026',
  paidDateText: '10/10/2026',
  status: status,
  statusLabel: 'Trạng thái',
  lineItems: const [InvoiceLineItem(name: 'Học phí', amount: 1400000)],
  originalAmount: 1400000,
  totalAmount: 1400000,
);

void main() {
  group('PaymentInvoiceDetailScreen', () {
    Future<void> pump(WidgetTester tester, ParentInvoiceModel invoice) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: PaymentInvoiceDetailScreen(invoice: invoice),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should show demo banner and disable share and VAT PDF', (
      tester,
    ) async {
      await pump(tester, _invoice(PaymentInvoiceStatus.unpaid));

      expect(find.byType(ParentPreviewDataBanner), findsOneWidget);
      final share = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.share_outlined),
      );
      expect(share.onPressed, isNull);

      final pdfButton = find.descendant(
        of: find.byType(InvoiceVatPdfCard),
        matching: find.byType(OutlinedButton),
      );
      expect(tester.widget<OutlinedButton>(pdfButton).onPressed, isNull);
      expect(find.text('Chưa khả dụng'), findsOneWidget);

      await tester.tap(pdfButton, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('should disable receipt download for paid invoice', (
      tester,
    ) async {
      await pump(tester, _invoice(PaymentInvoiceStatus.paid));

      final receipt = find.widgetWithText(
        OutlinedButton,
        'Biên lai (Chưa khả dụng)',
      );
      expect(receipt, findsOneWidget);
      expect(tester.widget<OutlinedButton>(receipt).onPressed, isNull);
      await tester.tap(receipt, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.textContaining('Đang tải biên lai'), findsNothing);
    });

    testWidgets('should copy invoice code to clipboard before confirming', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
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

      await pump(tester, _invoice(PaymentInvoiceStatus.unpaid));
      await tester.tap(find.text('#INV-2026-01'));
      await tester.pump();

      expect(copied, '#INV-2026-01');
      expect(find.text('Đã sao chép mã hóa đơn: #INV-2026-01'), findsOneWidget);
    });
  });
}
