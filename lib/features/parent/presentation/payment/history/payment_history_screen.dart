import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/payment/parent_order_history_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/widgets/payment_formatters.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import '../widgets/parent_order_row.dart';

/// Lịch sử giao dịch: chip năm, nhóm theo tháng, ô ngày bên trái.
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

class _HistoryView extends StatefulWidget {
  const _HistoryView({required this.onOpenOrder, required this.clock});

  final ValueChanged<ParentChildOrder> onOpenOrder;
  final DateTime Function() clock;

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  // null = năm mới nhất có đơn
  int? _year;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.parentPayHistoryTitle)),
      body: BlocBuilder<ParentOrderHistoryCubit, ParentOrderHistoryState>(
        builder: (context, state) => _body(context, state, l10n),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    ParentOrderHistoryState state,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<ParentOrderHistoryCubit>();
    switch (state.status) {
      case ParentOrderHistoryStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case ParentOrderHistoryStatus.failure:
        return AppStateView(
          icon: Icons.cloud_off_rounded,
          isError: true,
          title: l10n.parentPaymentLoadFailed,
          actionLabel: l10n.tryAgainButton,
          onAction: cubit.started,
        );
      case ParentOrderHistoryStatus.success:
        break;
    }

    final years = state.orders.map((o) => o.createdAt.year).toSet().toList()
      ..sort((a, b) => b.compareTo(a));
    final year = years.contains(_year)
        ? _year!
        : (years.isEmpty ? widget.clock().year : years.first);
    final orders = state.orders.where((o) => o.createdAt.year == year).toList();

    final children = <Widget>[
      if (years.isNotEmpty)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              for (final y in years) ...[
                ChoiceChip(
                  label: Text('$y'),
                  selected: y == year,
                  onSelected: (_) => setState(() => _year = y),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
            ],
          ),
        ),
    ];

    if (orders.isEmpty && !state.hasMore) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xxl),
          child: AppStateView(
            icon: Icons.receipt_long_rounded,
            title: l10n.parentPayHistoryEmpty,
          ),
        ),
      );
    } else {
      int? month;
      for (final o in orders) {
        if (o.createdAt.month != month) {
          month = o.createdAt.month;
          children.add(_MonthHeader(label: l10n.parentPayMonth(month)));
        } else {
          children.add(const PaymentRowDivider());
        }
        children.add(
          ParentOrderRow(
            order: o,
            now: widget.clock(),
            leading: _DateBox(date: o.createdAt),
            subtitle: _subtitle(l10n, o),
            onTap: () => widget.onOpenOrder(o),
          ),
        );
      }
    }

    children.add(
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        child: Column(
          children: [
            if (state.failure != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  l10n.parentPaymentLoadFailed,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (state.hasMore)
              state.isLoadingMore
                  ? const CircularProgressIndicator()
                  : TextButton(
                      onPressed: cubit.moreRequested,
                      child: Text(l10n.parentP4LoadMore),
                    ),
          ],
        ),
      ),
    );

    return ListView(children: children);
  }

  String? _subtitle(AppLocalizations l10n, ParentChildOrder o) {
    final parts = [
      if (o.childName != null && o.childName!.trim().isNotEmpty)
        o.childName!.trim(),
      if (o.status == ParentOrderStatus.refunded) l10n.parentPayRefundedSuffix,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: tt.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Ô ngày: số ngày to + "Th11"
class _DateBox extends StatelessWidget {
  const _DateBox({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return SizedBox(
      width: 40,
      child: Column(
        children: [
          Text(
            '${date.day}',
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            formatMonthShort(context, date),
            style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
