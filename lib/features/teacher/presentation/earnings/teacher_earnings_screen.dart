import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import '../../data/finance_rules.dart';
import '../../data/teacher_api.dart';
import '../classes/tools/tool_form.dart';
import '../widgets/teacher_widgets.dart';
import '../widgets/teacher_surface.dart';
import 'teacher_wallet_history.dart';
import 'widgets/teacher_wallet_balance_card.dart';
import 'widgets/teacher_wallet_bank_card.dart';
import 'widgets/teacher_wallet_summary.dart';
import 'wallet_format.dart';

class TeacherEarningsScreen extends StatefulWidget {
  const TeacherEarningsScreen({super.key, this.api});
  final TeacherApi? api;
  @override
  State<TeacherEarningsScreen> createState() => _TeacherEarningsScreenState();
}

class _TeacherEarningsScreenState extends State<TeacherEarningsScreen> {
  late final api = widget.api ?? TeacherApi();
  int revision = 0;
  bool uncertain = false;
  bool sending = false;
  String? requestError;
  void reload() => setState(() => revision++);

  Future<void> withdraw(Map<String, dynamic> wallet) async {
    if (sending || uncertain) return;
    final l10n = AppLocalizations.of(context)!;
    await teacherToolForm(
      context,
      title: l10n.teacherWithdrawTitle,
      action: l10n.teacherWithdrawReviewSend,
      fields: {l10n.teacherWithdrawAmountLabel: ''},
      validate: (v) => withdrawalError(wallet, v.values.first, l10n: l10n),
      save: (v) async {
        if (uncertain) {
          throw StateError(l10n.teacherWithdrawUncertainResend);
        }
        final amount = v.values.first;
        final account = '${wallet['bank_account_number']}';
        final masked = account.length > 4
            ? '••••${account.substring(account.length - 4)}'
            : '••••';
        if (!await teacherToolConfirm(
          context,
          l10n.teacherWithdrawConfirm(
            teacherMoney(amount),
            '${wallet['bank_name']}',
            masked,
            '${wallet['bank_account_name']}',
          ),
        )) {
          throw StateError(l10n.teacherWithdrawNotConfirmed);
        }
        if (!mounted || sending || uncertain) return;
        setState(() {
          sending = true;
          requestError = null;
        });
        try {
          await api.post(
            '/wallet/teacher/withdrawals',
            data: {'amount': amount},
          );
        } on DioException catch (e) {
          if (e.response == null || (e.response?.statusCode ?? 0) >= 500) {
            if (mounted) {
              setState(() {
                uncertain = true;
                requestError = l10n.teacherWithdrawUncertain;
              });
            }
          }
          rethrow;
        } finally {
          if (mounted) {
            setState(() {
              sending = false;
              revision++;
            });
          }
        }
      },
    );
    if (mounted) reload();
  }

  Future<void> editBank(Map<String, dynamic> wallet) async {
    final l10n = AppLocalizations.of(context)!;
    final bankLabel = l10n.teacherWalletBankName;
    final numberLabel = l10n.teacherWalletAccountNumber;
    final holderLabel = l10n.teacherWalletAccountHolder;
    final saved = await teacherToolForm(
      context,
      title: l10n.teacherWalletBankTitle,
      fields: {
        bankLabel: '${wallet['bank_name'] ?? ''}',
        numberLabel: '${wallet['bank_account_number'] ?? ''}',
        holderLabel: '${wallet['bank_account_name'] ?? ''}',
      },
      validate: (v) =>
          v.values.any((x) => x.isEmpty) ? l10n.teacherWalletBankFillAll : null,
      save: (v) async {
        await api.put(
          '/wallet/teacher/bank-info',
          data: {
            'bank_name': v[bankLabel],
            'bank_account_number': v[numberLabel],
            'bank_account_name': v[holderLabel],
          },
        );
      },
    );
    if (saved && mounted) reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherEarningsTitle),
        actions: [
          IconButton(
            onPressed: reload,
            tooltip: l10n.teacherEarningsRefresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: TeacherAsyncView<Map<String, dynamic>>(
          refreshToken: revision,
          loading: const TeacherListPlaceholder(),
          load: () async => teacherMap(await api.get('/wallet/teacher/me')),
          builder: (context, wallet) => ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              Text(
                l10n.teacherEarningsIntro,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              TeacherWalletBalanceCard(balance: wallet['available_balance']),
              TeacherSectionTitle(title: l10n.teacherEarningsPayoutAccount),
              TeacherWalletBankCard(
                wallet: wallet,
                onEdit: sending ? null : () => editBank(wallet),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.teacherEarningsMinWithdrawal(
                  teacherMoney(wallet['min_withdrawal_amount']),
                ),
              ),
              if (requestError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    requestError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (withdrawalError(
                    wallet,
                    '${wallet['min_withdrawal_amount']}',
                    l10n: l10n,
                  )
                  case final String reason)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(reason),
                ),
              FilledButton(
                onPressed:
                    sending ||
                        uncertain ||
                        withdrawalError(
                              wallet,
                              '${wallet['min_withdrawal_amount']}',
                            ) !=
                            null
                    ? null
                    : () => withdraw(wallet),
                child: Text(
                  sending
                      ? l10n.teacherEarningsSending
                      : l10n.teacherEarningsWithdraw,
                ),
              ),
              const SizedBox(height: 16),
              TeacherSectionTitle(title: l10n.teacherEarningsOverview),
              TeacherWalletSummary(wallet: wallet),
              AppSpacing.vGap24,
              TeacherSurface(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    TeacherActionTile(
                      icon: Icons.receipt_long_outlined,
                      title: l10n.teacherEarningsHistory,
                      subtitle: l10n.teacherEarningsHistorySubtitle,
                      onTap: () => teacherPush<void>(
                        context,
                        TeacherWalletHistory(api: api, withdrawals: false),
                      ),
                    ),
                    TeacherActionTile(
                      icon: Icons.payments_outlined,
                      title: l10n.teacherWithdrawTitle,
                      subtitle: l10n.teacherEarningsWithdrawSubtitle,
                      onTap: () async {
                        await Navigator.of(context).push(
                          teacherRoute<void>(
                            context,
                            builder: (_) => TeacherWalletHistory(
                              api: api,
                              withdrawals: true,
                            ),
                          ),
                        );
                        if (mounted) reload();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
