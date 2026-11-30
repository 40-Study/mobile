import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/wallet/wallet_cubit.dart';
import 'package:study/features/student/data/wallet/wallet_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'wallet_feedback.dart';

class CoinsScreen extends StatefulWidget {
  const CoinsScreen({super.key});
  @override
  State<CoinsScreen> createState() => _CoinsScreenState();
}

class _CoinsScreenState extends State<CoinsScreen> {
  bool _confirming = false;
  Future<void> _redeem(CoinReward reward) async {
    if (_confirming) return;
    _confirming = true;
    final cubit = context.read<WalletCubit>();
    final l10n = AppLocalizations.of(context)!;
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.studentCoinsRedeem),
          content: Text(
            l10n.studentCoinsConfirm(
              reward.title,
              NumberFormat.decimalPattern(l10n.localeName).format(reward.cost),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.studentCoinsCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.studentCoinsRedeem),
            ),
          ],
        ),
      );
      if (!mounted || cubit.isClosed || confirmed != true) return;
      await cubit.redeem(reward);
    } finally {
      _confirming = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final numbers = NumberFormat.decimalPattern(l10n.localeName);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentCoinsTitle)),
      body: BlocConsumer<WalletCubit, WalletState>(
        listenWhen: (previous, current) => previous.receipt != current.receipt,
        listener: (context, state) => ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.studentCoinsSuccess))),
        builder: (context, state) => RefreshIndicator(
          onRefresh: context.read<WalletCubit>().load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              if (state.loading || state.redeeming)
                const LinearProgressIndicator(),
              if (state.balance != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    l10n.studentCoinsBalance(numbers.format(state.balance)),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              if (state.failure != null) ...[
                Text(walletFailureText(l10n, state.failure!)),
                TextButton(
                  onPressed: state.loading || state.redeeming
                      ? null
                      : context.read<WalletCubit>().load,
                  child: Text(l10n.tryAgainButton),
                ),
              ],
              Text(
                l10n.studentCoinsRewards,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (!state.loading && state.rewards.isEmpty)
                Text(l10n.studentCoinsRewardsEmpty),
              for (final reward in state.rewards)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reward.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          l10n.studentCoinsCost(numbers.format(reward.cost)),
                        ),
                        FilledButton(
                          onPressed:
                              state.loading ||
                                  state.loadingMore ||
                                  state.redeeming ||
                                  state.balance == null ||
                                  // Không đủ xu thì khoá luôn, khỏi bước xác nhận vô ích
                                  state.balance! < reward.cost ||
                                  reward.stock == 0
                              ? null
                              : () => _redeem(reward),
                          child: Text(
                            reward.stock == 0
                                ? l10n.studentCoinsOutOfStock
                                : l10n.studentCoinsRedeem,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                l10n.studentCoinsHistory,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (!state.loading && state.transactions.isEmpty)
                Text(l10n.studentCoinsEmpty),
              for (final tx in state.transactions)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    tx.description?.isNotEmpty == true
                        ? tx.description!
                        : l10n.studentCoinsTransaction,
                  ),
                  subtitle: Text(
                    DateFormat.yMd(
                      l10n.localeName,
                    ).add_Hm().format(tx.date.toLocal()),
                  ),
                  trailing: Text(
                    '${tx.amount > 0 ? '+' : ''}${numbers.format(tx.amount)}',
                  ),
                ),
              if (state.loadingMore)
                const Center(child: CircularProgressIndicator()),
              if (state.hasMore)
                TextButton(
                  onPressed:
                      state.loading || state.loadingMore || state.redeeming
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
}
