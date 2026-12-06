import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_fetch_view.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';
import 'package:study/features/teacher/repository/teacher_account_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import '../../data/teacher_api.dart';
import '../widgets/teacher_ui.dart';
import '../widgets/teacher_widgets.dart';
import 'teacher_money_visibility.dart';
import 'teacher_wallet_detail_screen.dart';

/// Lịch sử: tab Giao dịch / Đơn chờ / Rút tiền; [withdrawals] chọn tab mở đầu.
class TeacherWalletHistory extends StatefulWidget {
  const TeacherWalletHistory({
    super.key,
    required this.api,
    required this.withdrawals,
  });
  final TeacherApi api;
  final bool withdrawals;
  @override
  State<TeacherWalletHistory> createState() => _TeacherWalletHistoryState();
}

class _TeacherWalletHistoryState extends State<TeacherWalletHistory> {
  int page = 1, revision = 0;
  // Mặc định chỉ đơn đã hoàn tất (vào số dư); "Tất cả" gồm cả đơn chờ/huỷ
  String filter = 'income';
  late int tab = widget.withdrawals ? 2 : 0;
  bool get withdrawals => tab == 2;
  late final TeacherAccountRepository _account =
      teacherRepo<TeacherAccountRepository>(
        widget.api,
        TeacherAccountRepositoryImpl.new,
      );
  // Đơn chờ: load 1 lần để có số trên tab
  late final _pending = TeacherLoadCubit<List<Map<String, dynamic>>>(
    _account.pendingOrders,
  )..load();

  @override
  void dispose() {
    _pending.close();
    super.dispose();
  }

  // Backend filter nhận income/refund, giá trị khác trả mọi giao dịch
  static const _filters = ['', 'income', 'refund'];

  Future<void> _open(Map<String, dynamic> row) async {
    final changed = await teacherPush<bool>(
      context,
      TeacherWalletDetailScreen(
        api: widget.api,
        row: row,
        withdrawal: withdrawals,
      ),
    );
    if (changed == true && mounted) setState(() => revision++);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 3,
      initialIndex: tab,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.teacherWalletHistoryTitle),
          actions: const [TeacherMoneyEyeButton()],
          bottom: TabBar(
            onTap: (i) => setState(() {
              tab = i;
              page = 1;
            }),
            tabs: [
              Tab(text: l10n.teacherWalletTabTransactions),
              BlocBuilder<
                TeacherLoadCubit<List<Map<String, dynamic>>>,
                TeacherLoadState<List<Map<String, dynamic>>>
              >(
                bloc: _pending,
                builder: (context, state) {
                  final count = state.data?.length ?? 0;
                  return Tab(
                    text: count == 0
                        ? l10n.teacherWalletTabPending
                        : l10n.teacherWalletTabPendingCount(count),
                  );
                },
              ),
              Tab(text: l10n.teacherWalletTabWithdrawals),
            ],
          ),
        ),
        body: Column(
          children: [
            if (tab == 1)
              Expanded(child: _pendingView(l10n))
            else ...[
              if (!withdrawals)
                TeacherFilterChips(
                  labels: [
                    l10n.teacherWalletFilterAll,
                    l10n.teacherWalletFilterIncome,
                    l10n.teacherWalletRefund,
                  ],
                  selected: _filters.indexOf(filter),
                  onSelected: (i) => setState(() {
                    filter = _filters[i];
                    page = 1;
                  }),
                ),
              if (!withdrawals)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    0,
                  ),
                  child: Text(
                    l10n.teacherWalletGrossNote,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              Expanded(
                child: TeacherFetchView<Map<String, dynamic>>(
                  key: ValueKey('$withdrawals/$page/$filter/$revision'),
                  fetch: () => _account.walletPage(
                    withdrawals: withdrawals,
                    page: page,
                    type: filter,
                  ),
                  builder: (context, data) {
                    final rows = teacherList(
                      data,
                      keys: [withdrawals ? 'items' : 'transactions'],
                    );
                    final totalPages =
                        num.tryParse('${data['total_pages']}') ?? 1;
                    if (rows.isEmpty) {
                      return AppStateView(
                        icon: Icons.account_balance_wallet_outlined,
                        title: withdrawals
                            ? l10n.teacherWalletNoWithdrawals
                            : l10n.teacherWalletNoTransactions,
                        message: withdrawals
                            ? l10n.teacherWalletNoWithdrawalsMessage
                            : l10n.teacherWalletNoTransactionsMessage,
                      );
                    }
                    return Column(
                      children: [
                        Expanded(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: TeacherMoneyVisibility.hidden,
                            builder: (context, hidden, _) => ListView(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.lg,
                              ),
                              children: [
                                TeacherSection(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.lg,
                                    AppSpacing.sm,
                                    AppSpacing.lg,
                                    0,
                                  ),
                                  children: [
                                    for (final (i, row) in rows.indexed)
                                      TeacherWalletRow(
                                        // Không có id; 1 đơn nhiều khoá
                                        key: Key(
                                          'teacher_wallet_${row['id'] ?? row['order_id']}_$i',
                                        ),
                                        row: row,
                                        withdrawal: withdrawals,
                                        hidden: hidden,
                                        onTap: () => _open(row),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (totalPages > 1)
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
                                  l10n.teacherPageOf('$page', '$totalPages'),
                                ),
                                IconButton(
                                  onPressed: page < totalPages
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
          ],
        ),
      ),
    );
  }

  Widget _pendingView(AppLocalizations l10n) =>
      BlocBuilder<
        TeacherLoadCubit<List<Map<String, dynamic>>>,
        TeacherLoadState<List<Map<String, dynamic>>>
      >(
        bloc: _pending,
        builder: (context, state) {
          final failure = state.failure;
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (failure != null && state.status == TeacherLoadStatus.failure) {
            return TeacherErrorView(failure: failure, onRetry: _pending.load);
          }
          final rows = state.data ?? const <Map<String, dynamic>>[];
          if (rows.isEmpty) {
            return AppStateView(
              icon: Icons.hourglass_empty_rounded,
              title: l10n.teacherWalletNoPending,
              message: l10n.teacherWalletNoPendingMessage,
            );
          }
          return RefreshIndicator(
            onRefresh: _pending.load,
            child: ValueListenableBuilder<bool>(
              valueListenable: TeacherMoneyVisibility.hidden,
              builder: (context, hidden, _) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Text(
                      l10n.teacherWalletPendingNote,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TeacherSection(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      0,
                    ),
                    children: [
                      for (final (i, row) in rows.indexed)
                        TeacherWalletRow(
                          key: Key('teacher_wallet_pending_${row['id']}_$i'),
                          row: row,
                          withdrawal: false,
                          hidden: hidden,
                          onTap: () => _open(row),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
}
