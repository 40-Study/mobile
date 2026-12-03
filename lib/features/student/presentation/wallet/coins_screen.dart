import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/wallet/wallet_cubit.dart';
import 'package:study/features/student/data/wallet/wallet_models.dart';
import 'package:study/features/student/presentation/achievement/widgets/tone_chip.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'coins/open_coins.dart';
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
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final muted = tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentCoinsTitle)),
      body: BlocConsumer<WalletCubit, WalletState>(
        listenWhen: (previous, current) => previous.receipt != current.receipt,
        listener: (context, state) => ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.studentCoinsSuccess))),
        builder: (context, state) {
          final busy = state.loading || state.redeeming;
          return RefreshIndicator(
            onRefresh: context.read<WalletCubit>().load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (busy) const LinearProgressIndicator(),
                if (state.balance != null)
                  _BalanceCard(
                    text: l10n.studentCoinsBalance(
                      numbers.format(state.balance),
                    ),
                  ),
                // Lối vào Mua xu / Tặng xu
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('coins_buy'),
                      onPressed: () async {
                        await openCoinPurchase(context);
                        if (context.mounted) {
                          await context.read<WalletCubit>().load();
                        }
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l10n.studentCoinBuyTitle),
                    ),
                    OutlinedButton.icon(
                      key: const Key('coins_gift'),
                      onPressed: () async {
                        await openCoinGift(context);
                        if (context.mounted) {
                          await context.read<WalletCubit>().load();
                        }
                      },
                      icon: const Icon(Icons.card_giftcard_rounded),
                      label: Text(l10n.studentCoinGiftTitle),
                    ),
                  ],
                ),
                if (state.failure != null)
                  AppListRow(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    leading: AppIconBadge(
                      Icons.error_outline_rounded,
                      color: cs.onErrorContainer,
                      background: cs.errorContainer,
                    ),
                    title: walletFailureText(l10n, state.failure!),
                    trailing: TextButton(
                      onPressed: busy ? null : context.read<WalletCubit>().load,
                      child: Text(l10n.tryAgainButton),
                    ),
                  ),
                AppSectionTitle(l10n.studentCoinsRewards),
                if (!state.loading && state.rewards.isEmpty)
                  Text(l10n.studentCoinsRewardsEmpty, style: muted),
                for (final reward in state.rewards)
                  _RewardRow(
                    title: reward.title,
                    cost: l10n.studentCoinsCost(numbers.format(reward.cost)),
                    buttonLabel: reward.stock == 0
                        ? l10n.studentCoinsOutOfStock
                        : l10n.studentCoinsRedeem,
                    onRedeem:
                        state.loading ||
                            state.loadingMore ||
                            state.redeeming ||
                            state.balance == null ||
                            // Không đủ xu thì khoá luôn, bỏ bước xác nhận
                            state.balance! < reward.cost ||
                            reward.stock == 0
                        ? null
                        : () => _redeem(reward),
                  ),
                AppSpacing.vGap16,
                AppSectionTitle(l10n.studentCoinsHistory),
                if (!state.loading && state.transactions.isEmpty)
                  Text(l10n.studentCoinsEmpty, style: muted),
                for (final tx in state.transactions)
                  _HistoryRow(
                    title: tx.description?.isNotEmpty == true
                        ? tx.description!
                        : l10n.studentCoinsTransaction,
                    date: DateFormat.yMMMd(
                      l10n.localeName,
                    ).add_Hm().format(tx.date.toLocal()),
                    amount:
                        (tx.amount > 0 ? '+' : '') + numbers.format(tx.amount),
                    positive: tx.amount > 0,
                  ),
                if (state.loadingMore)
                  const Padding(
                    padding: AppSpacing.paddingMd,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (state.hasMore)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: OutlinedButton(
                      onPressed:
                          state.loading || state.loadingMore || state.redeeming
                          ? null
                          : context.read<WalletCubit>().loadMore,
                      child: Text(l10n.studentCoinsMore),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Thẻ số dư (thẻ duy nhất của màn).
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: t.streakContainer,
        borderRadius: AppRadius.borderLg,
      ),
      child: Row(
        children: [
          Container(
            width: AppIconSize.hero,
            height: AppIconSize.hero,
            decoration: BoxDecoration(color: t.streak, shape: BoxShape.circle),
            child: Icon(
              Icons.toll_rounded,
              color: Theme.of(context).colorScheme.surface,
            ),
          ),
          AppSpacing.hGap16,
          // Số lớn thì thu nhỏ 1 dòng, không đẩy danh sách xuống
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                text,
                maxLines: 1,
                style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Phần thưởng: dòng phẳng, nút đổi bên phải (chữ lớn thì xuống dòng).
class _RewardRow extends StatelessWidget {
  const _RewardRow({
    required this.title,
    required this.cost,
    required this.buttonLabel,
    required this.onRedeem,
  });

  final String title;
  final String cost;
  final String buttonLabel;
  final VoidCallback? onRedeem;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final button = FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 40),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
      ),
      onPressed: onRedeem,
      child: Text(buttonLabel),
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(cost, style: tt.bodySmall?.copyWith(color: context.tokens.streak)),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ToneIcon(Icons.redeem_rounded, tone: AchTone.warning),
          AppSpacing.hGap12,
          Expanded(
            child: stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [info, AppSpacing.vGap8, button],
                  )
                : Row(
                    children: [
                      Expanded(child: info),
                      AppSpacing.hGap8,
                      button,
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Lịch sử: + xanh, − đỏ.
class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.title,
    required this.date,
    required this.amount,
    required this.positive,
  });

  final String title;
  final String date;
  final String amount;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = positive ? context.tokens.success : cs.error;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: AppListRow(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
        leading: ToneIcon(
          positive ? Icons.south_west_rounded : Icons.north_east_rounded,
          tone: positive ? AchTone.success : AchTone.error,
          size: 36,
        ),
        title: title,
        subtitle: date,
        trailing: Text(
          amount,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
