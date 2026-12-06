import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/account/teacher_wallet_detail_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_money_visibility.dart';
import 'package:study/features/teacher/presentation/earnings/wallet_format.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';
import 'package:study/features/teacher/repository/teacher_account_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Nhãn + tone trạng thái rút tiền theo BE.
(String, TeacherTone) teacherWithdrawalStatus(
  AppLocalizations l10n,
  String status,
) => switch (status) {
  'approved' => (l10n.teacherWalletStatusApproved, TeacherTone.primary),
  'completed' => (l10n.teacherWalletStatusCompleted, TeacherTone.success),
  'rejected' => (l10n.teacherWalletStatusRejected, TeacherTone.danger),
  'cancelled' => (l10n.teacherWalletStatusCancelled, TeacherTone.neutral),
  _ => (l10n.teacherWalletStatusPending, TeacherTone.warning),
};

/// Loại dòng giao dịch: BE trả hoàn tiền là `type: expense` (status refunded).
enum TeacherTxKind { income, refund, pending }

TeacherTxKind teacherTxKind(Map<String, dynamic> row) {
  // Ledger mới có direction: dòng bán của đơn đã hoàn vẫn là tiền vào
  switch (row['direction']) {
    case 'in':
      return TeacherTxKind.income;
    case 'out':
      return TeacherTxKind.refund;
    case 'none':
      return TeacherTxKind.pending;
  }
  final status = row['status'];
  if (row['type'] == 'expense' ||
      row['type'] == 'refund' ||
      status == 'refunded') {
    return TeacherTxKind.refund;
  }
  // Chỉ đơn completed mới vào số dư; dòng cũ không có status coi là thu
  if (status == 'completed' || (status == null && row['type'] == 'income')) {
    return TeacherTxKind.income;
  }
  return TeacherTxKind.pending;
}

/// Nhãn trạng thái đơn chưa ghi nhận (pending/cancelled/failed...).
(String, TeacherTone) teacherOrderStatus(
  AppLocalizations l10n,
  String status,
) => switch (status) {
  'pending' => (l10n.teacherWalletStatusPending, TeacherTone.warning),
  'processing' => (l10n.teacherWalletStatusProcessing, TeacherTone.primary),
  'cancelled' => (l10n.teacherWalletStatusCancelled, TeacherTone.neutral),
  _ => (l10n.teacherWalletOrderNotCompleted, TeacherTone.neutral),
};

/// Số tiền đã format, che khi đang ẩn.
String teacherWalletMoney(dynamic value, {required bool hidden}) =>
    teacherMaskMoney(teacherMoney(value), hidden: hidden);

String _short(dynamic value) {
  final d = DateTime.tryParse('$value')?.toLocal();
  return d == null ? '' : DateFormat('dd/MM').format(d);
}

String _shortTime(dynamic value) {
  final d = DateTime.tryParse('$value')?.toLocal();
  return d == null ? '' : DateFormat('dd/MM HH:mm').format(d);
}

String _full(dynamic value) {
  final d = DateTime.tryParse('$value')?.toLocal();
  return d == null ? '—' : DateFormat('dd/MM/yyyy · HH:mm').format(d);
}

/// Dòng giao dịch / yêu cầu rút dùng chung (Thu nhập + Lịch sử).
class TeacherWalletRow extends StatelessWidget {
  const TeacherWalletRow({
    super.key,
    required this.row,
    required this.withdrawal,
    required this.hidden,
    this.onTap,
  });
  final Map<String, dynamic> row;
  final bool withdrawal;
  final bool hidden;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final kind = withdrawal ? null : teacherTxKind(row);
    if (kind == TeacherTxKind.income || kind == TeacherTxKind.refund) {
      return _ledgerRow(context, l10n, kind!);
    }
    final money = teacherWalletMoney(row['amount'], hidden: hidden);
    // Thu: + xanh; hoàn tiền: − đỏ; rút: − thường; đơn chưa xong: không dấu
    final amount = Text(
      switch (kind) {
        null || TeacherTxKind.refund => '−$money',
        TeacherTxKind.income => '+$money',
        TeacherTxKind.pending => money,
      },
      style: tt.titleSmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: switch (kind) {
          TeacherTxKind.income => context.tokens.success,
          TeacherTxKind.refund => Theme.of(context).colorScheme.error,
          _ => null,
        },
      ),
    );
    final (label, tone) = withdrawal
        ? teacherWithdrawalStatus(l10n, '${row['status']}')
        : teacherOrderStatus(l10n, '${row['status']}');
    return AppListRow(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      title: withdrawal
          ? l10n.teacherWalletWithdrawTo(
              '${row['bank_name'] ?? l10n.teacherWalletNoBank}',
            )
          : [
              '${row['course_name'] ?? ''}',
              if ('${row['buyer_name'] ?? ''}'.isNotEmpty)
                '${row['buyer_name']}',
            ].join(' · '),
      subtitle: withdrawal
          ? _short(row['created_at'])
          : l10n.teacherWalletOrderOn(
              '${row['order_number'] ?? ''}',
              _short(row['created_at']),
            ),
      trailing: withdrawal || kind == TeacherTxKind.pending
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                amount,
                const SizedBox(height: 2),
                TeacherStatus(label, tone: tone),
              ],
            )
          : amount,
      onTap: onTap,
    );
  }
}

extension on TeacherWalletRow {
  // Dòng tiền vào/hoàn: mũi tên, thực nhận + phí nền tảng, ngày phát sinh
  Widget _ledgerRow(
    BuildContext context,
    AppLocalizations l10n,
    TeacherTxKind kind,
  ) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final income = kind == TeacherTxKind.income;
    final color = income ? context.tokens.success : cs.error;
    final net = row['net_amount'] ?? row['amount'];
    final fee = teacherWalletMoney(row['platform_fee'] ?? 0, hidden: hidden);
    final buyer = '${row['buyer_name'] ?? ''}';
    final course = '${row['course_name'] ?? ''}';
    return AppListRow(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      leading: Icon(
        income ? Icons.south_west_rounded : Icons.north_east_rounded,
        color: color,
        size: 20,
        semanticLabel: income
            ? l10n.teacherWalletDirIn
            : l10n.teacherWalletRefund,
      ),
      title: [
        if (!income) l10n.teacherWalletRefund,
        course,
        if (buyer.isNotEmpty) buyer,
      ].join(' · '),
      subtitle: _shortTime(row['occurred_at'] ?? row['created_at']),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${income ? '+' : '−'}${teacherWalletMoney(net, hidden: hidden)}',
            style: tt.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            income
                ? l10n.teacherWalletFeeLine(fee)
                : l10n.teacherWalletFeeBackLine(fee),
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// Chi tiết giao dịch (thay AlertDialog cũ). Trả true khi đã huỷ yêu cầu.
class TeacherWalletDetailScreen extends StatefulWidget {
  const TeacherWalletDetailScreen({
    super.key,
    this.api,
    required this.row,
    required this.withdrawal,
  });
  final TeacherApi? api;
  final Map<String, dynamic> row;
  final bool withdrawal;
  @override
  State<TeacherWalletDetailScreen> createState() =>
      _TeacherWalletDetailScreenState();
}

class _TeacherWalletDetailScreenState extends State<TeacherWalletDetailScreen> {
  late final TeacherWalletDetailCubit _cubit = TeacherWalletDetailCubit(
    account: teacherRepo<TeacherAccountRepository>(
      widget.api,
      TeacherAccountRepositoryImpl.new,
    ),
    withdrawalId: '${widget.row['id']}',
  );

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _cancel() async {
    if (_cubit.state.isSubmitting) return;
    final l10n = AppLocalizations.of(context)!;
    final ok = await teacherConfirmSheet(
      context,
      title: l10n.teacherWalletCancelConfirm(
        teacherMoney(widget.row['amount']),
      ),
      confirmLabel: l10n.teacherWalletCancelRequest,
      cancelLabel: l10n.teacherWalletKeep,
      danger: true,
    );
    if (!ok || !mounted) return;
    await _cubit.cancel();
  }

  void _onSubmit(BuildContext context, TeacherSubmitState<void> state) {
    final l10n = AppLocalizations.of(context)!;
    final failure = state.failure;
    if (state.isSuccess) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.teacherWalletCancelled)));
      Navigator.of(context).pop(true);
    } else if (failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.teacherWalletCancelFailed(
              teacherFailureMessage(failure, l10n: l10n),
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final r = widget.row;
    final w = widget.withdrawal;
    final kind = w ? null : teacherTxKind(r);
    final refund = kind == TeacherTxKind.refund;
    final status = '${r['status']}';
    final (label, tone) = w
        ? teacherWithdrawalStatus(l10n, status)
        : teacherOrderStatus(l10n, status);
    final reason = '${r['rejection_reason'] ?? ''}'.trim();
    final account = '${r['bank_account_number'] ?? ''}';
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherWalletDetailTitle),
        actions: const [TeacherMoneyEyeButton()],
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: TeacherMoneyVisibility.hidden,
        builder: (context, hidden, _) {
          final money = teacherWalletMoney(r['amount'], hidden: hidden);
          return ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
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
                      w
                          ? l10n.teacherWalletWithdrawalKind
                          : refund
                          ? l10n.teacherWalletRefund
                          // BE trả giá bán (chưa trừ phí sàn)
                          : l10n.teacherWalletGrossPrice,
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      key: const Key('teacher_wallet_detail_amount'),
                      switch (kind) {
                        null || TeacherTxKind.refund => '−$money',
                        TeacherTxKind.income => '+$money',
                        TeacherTxKind.pending => money,
                      },
                      style: tt.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: switch (kind) {
                          TeacherTxKind.income => context.tokens.success,
                          TeacherTxKind.refund => cs.error,
                          _ => null,
                        },
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (w || kind == TeacherTxKind.pending)
                      TeacherStatus(label, tone: tone)
                    else
                      Text(
                        _full(r['paid_at'] ?? r['created_at']),
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              TeacherSection(
                children: w
                    ? [
                        TeacherKeyValue(
                          l10n.teacherWalletBankName,
                          '${r['bank_name'] ?? '—'}',
                        ),
                        TeacherKeyValue(
                          l10n.teacherWalletAccountNumber,
                          teacherMaskedAccount(account, l10n),
                        ),
                        TeacherKeyValue(
                          l10n.teacherWalletAccountHolder,
                          '${r['bank_account_name'] ?? '—'}',
                        ),
                        if (r['transaction_id'] != null)
                          TeacherKeyValue(
                            l10n.teacherWalletTransferIdLabel,
                            '${r['transaction_id']}',
                          ),
                        TeacherKeyValue(
                          l10n.teacherWalletSentAt,
                          _full(r['created_at']),
                        ),
                        if (r['processed_at'] != null)
                          TeacherKeyValue(
                            l10n.teacherWalletProcessedAt,
                            _full(r['processed_at']),
                          ),
                      ]
                    : [
                        TeacherKeyValue(
                          l10n.teacherWalletCourseLabel,
                          '${r['course_name'] ?? '—'}',
                        ),
                        TeacherKeyValue(
                          l10n.teacherWalletOrderLabel,
                          '${r['order_number'] ?? '—'}',
                        ),
                        TeacherKeyValue(
                          l10n.teacherWalletBuyerLabel,
                          '${r['buyer_name'] ?? '—'}',
                        ),
                      ],
              ),
              // Bị từ chối: lý do chữ đỏ
              if (w && status == 'rejected' && reason.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: Text(
                    '${l10n.teacherWalletReasonLabel}: $reason',
                    style: tt.bodyMedium?.copyWith(color: cs.error),
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: w && status == 'pending'
          ? BlocConsumer<TeacherWalletDetailCubit, TeacherSubmitState<void>>(
              bloc: _cubit,
              listenWhen: (a, b) => a.status != b.status,
              listener: _onSubmit,
              builder: (context, submit) => SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                  child: OutlinedButton(
                    key: const Key('teacher_wallet_cancel_request'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: cs.error,
                    ),
                    onPressed: submit.isSubmitting ? null : _cancel,
                    child: Text(l10n.teacherWalletCancelRequest),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
