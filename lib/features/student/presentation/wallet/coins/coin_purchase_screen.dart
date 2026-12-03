import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';
import 'package:study/features/student/presentation/commerce/payment/payment_failure_text.dart';
import 'package:study/features/student/presentation/commerce/payment/student_payment_qr_screen.dart';
import 'package:study/features/student/presentation/commerce/payment/widgets/payment_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'coin_purchase_history_screen.dart';
import 'cubit/coin_purchase_cubit.dart';

/// Mua xu: mỗi gói là dòng chọn tròn, đáy = gói đã chọn + Thanh toán.
class CoinPurchaseScreen extends StatefulWidget {
  const CoinPurchaseScreen({super.key, this.repository});

  final StudentPaymentRepository? repository;

  @override
  State<CoinPurchaseScreen> createState() => _CoinPurchaseScreenState();
}

class _CoinPurchaseScreenState extends State<CoinPurchaseScreen> {
  late final StudentPaymentRepository _repository;
  late final CoinPurchaseCubit _cubit;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? StudentPaymentRepository.fromDi();
    _cubit = CoinPurchaseCubit(_repository)..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _openQr(CoinPurchase purchase) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StudentPaymentQrScreen.coins(
          purchase: purchase,
          repository: _repository,
        ),
      ),
    );
    // Có thể vừa được cộng xu
    if (mounted) await _cubit.load();
  }

  void _openHistory() => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => CoinPurchaseHistoryScreen(repository: _repository),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: MultiBlocListener(
        listeners: [
          BlocListener<CoinPurchaseCubit, CoinPurchaseState>(
            listenWhen: (a, b) => b.created != null && a.created != b.created,
            listener: (_, state) => _openQr(state.created!),
          ),
          BlocListener<CoinPurchaseCubit, CoinPurchaseState>(
            listenWhen: (a, b) =>
                b.createFailure != null && a.createFailure != b.createFailure,
            listener: (context, state) =>
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.studentCoinPurchaseFailed)),
                ),
          ),
        ],
        child: BlocBuilder<CoinPurchaseCubit, CoinPurchaseState>(
          builder: (context, state) => Scaffold(
            appBar: AppBar(
              title: Text(l10n.studentCoinBuyTitle),
              actions: [
                IconButton(
                  key: const Key('coin_purchase_history'),
                  tooltip: l10n.studentCoinBuyHistory,
                  onPressed: _openHistory,
                  icon: const Icon(Icons.history_rounded),
                ),
              ],
            ),
            body: _body(context, state),
            bottomNavigationBar: state.selected == null
                ? null
                : _PayFoot(state: state, onPay: _cubit.purchaseRequested),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, CoinPurchaseState state) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    switch (state.status) {
      case CoinShopStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case CoinShopStatus.failure:
        return SingleChildScrollView(
          child: AppStateView(
            icon: Icons.cloud_off_rounded,
            isError: true,
            title: l10n.studentCoinPackagesFailed,
            message: state.failure == null
                ? null
                : studentPaymentFailureText(l10n, state.failure!),
            actionLabel: l10n.tryAgainButton,
            onAction: _cubit.load,
          ),
        );
      case CoinShopStatus.success:
        break;
    }
    return RefreshIndicator(
      onRefresh: _cubit.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: [
          if (state.balance != null) ...[
            Text(
              l10n.studentCoinsCost(studentCoins(context, state.balance!)),
              key: const Key('coin_purchase_balance'),
              style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            Text(
              l10n.studentCoinBalanceLabel,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
          PaymentSectionTitle(l10n.studentCoinPickPackage),
          if (state.packages.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                l10n.studentCoinPackagesEmpty,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
          RadioGroup<String>(
            groupValue: state.selectedId,
            onChanged: (id) {
              if (id != null) _cubit.packageSelected(id);
            },
            child: Column(
              children: [
                for (final (i, p) in state.packages.indexed) ...[
                  if (i > 0) const Divider(height: 1, thickness: 0.5),
                  _PackageRow(
                    package: p,
                    onTap: () => _cubit.packageSelected(p.id),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageRow extends StatelessWidget {
  const _PackageRow({required this.package, required this.onTap});

  final CoinPackage package;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    final original = package.originalPrice;
    final tags = [
      if (package.isFeatured) l10n.studentCoinFeatured,
      if (package.discountPercent > 0)
        l10n.studentCoinDiscount(package.discountPercent.toString()),
    ];
    return InkWell(
      key: Key('coin_package_${package.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Radio<String>(value: package.id),
            AppSpacing.hGap8,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.studentCoinsCost(
                      studentCoins(context, package.coinAmount),
                    ),
                    style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (package.bonusAmount > 0 || tags.isNotEmpty)
                    Text.rich(
                      TextSpan(
                        children: [
                          if (package.bonusAmount > 0)
                            TextSpan(
                              text: l10n.studentCoinBonus(
                                studentCoins(context, package.bonusAmount),
                              ),
                              style: TextStyle(
                                color: t.success,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          if (package.bonusAmount > 0 && tags.isNotEmpty)
                            const TextSpan(text: ' · '),
                          if (tags.isNotEmpty)
                            TextSpan(
                              text: tags.join(' · '),
                              style: TextStyle(color: cs.primary),
                            ),
                        ],
                      ),
                      style: tt.bodySmall,
                    ),
                ],
              ),
            ),
            AppSpacing.hGap8,
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  studentVnd(package.price),
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (original != null)
                  Text(
                    studentVnd(original),
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PayFoot extends StatelessWidget {
  const _PayFoot({required this.state, required this.onPay});

  final CoinPurchaseState state;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final pkg = state.selected!;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  studentVnd(pkg.price),
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                Text(
                  l10n.studentCoinsCost(studentCoins(context, pkg.totalCoins)),
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: AppButton(
              key: const Key('coin_purchase_pay'),
              label: l10n.studentCoinPay,
              loading: state.creating,
              onPressed: state.creating ? null : onPay,
            ),
          ),
        ],
      ),
    );
  }
}
