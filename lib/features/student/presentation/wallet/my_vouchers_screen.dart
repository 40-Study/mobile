import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/wallet/wallet_cubit.dart';
import 'package:study/features/student/data/wallet/wallet_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'wallet_feedback.dart';

class MyVouchersScreen extends StatefulWidget {
  const MyVouchersScreen({super.key});
  @override
  State<MyVouchersScreen> createState() => _MyVouchersScreenState();
}

class _MyVouchersScreenState extends State<MyVouchersScreen> {
  bool _copying = false;
  Future<void> _copy(String code) async {
    if (_copying) return;
    _copying = true;
    final l10n = AppLocalizations.of(context)!;
    var message = l10n.studentVoucherCopied;
    try {
      await Clipboard.setData(ClipboardData(text: code));
    } catch (_) {
      message = l10n.studentVoucherCopyFailed;
    } finally {
      _copying = false;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentVoucherTitle)),
      body: BlocBuilder<WalletCubit, WalletState>(
        builder: (context, state) => RefreshIndicator(
          onRefresh: context.read<WalletCubit>().load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              Text(l10n.studentVoucherWeb),
              Text(l10n.studentVoucherUsageNote),
              if (state.loading) const LinearProgressIndicator(),
              if (state.failure != null) ...[
                Text(walletFailureText(l10n, state.failure!)),
                TextButton(
                  onPressed: state.loading
                      ? null
                      : context.read<WalletCubit>().load,
                  child: Text(l10n.tryAgainButton),
                ),
              ],
              if (!state.loading && state.vouchers.isEmpty)
                Text(l10n.studentVoucherEmpty),
              for (final voucher in state.vouchers)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (voucher.code.isNotEmpty)
                          SelectableText(
                            voucher.code,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        Text(_discount(voucher, l10n)),
                        Text(switch (voucher.statusAt(DateTime.now())) {
                          MyVoucherStatus.active => l10n.studentVoucherActive,
                          MyVoucherStatus.expired => l10n.studentVoucherExpired,
                          MyVoucherStatus.inactive =>
                            l10n.studentVoucherInactive,
                          MyVoucherStatus.unavailable =>
                            l10n.studentVoucherUnavailable,
                        }),
                        // Hiện đúng lý do server (vd mã không còn tồn tại)
                        if (voucher.ineligibleReason != null)
                          Text(voucher.ineligibleReason!),
                        Text(
                          voucher.end == null
                              ? l10n.studentVoucherNoExpiry
                              : l10n.studentVoucherExpiry(
                                  DateFormat.yMd(
                                    l10n.localeName,
                                  ).format(voucher.end!.toLocal()),
                                ),
                        ),
                        if (voucher.code.isNotEmpty)
                          TextButton.icon(
                            onPressed: () => _copy(voucher.code),
                            icon: const Icon(Icons.copy),
                            label: Text(l10n.studentVoucherCopy),
                          ),
                      ],
                    ),
                  ),
                ),
              if (state.loadingMore)
                const Center(child: CircularProgressIndicator()),
              if (state.hasMore)
                TextButton(
                  onPressed: state.loading || state.loadingMore
                      ? null
                      : context.read<WalletCubit>().loadMore,
                  child: Text(l10n.studentCoinsMore),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _discount(MyVoucher voucher, AppLocalizations l10n) {
    if (voucher.discount == null) return l10n.studentVoucherNoData;
    final value = NumberFormat.decimalPattern(
      l10n.localeName,
    ).format(voucher.discount);
    final amount = voucher.percent
        ? '$value%'
        : voucher.points
        ? l10n.studentVoucherPoints(value)
        : NumberFormat.currency(
            locale: l10n.localeName,
            name: 'VND',
          ).format(voucher.discount);
    return l10n.studentVoucherDiscount(amount);
  }
}
