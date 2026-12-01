import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/payment/parent_order_detail_cubit.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';

import '../widgets/payment_formatters.dart';
import '../widgets/tuition_web_link.dart';

/// Chi tiết đơn của con (chỉ xem): khoá, lớp, số tiền, trạng thái, hạn giữ chỗ.
class ParentOrderDetailScreen extends StatelessWidget {
  const ParentOrderDetailScreen({
    super.key,
    required this.order,
    required this.repository,
    this.webBaseUrl,
    this.launcher = launchTuitionUrl,
    this.clock = DateTime.now,
  });

  final ParentChildOrder order;
  final ParentPaymentRepository repository;
  final String? webBaseUrl;
  final TuitionUrlLauncher launcher;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ParentOrderDetailCubit(repository, order)..started(),
      child: _ParentOrderDetailView(
        webBaseUrl: webBaseUrl,
        launcher: launcher,
        clock: clock,
      ),
    );
  }
}

class _ParentOrderDetailView extends StatelessWidget {
  const _ParentOrderDetailView({
    required this.webBaseUrl,
    required this.launcher,
    required this.clock,
  });

  final String? webBaseUrl;
  final TuitionUrlLauncher launcher;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: cs.surfaceContainer,
      appBar: AppBar(title: Text(l10n.parentP4OrderDetail)),
      body: BlocBuilder<ParentOrderDetailCubit, ParentOrderDetailState>(
        builder: (context, state) {
          final failure = state.failure;
          final notFound =
              failure is ServerFailure && failure.statusCode == 404;
          return RefreshIndicator(
            onRefresh: () => context.read<ParentOrderDetailCubit>().refreshed(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                if (state.status == ParentOrderDetailStatus.loading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: LinearProgressIndicator(),
                  ),
                if (failure != null) ...[
                  _Notice(
                    text: notFound
                        ? l10n.parentP4OrderNotFound
                        : l10n.parentP4StaleDetail,
                    color: cs.error,
                    icon: Icons.error_outline_rounded,
                    action: notFound
                        ? null
                        : TextButton(
                            onPressed: () => context
                                .read<ParentOrderDetailCubit>()
                                .refreshed(),
                            child: Text(l10n.tryAgainButton),
                          ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (!notFound) ..._content(context, state, l10n, cs),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    ParentOrderDetailState state,
    AppLocalizations l10n,
    ColorScheme cs,
  ) {
    final order = state.order;
    final now = clock();
    final payable = order.isPayable(now);
    final ps = state.paymentStatus;
    final webUri = TuitionWebLink.childTuitionUri(webBaseUrl, order.childId);
    return [
      _Card(
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                l10n.parentP4OrderNumber(order.orderNumber),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
              PaymentStateBadge(state: order.paymentState),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.parentP4CreatedAt(formatOrderDateTime(order.createdAt))}'
            ' · ${orderStatusLabel(l10n, order.status)}',
            style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
          ),
          if (order.childName != null) ...[
            const SizedBox(height: 2),
            Text(
              order.childName!,
              style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            paymentStateHint(l10n, order.paymentState),
            style: TextStyle(fontSize: 13, color: cs.onSurface, height: 1.4),
          ),
        ],
      ),
      if (ps != null && ps.latePaymentReceived) ...[
        const SizedBox(height: 12),
        _Notice(
          text: l10n.parentP4LatePayment,
          color: cs.tertiary,
          icon: Icons.info_outline_rounded,
        ),
      ] else if (ps != null && ps.reconciling) ...[
        const SizedBox(height: 12),
        _Notice(
          text: l10n.parentP4Reconciling,
          color: cs.primary,
          icon: Icons.sync_rounded,
        ),
      ] else if (ps != null && ps.bankUnavailable) ...[
        const SizedBox(height: 12),
        _Notice(
          text: l10n.parentP4BankUnavailable,
          color: cs.tertiary,
          icon: Icons.cloud_off_rounded,
        ),
      ],
      const SizedBox(height: 12),
      _Card(
        children: [
          Text(
            l10n.parentP4Courses,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: cs.onSurfaceVariant,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          if (order.items.isEmpty)
            Text(
              l10n.parentP4NoData,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.courseName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                        if (item.className != null)
                          Text(
                            '${l10n.parentP4Class}: ${item.className}',
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 2,
                    child: Text(
                      formatVnd(item.finalPrice),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 20),
          if (order.discountAmount > 0 || order.taxAmount > 0)
            _Row(
              label: l10n.parentP4Subtotal,
              value: formatVnd(order.subtotal),
            ),
          if (order.discountAmount > 0)
            _Row(
              label: l10n.parentP4Discount,
              value: formatVnd(-order.discountAmount),
            ),
          if (order.taxAmount > 0)
            _Row(label: l10n.parentP4Tax, value: formatVnd(order.taxAmount)),
          _Row(
            label: l10n.parentP4Total,
            value: formatVnd(order.totalAmount),
            emphasize: true,
          ),
          if (order.paidAt != null)
            _Row(
              label: l10n.parentP4PaidAt,
              value: formatOrderDateTime(order.paidAt!),
            ),
          if (payable && order.expiresAt != null)
            _Row(
              label: l10n.parentP4HoldUntil,
              value: formatOrderDateTime(order.expiresAt!),
            ),
        ],
      ),
      if (payable) ...[
        const SizedBox(height: 16),
        TuitionWebAction(
          uri: webUri,
          label: l10n.parentP4PayOnWeb,
          hint: l10n.parentP4PayOnWebHint,
          launcher: launcher,
        ),
      ],
      if (order.status == ParentOrderStatus.completed) ...[
        const SizedBox(height: 16),
        TuitionWebAction(
          uri: webUri,
          label: l10n.parentP4ReceiptOnWeb,
          hint: l10n.parentP4ReceiptHint,
          launcher: launcher,
          icon: Icons.receipt_long_rounded,
          outlined: true,
        ),
      ],
    ];
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: emphasize ? FontWeight.w700 : FontWeight.w400,
                color: emphasize ? cs.onSurface : cs.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: emphasize ? 16 : 13,
                fontWeight: emphasize ? FontWeight.w800 : FontWeight.w500,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.text,
    required this.color,
    required this.icon,
    this.action,
  });

  final String text;
  final Color color;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: cs.onSurface, height: 1.4),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
