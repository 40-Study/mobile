import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/empty_state.dart';
import '../../data/teacher_api.dart';
import '../classes/tools/tool_form.dart';
import '../widgets/teacher_widgets.dart';

class TeacherWalletHistory extends StatefulWidget {
  const TeacherWalletHistory({required this.api, required this.withdrawals});
  final TeacherApi api;
  final bool withdrawals;
  @override
  State<TeacherWalletHistory> createState() => _TeacherWalletHistoryState();
}

class _TeacherWalletHistoryState extends State<TeacherWalletHistory> {
  int page = 1, revision = 0;
  String filter = '';
  bool busy = false;
  static Map<String, String> statuses(AppLocalizations l10n) => {
    'pending': l10n.teacherWalletStatusPending,
    'approved': l10n.teacherWalletStatusApproved,
    'completed': l10n.teacherWalletStatusCompleted,
    'rejected': l10n.teacherWalletStatusRejected,
    'cancelled': l10n.teacherWalletStatusCancelled,
  };
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statuses = _TeacherWalletHistoryState.statuses(l10n);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.withdrawals
              ? l10n.teacherWithdrawTitle
              : l10n.teacherWalletTransactionsTitle,
        ),
      ),
      body: Column(
        children: [
          if (!widget.withdrawals)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: '',
                    label: Text(
                      AppLocalizations.of(context)!.teacherWalletFilterAll,
                    ),
                  ),
                  ButtonSegment(
                    value: 'income',
                    label: Text(
                      AppLocalizations.of(context)!.teacherWalletFilterIncome,
                    ),
                  ),
                  // Backend filter nhận income/refund, giá trị khác trả mọi giao dịch
                  ButtonSegment(
                    value: 'refund',
                    label: Text(
                      AppLocalizations.of(context)!.teacherWalletRefund,
                    ),
                  ),
                ],
                selected: {filter},
                onSelectionChanged: (v) => setState(() {
                  filter = v.first;
                  page = 1;
                }),
              ),
            ),
          Expanded(
            child: TeacherAsyncView<Map<String, dynamic>>(
              key: ValueKey('$page/$filter/$revision'),
              load: () async => teacherMap(
                await widget.api.get(
                  '/wallet/teacher/${widget.withdrawals ? 'withdrawals' : 'transactions'}',
                  query: {
                    'page': page,
                    'limit': 20,
                    if (filter.isNotEmpty) 'type': filter,
                  },
                ),
              ),
              builder: (context, data) {
                final rows = teacherList(
                  data,
                  keys: [widget.withdrawals ? 'items' : 'transactions'],
                );
                return Column(
                  children: [
                    Expanded(
                      child: rows.isEmpty
                          ? EmptyState(
                              style: EmptyStateStyle.fullPage,
                              title: widget.withdrawals
                                  ? l10n.teacherWalletNoWithdrawals
                                  : l10n.teacherWalletNoTransactions,
                              message: widget.withdrawals
                                  ? l10n.teacherWalletNoWithdrawalsMessage
                                  : l10n.teacherWalletNoTransactionsMessage,
                            )
                          : ListView.separated(
                              itemCount: rows.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final row = teacherMap(rows[index]);
                                final amount = NumberFormat.decimalPattern(
                                  'vi',
                                ).format(num.tryParse('${row['amount']}') ?? 0);
                                final status = '${row['status']}';
                                return ListTile(
                                  title: Text(
                                    '$amount ₫ · ${widget.withdrawals ? statuses[status] ?? status : row['course_name'] ?? ''}',
                                  ),
                                  subtitle: Text(
                                    '${row['created_at'] ?? ''}\n${widget.withdrawals ? '${row['bank_name'] ?? ''}${row['rejection_reason'] == null ? '' : '\n${row['rejection_reason']}'}' : '${row['order_number'] ?? ''} · $status'}',
                                  ),
                                  isThreeLine: true,
                                  onTap: () => showDialog<void>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(
                                        l10n.teacherWalletDetailTitle,
                                      ),
                                      content: SelectableText(
                                        [
                                          l10n.teacherWalletDetailAmount(
                                            '$amount ₫',
                                          ),
                                          l10n.teacherWalletDetailStatus(
                                            statuses[status] ?? status,
                                          ),
                                          l10n.teacherWalletDetailTime(
                                            '${row['created_at'] ?? '—'}',
                                          ),
                                          if (widget.withdrawals) ...[
                                            l10n.teacherWalletDetailBank(
                                              '${row['bank_name'] ?? '—'}',
                                            ),
                                            l10n.teacherWalletDetailHolder(
                                              '${row['bank_account_name'] ?? '—'}',
                                            ),
                                            l10n.teacherWalletDetailAccount(
                                              _lastDigits(
                                                row['bank_account_number'],
                                              ),
                                            ),
                                            l10n.teacherWalletDetailReason(
                                              '${row['rejection_reason'] ?? '—'}',
                                            ),
                                            l10n.teacherWalletDetailTransferId(
                                              '${row['transaction_id'] ?? '—'}',
                                            ),
                                          ] else ...[
                                            l10n.teacherWalletDetailCourse(
                                              '${row['course_name'] ?? '—'}',
                                            ),
                                            l10n.teacherWalletDetailOrder(
                                              '${row['order_number'] ?? '—'}',
                                            ),
                                            l10n.teacherWalletDetailBuyer(
                                              '${row['buyer_name'] ?? '—'}',
                                            ),
                                          ],
                                        ].join('\n'),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: Text(l10n.close),
                                        ),
                                      ],
                                    ),
                                  ),
                                  trailing:
                                      widget.withdrawals && status == 'pending'
                                      ? TextButton(
                                          onPressed: busy
                                              ? null
                                              : () async {
                                                  if (!await teacherToolConfirm(
                                                    context,
                                                    l10n.teacherWalletCancelConfirm(
                                                      amount,
                                                    ),
                                                  )) {
                                                    return;
                                                  }
                                                  if (!mounted) return;
                                                  setState(() => busy = true);
                                                  try {
                                                    await widget.api.post(
                                                      '/wallet/teacher/withdrawals/${row['id']}/cancel',
                                                    );
                                                    if (mounted) {
                                                      setState(
                                                        () => revision++,
                                                      );
                                                    }
                                                  } catch (e) {
                                                    if (context.mounted) {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            l10n.teacherWalletCancelFailed(
                                                              '$e',
                                                            ),
                                                          ),
                                                        ),
                                                      );
                                                    }
                                                  } finally {
                                                    if (mounted) {
                                                      setState(
                                                        () => busy = false,
                                                      );
                                                    }
                                                  }
                                                },
                                          child: Text(l10n.cancel),
                                        )
                                      : null,
                                );
                              },
                            ),
                    ),
                    SafeArea(
                      top: false,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: page > 1
                                ? () => setState(() => page--)
                                : null,
                            tooltip: l10n.teacherPreviousPage,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text(
                            l10n.teacherPageOf(
                              '$page',
                              '${data['total_pages'] ?? 1}',
                            ),
                          ),
                          IconButton(
                            onPressed:
                                page <
                                    (num.tryParse('${data['total_pages']}') ??
                                        1)
                                ? () => setState(() => page++)
                                : null,
                            tooltip: l10n.teacherNextPage,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

String _lastDigits(dynamic value) {
  final text = '$value';
  return text.length > 4 ? text.substring(text.length - 4) : '';
}
