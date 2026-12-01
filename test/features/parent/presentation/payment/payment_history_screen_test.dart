import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/history/payment_history_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_preview_data_banner.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

class _Repo extends Mock implements ParentPaymentRepository {}

const _paid = ParentInvoiceModel(
  id: 'inv-1',
  invoiceCode: '#INV-2026-01',
  childId: 'c1',
  childName: 'An',
  childInitials: 'A',
  className: '6A',
  title: 'Học phí tháng 9',
  courseName: 'Toán',
  teacherName: 'Cô Lan',
  durationText: '12 buổi',
  dueDateText: '15/09/2026',
  paidDateText: '10/09/2026',
  status: PaymentInvoiceStatus.paid,
  statusLabel: 'Đã thanh toán',
  lineItems: [InvoiceLineItem(name: 'Học phí', amount: 1400000)],
  originalAmount: 1400000,
  totalAmount: 1400000,
);

void main() {
  group('PaymentHistoryScreen', () {
    _Repo repoWith({required bool isDemo}) {
      final repo = _Repo();
      when(() => repo.isDemoMode).thenReturn(isDemo);
      when(repo.getChildren).thenAnswer(
        (_) async => [
          FamilyScopeChild.sample(id: 'c1', name: 'An', className: '6A'),
        ],
      );
      when(
        () => repo.getPaymentHistory(
          childId: any(named: 'childId'),
          year: any(named: 'year'),
        ),
      ).thenAnswer((_) async => [_paid]);
      return repo;
    }

    testWidgets('should show demo banner and disable receipt PDF', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: PaymentHistoryScreen(repository: repoWith(isDemo: true)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ParentPreviewDataBanner), findsOneWidget);
      final receipt = find.widgetWithText(OutlinedButton, 'Chưa khả dụng');
      expect(receipt, findsOneWidget);
      expect(tester.widget<OutlinedButton>(receipt).onPressed, isNull);

      await tester.tap(receipt, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.textContaining('Đang tải biên lai'), findsNothing);
    });

    testWidgets('should hide demo banner when data is not demo', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: PaymentHistoryScreen(repository: repoWith(isDemo: false)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ParentPreviewDataBanner), findsNothing);
    });
  });
}
