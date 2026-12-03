import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import '../../data/account_api.dart';
import '../../data/finance_rules.dart';
import '../../data/teacher_api.dart';
import '../classes/tools/tool_form.dart';
import '../widgets/teacher_ui.dart';
import '../widgets/teacher_widgets.dart';
import 'teacher_money_visibility.dart';
import 'teacher_wallet_detail_screen.dart';
import 'teacher_wallet_history.dart';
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

  // Sau timeout/5xx: reload thành công mà không có yêu cầu mở → cho rút lại
  // (BE chỉ cho 1 yêu cầu mở nên gửi lại không tạo trùng)
  Future<TeacherEarningsData> _load() async {
    final data = await teacherLoadEarnings(api);
    if (mounted && uncertain && data.wallet['has_open_withdrawal'] != true) {
      // Giữ requestError để GV vẫn thấy cảnh báo kiểm tra trước khi gửi lại
      setState(() => uncertain = false);
    }
    return data;
  }

  Future<void> withdraw(Map<String, dynamic> wallet) async {
    if (sending || uncertain) return;
    final l10n = AppLocalizations.of(context)!;
    // Form đã gặp timeout/5xx thì không gửi lại từ chính form này
    var uncertainHere = false;
    await teacherToolForm(
      context,
      sheet: true,
      title: l10n.teacherWithdrawTitle,
      action: l10n.teacherWithdrawReviewSend,
      fields: {l10n.teacherWithdrawAmountLabel: ''},
      validate: (v) => withdrawalError(wallet, v.values.first, l10n: l10n),
      save: (v) async {
        if (uncertain || uncertainHere) {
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
            uncertainHere = true;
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
      sheet: true,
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

  Future<void> _cancelOpen(Map<String, dynamic> row) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await teacherConfirmSheet(
      context,
      title: l10n.teacherWalletCancelConfirm(teacherMoney(row['amount'])),
      confirmLabel: l10n.teacherWalletCancelRequest,
      cancelLabel: l10n.teacherWalletKeep,
      danger: true,
    );
    if (!ok || !mounted) return;
    try {
      await teacherCancelWithdrawal(api, '${row['id']}');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.teacherWalletCancelled)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.teacherWalletCancelFailed(teacherErrorMessage(e, l10n: l10n)),
          ),
        ),
      );
    }
    if (mounted) reload();
  }

  Future<void> _openRow(Map<String, dynamic> row, bool withdrawal) async {
    final changed = await teacherPush<bool>(
      context,
      TeacherWalletDetailScreen(api: api, row: row, withdrawal: withdrawal),
    );
    if (changed == true && mounted) reload();
  }

  Future<void> _history() async {
    await teacherPush<void>(
      context,
      TeacherWalletHistory(api: api, withdrawals: false),
    );
    if (mounted) reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAccountEarnings),
        actions: const [TeacherMoneyEyeButton()],
      ),
      body: TeacherAsyncView<TeacherEarningsData>(
        refreshToken: revision,
        loading: const TeacherListPlaceholder(),
        load: _load,
        builder: (context, data) => Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => reload(),
                child: ValueListenableBuilder<bool>(
                  valueListenable: TeacherMoneyVisibility.hidden,
                  builder: (context, hidden, _) => _body(context, data, hidden),
                ),
              ),
            ),
            _footer(context, data.wallet),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, TeacherEarningsData data, bool hidden) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final wallet = data.wallet;
    String money(dynamic v) => teacherWalletMoney(v, hidden: hidden);
    final open = data.openWithdrawal;
    final reason = wallet['has_open_withdrawal'] == true
        ? null
        : withdrawalError(
            wallet,
            '${wallet['min_withdrawal_amount']}',
            l10n: l10n,
          );
    final bank = '${wallet['bank_name'] ?? ''}'.trim();
    final account = '${wallet['bank_account_number'] ?? ''}';
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        // Số dư là số lớn duy nhất trên màn
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            children: [
              Text(
                l10n.teacherWalletAvailableBalance,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(
                money(wallet['available_balance']),
                key: const Key('teacher_earnings_balance'),
                style: tt.headlineLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              // Mức tối thiểu đọc từ BE, không viết cứng
              Text(
                l10n.teacherEarningsMinShort(
                  teacherMoney(wallet['min_withdrawal_amount']),
                ),
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.md),
              TeacherInlineStats(
                items: [
                  (
                    money(wallet['total_earnings']),
                    l10n.teacherEarningsTotalIn,
                  ),
                  (
                    money(wallet['total_paid_out']),
                    l10n.teacherEarningsPaidOut,
                  ),
                ],
              ),
              if (requestError != null || reason != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  requestError ?? reason!,
                  textAlign: TextAlign.center,
                  style: tt.bodySmall?.copyWith(
                    color: requestError != null
                        ? cs.error
                        : cs.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (wallet['has_open_withdrawal'] == true)
          TeacherSection(
            title: l10n.teacherWalletPendingWithdrawal,
            children: [
              if (open == null)
                AppListRow(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  title: l10n.teacherEarningsWithdrawRow(
                    money(wallet['pending_withdrawal']),
                  ),
                  trailing: TeacherStatus(
                    l10n.teacherWalletStatusPending,
                    tone: TeacherTone.warning,
                  ),
                )
              else
                AppListRow(
                  key: const Key('teacher_earnings_open_withdrawal'),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  title: l10n.teacherEarningsWithdrawRow(money(open['amount'])),
                  subtitle: l10n.teacherEarningsSentOn(
                    teacherDisplayDate(open['created_at']).split(' · ').first,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TeacherStatus(
                        teacherWithdrawalStatus(l10n, '${open['status']}').$1,
                        tone: teacherWithdrawalStatus(
                          l10n,
                          '${open['status']}',
                        ).$2,
                      ),
                      // Chỉ yêu cầu chờ xử lý mới huỷ được
                      if (open['status'] == 'pending')
                        TextButton(
                          key: const Key('teacher_earnings_cancel_open'),
                          onPressed: sending ? null : () => _cancelOpen(open),
                          child: Text(l10n.teacherWalletCancelShort),
                        ),
                    ],
                  ),
                  onTap: () => _openRow(open, true),
                ),
            ],
          ),
        TeacherSection(
          title: l10n.teacherEarningsPayoutAccount,
          children: [
            AppListRow(
              key: const Key('teacher_earnings_bank'),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              title: bank.isEmpty
                  ? l10n.teacherWalletNoBank
                  : '$bank ${teacherMaskedAccount(account, l10n)}',
              subtitle: bank.isEmpty
                  ? l10n.teacherWalletUpdateBank
                  : '${wallet['bank_account_name'] ?? ''}',
              onTap: sending ? null : () => editBank(wallet),
              showChevron: true,
            ),
          ],
        ),
        TeacherSection(
          title: l10n.teacherEarningsRecent,
          actionLabel: l10n.teacherEarningsAll,
          onAction: _history,
          children: [
            if (data.recent.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text(
                  l10n.teacherWalletNoTransactions,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            for (final row in data.recent)
              TeacherWalletRow(
                row: row,
                withdrawal: false,
                hidden: hidden,
                onTap: () => _openRow(row, false),
              ),
          ],
        ),
      ],
    );
  }

  Widget _footer(BuildContext context, Map<String, dynamic> wallet) {
    final l10n = AppLocalizations.of(context)!;
    const size = Size.fromHeight(48);
    // Tối đa 1 yêu cầu mở (kể cả "đã duyệt") → chặn rút mới
    final child = wallet['has_open_withdrawal'] == true
        ? OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: size),
            onPressed: null,
            child: Text(l10n.teacherEarningsOpenRequest),
          )
        : FilledButton(
            key: const Key('teacher_earnings_withdraw'),
            style: FilledButton.styleFrom(minimumSize: size),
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
          );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        child: child,
      ),
    );
  }
}
