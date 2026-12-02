import 'package:flutter/material.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import '../order_detail/parent_order_detail_screen.dart';
import '../widgets/payment_formatters.dart';
import '../widgets/receipt_button.dart';

enum ParentPaymentOutcome { success, expired, checkFailed }

/// Kết cục luồng VietQR: thành công / hết hạn / lỗi kiểm tra. Không pháo hoa, không thẻ.
class ParentPaymentResultScreen extends StatelessWidget {
  const ParentPaymentResultScreen({
    super.key,
    required this.outcome,
    required this.order,
    required this.repository,
    this.amount,
    this.latePaymentReceived = false,
    this.clock = DateTime.now,
    this.receiptSaver = shareReceiptPdf,
  });

  final ParentPaymentOutcome outcome;
  final ParentChildOrder order;
  final ParentPaymentRepository repository;
  final double? amount;
  final bool latePaymentReceived;
  final DateTime Function() clock;
  final ReceiptSaver receiptSaver;

  // Về tab Học phí (route gốc của shell)
  void _backToTuition(BuildContext context) =>
      Navigator.of(context).popUntil((r) => r.isFirst);

  void _close(BuildContext context) {
    if (outcome == ParentPaymentOutcome.checkFailed) {
      Navigator.of(context).pop(false);
    } else {
      _backToTuition(context);
    }
  }

  void _viewOrder(BuildContext context) {
    Navigator.of(context).pushReplacement(
      parentScopedRoute<void>(
        context,
        (_) => ParentOrderDetailScreen(
          order: order,
          repository: repository,
          clock: clock,
          receiptSaver: receiptSaver,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    final (
      IconData icon,
      Color tone,
      String title,
      String text,
    ) = switch (outcome) {
      ParentPaymentOutcome.success => (
        Icons.check_circle_rounded,
        tokens.success,
        l10n.parentP4StateSuccess,
        l10n.parentPayResultSuccessText,
      ),
      ParentPaymentOutcome.expired => (
        Icons.schedule_rounded,
        tokens.warningText,
        l10n.parentPayResultExpiredTitle,
        latePaymentReceived
            ? l10n.parentPayLateNote
            : l10n.parentPayTransferNote,
      ),
      ParentPaymentOutcome.checkFailed => (
        Icons.wifi_off_rounded,
        cs.error,
        l10n.parentPayResultErrorTitle,
        l10n.parentPayResultErrorText,
      ),
    };

    final actions = switch (outcome) {
      ParentPaymentOutcome.success => [
        ReceiptButton(
          order: order,
          repository: repository,
          saver: receiptSaver,
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          key: const Key('parent_payment_result_back'),
          label: l10n.parentPayBackToTuition,
          onPressed: () => _backToTuition(context),
        ),
      ],
      ParentPaymentOutcome.expired => [
        AppButton(
          key: const Key('parent_payment_result_view_order'),
          label: l10n.parentPayViewOrder,
          onPressed: () => _viewOrder(context),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.parentPayBackToTuition,
          variant: AppButtonVariant.secondary,
          onPressed: () => _backToTuition(context),
        ),
      ],
      ParentPaymentOutcome.checkFailed => [
        AppButton(
          key: const Key('parent_payment_result_recheck'),
          label: l10n.parentPayQrRecheck,
          icon: Icons.replay_rounded,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.parentPayBackToTuition,
          variant: AppButtonVariant.secondary,
          onPressed: () => _backToTuition(context),
        ),
      ],
    };

    return PopScope(
      canPop: outcome == ParentPaymentOutcome.checkFailed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToTuition(context);
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => _close(context),
          ),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              Icon(icon, size: 56, color: tone),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  title,
                  key: Key('parent_payment_result_${outcome.name}'),
                  textAlign: TextAlign.center,
                  style: tt.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                text,
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              if (outcome == ParentPaymentOutcome.success) ...[
                const SizedBox(height: AppSpacing.xl),
                _Kv(
                  label: l10n.parentPayQrAmount,
                  value: formatVnd(amount ?? order.totalAmount),
                ),
                const Divider(height: 1, thickness: 0.5),
                _Kv(
                  label: l10n.parentPayResultOrderCode,
                  value: order.orderNumber,
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

class _Kv extends StatelessWidget {
  const _Kv({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
