import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/payment/parent_order_history_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';

import '../widgets/parent_order_card.dart';
import '../widgets/payment_formatters.dart';

/// Tất cả đơn của các con đang chọn — lọc `status` ở server, phân trang.
class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({
    super.key,
    required this.repository,
    required this.children,
    required this.onOpenOrder,
    this.clock = DateTime.now,
    this.pageSize = 20,
  });

  final ParentPaymentRepository repository;
  final List<FamilyScopeChild> children;
  final ValueChanged<ParentChildOrder> onOpenOrder;
  final DateTime Function() clock;
  final int pageSize;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ParentOrderHistoryCubit(repository, children, pageSize: pageSize)
            ..started(),
      child: _HistoryView(onOpenOrder: onOpenOrder, clock: clock),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView({required this.onOpenOrder, required this.clock});

  final ValueChanged<ParentChildOrder> onOpenOrder;
  final DateTime Function() clock;

  static const _filters = [
    ParentOrderStatus.pending,
    ParentOrderStatus.processing,
    ParentOrderStatus.completed,
    ParentOrderStatus.cancelled,
    ParentOrderStatus.expired,
    ParentOrderStatus.refunded,
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ParentOrderHistoryCubit>();
    return Scaffold(
      backgroundColor: cs.surfaceContainer,
      appBar: AppBar(title: Text(l10n.parentP4AllOrders)),
      body: BlocBuilder<ParentOrderHistoryCubit, ParentOrderHistoryState>(
        builder: (context, state) {
          final now = clock();
          Widget chip(String label, ParentOrderStatus? status) => ChoiceChip(
            label: Text(label),
            selected: state.filter == status,
            onSelected: (_) => cubit.filterChanged(status),
          );
          return CustomScrollView(
            slivers: [
              // Wrap thay vì scroll ngang để chip nào cũng thấy khi chữ to
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      chip(l10n.parentP4FilterAll, null),
                      for (final s in _filters)
                        chip(orderStatusLabel(l10n, s), s),
                    ],
                  ),
                ),
              ),
              ..._body(context, state, l10n, cs, now, cubit),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    ParentOrderHistoryState state,
    AppLocalizations l10n,
    ColorScheme cs,
    DateTime now,
    ParentOrderHistoryCubit cubit,
  ) {
    Widget centered(Widget child) => SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(padding: const EdgeInsets.all(24), child: child),
      ),
    );
    switch (state.status) {
      case ParentOrderHistoryStatus.loading:
        return [centered(const CircularProgressIndicator())];
      case ParentOrderHistoryStatus.failure:
        return [
          centered(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.parentPaymentLoadFailed, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: cubit.started,
                  child: Text(l10n.tryAgainButton),
                ),
              ],
            ),
          ),
        ];
      case ParentOrderHistoryStatus.success:
        if (state.orders.isEmpty && !state.hasMore) {
          return [
            centered(
              Text(
                state.filter == null
                    ? l10n.parentP4Empty
                    : l10n.parentP4EmptyFiltered,
                textAlign: TextAlign.center,
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ),
          ];
        }
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            sliver: SliverList.builder(
              itemCount: state.orders.length,
              itemBuilder: (_, i) => ParentOrderCard(
                order: state.orders[i],
                highlightOverdue: state.orders[i].isOverdue(now),
                onTap: () => onOpenOrder(state.orders[i]),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              child: Column(
                children: [
                  if (state.failure != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l10n.parentPaymentLoadFailed,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: cs.error),
                      ),
                    ),
                  if (state.hasMore)
                    state.isLoadingMore
                        ? const CircularProgressIndicator()
                        : OutlinedButton(
                            onPressed: cubit.moreRequested,
                            child: Text(l10n.parentP4LoadMore),
                          ),
                ],
              ),
            ),
          ),
        ];
    }
  }
}
