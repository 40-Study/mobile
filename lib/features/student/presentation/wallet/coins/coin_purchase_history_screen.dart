import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';
import 'package:study/features/student/presentation/commerce/payment/payment_failure_text.dart';
import 'package:study/features/student/presentation/commerce/payment/student_payment_qr_screen.dart';
import 'package:study/features/student/presentation/commerce/payment/widgets/payment_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'cubit/coin_purchase_history_cubit.dart';

/// Lịch sử mua xu; lượt còn chờ bấm vào để mở lại màn QR.
class CoinPurchaseHistoryScreen extends StatefulWidget {
  const CoinPurchaseHistoryScreen({super.key, this.repository});

  final StudentPaymentRepository? repository;

  @override
  State<CoinPurchaseHistoryScreen> createState() =>
      _CoinPurchaseHistoryScreenState();
}

class _CoinPurchaseHistoryScreenState extends State<CoinPurchaseHistoryScreen> {
  late final StudentPaymentRepository _repository;
  late final CoinPurchaseHistoryCubit _cubit;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? StudentPaymentRepository.fromDi();
    _cubit = CoinPurchaseHistoryCubit(_repository)..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _resume(CoinPurchase purchase) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StudentPaymentQrScreen.coins(
          purchase: purchase,
          repository: _repository,
        ),
      ),
    );
    if (mounted) await _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.studentCoinBuyHistory)),
        body: BlocBuilder<CoinPurchaseHistoryCubit, CoinPurchaseHistoryState>(
          builder: (context, state) {
            switch (state.status) {
              case CoinHistoryStatus.loading:
                return const Center(child: CircularProgressIndicator());
              case CoinHistoryStatus.failure:
                return SingleChildScrollView(
                  child: AppStateView(
                    icon: Icons.cloud_off_rounded,
                    isError: true,
                    title: l10n.studentCoinHistoryFailed,
                    message: state.failure == null
                        ? null
                        : studentPaymentFailureText(l10n, state.failure!),
                    actionLabel: l10n.tryAgainButton,
                    onAction: _cubit.load,
                  ),
                );
              case CoinHistoryStatus.success:
                break;
            }
            if (state.purchases.isEmpty) {
              return AppStateView(
                icon: Icons.receipt_long_outlined,
                title: l10n.studentCoinHistoryEmpty,
              );
            }
            return RefreshIndicator(
              onRefresh: _cubit.load,
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n.metrics.extentAfter < 400) _cubit.loadMore();
                  return false;
                },
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  itemCount:
                      state.purchases.length + (state.loadingMore ? 1 : 0),
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, thickness: 0.5),
                  itemBuilder: (context, i) {
                    if (i >= state.purchases.length) {
                      return const Padding(
                        padding: AppSpacing.paddingMd,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final p = state.purchases[i];
                    return _PurchaseRow(
                      purchase: p,
                      onTap: p.status == CoinPurchaseStatus.pending
                          ? () => _resume(p)
                          : null,
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PurchaseRow extends StatelessWidget {
  const _PurchaseRow({required this.purchase, this.onTap});

  final CoinPurchase purchase;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final (status, tone) = switch (purchase.status) {
      CoinPurchaseStatus.completed => (
        l10n.studentCoinStatusCredited,
        StatusTone.success,
      ),
      CoinPurchaseStatus.pending => (
        l10n.studentOrdersAwaiting,
        StatusTone.warning,
      ),
      CoinPurchaseStatus.refunded => (
        l10n.studentOrdersRefunded,
        StatusTone.info,
      ),
      CoinPurchaseStatus.failed || CoinPurchaseStatus.unknown => (
        l10n.studentOrderStatusFailed,
        StatusTone.error,
      ),
    };
    final title = purchase.bonusAmount > 0
        ? l10n.studentCoinHistoryTotal(
            studentCoins(context, purchase.coinAmount),
            studentCoins(context, purchase.bonusAmount),
          )
        : l10n.studentCoinsCost(studentCoins(context, purchase.coinAmount));
    final date = DateFormat(
      'dd/MM/yyyy',
      l10n.localeName,
    ).format(purchase.createdAt);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    [date, ?purchase.paymentReference].join(' · '),
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            AppSpacing.hGap12,
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    studentVnd(purchase.price),
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  StatusDot(label: status, tone: tone),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
