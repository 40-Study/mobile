import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/widgets/payment_formatters.dart';
import 'package:study/l10n/app_localizations_vi.dart';

void main() {
  group('orderDisplayStatus', () {
    final l10n = AppLocalizationsVi();
    final now = DateTime(2026, 12, 3);

    ParentChildOrder order(ParentPaymentState state) => ParentChildOrder(
      id: 'o1',
      orderNumber: 'N1',
      childId: 'c1',
      status: ParentOrderStatus.pending,
      paymentState: state,
      totalAmount: 699000,
      createdAt: now,
    );

    test('should mark reconciling order as warning, not like completed', () {
      final status = orderDisplayStatus(
        l10n,
        order(ParentPaymentState.unknown),
        now,
      );

      expect(status.label, l10n.parentPayReconciling);
      expect(status.tone, OrderTone.warning);
    });
  });

  group('ParentOrderStatus', () {
    test('should parse backend failed status with its own label', () {
      final status = ParentOrderStatus.parse('failed');
      expect(status, ParentOrderStatus.failed);
      expect(
        orderStatusLabel(AppLocalizationsVi(), status),
        'Không thành công',
      );
    });
  });
}
