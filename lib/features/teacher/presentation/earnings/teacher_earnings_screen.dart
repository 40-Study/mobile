import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/account/teacher_earnings_cubit.dart';
import 'package:study/features/teacher/data/models/teacher_withdrawal_input.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';
import 'package:study/features/teacher/repository/teacher_account_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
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
  // Màn con (chi tiết, lịch sử) dùng chung api
  late final TeacherApi api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  late final TeacherEarningsCubit _cubit = TeacherEarningsCubit(
    account: teacherRepo<TeacherAccountRepository>(
      widget.api,
      TeacherAccountRepositoryImpl.new,
    ),
  )..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void reload() => _cubit.refresh();

  Future<void> withdraw(Map<String, dynamic> wallet) async {
    if (_cubit.state.sending || _cubit.state.uncertain) return;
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
      submit: (v) async {
        if (_cubit.state.uncertain || uncertainHere) {
          return Result.failure(
            UnknownFailure(l10n.teacherWithdrawUncertainResend),
          );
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
          return Result.failure(
            UnknownFailure(l10n.teacherWithdrawNotConfirmed),
          );
        }
        if (!mounted) return const Result.success(null);
        final result = await _cubit.withdraw(
          TeacherWithdrawalInput(amount: amount),
        );
        // Đang gửi / đã khoá: không gửi thêm, đóng form như cũ
        if (result == null) return const Result.success(null);
        final failure = result.errorOrNull;
        if (failure != null && teacherWithdrawalUncertain(failure)) {
          uncertainHere = true;
        }
        return result;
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
      submit: (v) => _cubit.updateBankInfo(
        bankName: v[bankLabel]!,
        accountNumber: v[numberLabel]!,
        accountName: v[holderLabel]!,
      ),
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
    final failure = (await _cubit.cancelWithdrawal('${row['id']}')).errorOrNull;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null
              ? l10n.teacherWalletCancelled
              : l10n.teacherWalletCancelFailed(
                  teacherFailureMessage(failure, l10n: l10n),
                ),
        ),
      ),
    );
    reload();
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
      body: BlocBuilder<TeacherEarningsCubit, TeacherEarningsState>(
        bloc: _cubit,
        builder: (context, state) => TeacherLoadView<TeacherEarningsData>(
          state: state.load,
          onRetry: _cubit.load,
          loading: const TeacherListPlaceholder(),
          builder: (context, data) => Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _cubit.refresh,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: TeacherMoneyVisibility.hidden,
                    builder: (context, hidden, _) =>
                        _body(context, state, data, hidden),
                  ),
                ),
              ),
              _footer(context, state, data.wallet),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    TeacherEarningsState state,
    TeacherEarningsData data,
    bool hidden,
  ) {
    final requestError = state.uncertainNotice
        ? AppLocalizations.of(context)!.teacherWithdrawUncertain
        : null;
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
                          onPressed: state.sending
                              ? null
                              : () => _cancelOpen(open),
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
              onTap: state.sending ? null : () => editBank(wallet),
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

  Widget _footer(
    BuildContext context,
    TeacherEarningsState state,
    Map<String, dynamic> wallet,
  ) {
    final sending = state.sending;
    final uncertain = state.uncertain;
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
