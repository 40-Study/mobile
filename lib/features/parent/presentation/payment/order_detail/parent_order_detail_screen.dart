import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/payment/parent_order_detail_cubit.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import '../qr/parent_payment_qr_screen.dart';
import '../widgets/parent_order_row.dart';
import '../widgets/payment_formatters.dart';
import '../widgets/receipt_button.dart';

/// Chi tiết đơn con tạo; phụ huynh trả hộ qua VietQR hoặc tải biên lai.
class ParentOrderDetailScreen extends StatelessWidget {
  const ParentOrderDetailScreen({
    super.key,
    required this.order,
    required this.repository,
    this.clock = DateTime.now,
    this.receiptSaver = shareReceiptPdf,
  });

  final ParentChildOrder order;
  final ParentPaymentRepository repository;
  final DateTime Function() clock;
  final ReceiptSaver receiptSaver;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ParentOrderDetailCubit(repository, order)..started(),
      child: _ParentOrderDetailView(
        repository: repository,
        clock: clock,
        receiptSaver: receiptSaver,
      ),
    );
  }
}

class _ParentOrderDetailView extends StatelessWidget {
  const _ParentOrderDetailView({
    required this.repository,
    required this.clock,
    required this.receiptSaver,
  });

  final ParentPaymentRepository repository;
  final DateTime Function() clock;
  final ReceiptSaver receiptSaver;

  Future<void> _openQr(BuildContext context, ParentChildOrder order) async {
    final cubit = context.read<ParentOrderDetailCubit>();
    await Navigator.of(context).push(
      parentScopedRoute<void>(
        context,
        (_) => ParentPaymentQrScreen(
          order: order,
          repository: repository,
          clock: clock,
          receiptSaver: receiptSaver,
        ),
      ),
    );
    // Quay lại thì đọc lại trạng thái đơn
    if (!cubit.isClosed) await cubit.refreshed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ParentOrderDetailCubit, ParentOrderDetailState>(
      builder: (context, state) {
        final failure = state.failure;
        final notFound = failure is ServerFailure && failure.statusCode == 404;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.parentP4OrderDetail)),
          body: notFound
              ? AppStateView(
                  icon: Icons.receipt_long_rounded,
                  title: l10n.parentP4OrderNotFound,
                )
              : RefreshIndicator(
                  onRefresh: () =>
                      context.read<ParentOrderDetailCubit>().refreshed(),
                  child: _content(context, state, l10n),
                ),
          bottomNavigationBar: notFound ? null : _footer(context, state, l10n),
        );
      },
    );
  }

  Widget? _footer(
    BuildContext context,
    ParentOrderDetailState state,
    AppLocalizations l10n,
  ) {
    final order = state.order;
    final now = clock();
    Widget? button;
    if (order.isPayable(now)) {
      final reopen =
          order.status == ParentOrderStatus.processing || order.isReconciling;
      button = AppButton(
        key: const Key('parent_order_pay_button'),
        label: reopen
            ? l10n.parentPayReopenQr
            : l10n.parentPayAmountButton(formatVnd(order.totalAmount)),
        variant: reopen ? AppButtonVariant.secondary : AppButtonVariant.primary,
        onPressed: () => _openQr(context, order),
      );
    } else if (order.isPaid && order.status == ParentOrderStatus.completed) {
      button = ReceiptButton(
        order: order,
        repository: repository,
        saver: receiptSaver,
      );
    }
    if (button == null) return null;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: button,
    );
  }

  Widget _content(
    BuildContext context,
    ParentOrderDetailState state,
    AppLocalizations l10n,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final order = state.order;
    final now = clock();
    final status = orderDisplayStatus(l10n, order, now);
    final ps = state.paymentStatus;
    final date = DateFormat('dd/MM').format(order.createdAt);
    final reconciling =
        order.isReconciling ||
        (order.status == ParentOrderStatus.processing && order.isPayable(now));

    String? note;
    var noteColor = cs.onSurfaceVariant;
    if (ps != null && ps.latePaymentReceived) {
      note = l10n.parentPayLateNote;
      noteColor = context.tokens.warningText;
    } else if (ps != null && ps.bankUnavailable) {
      note = l10n.parentP4BankUnavailable;
    } else if (reconciling) {
      note = l10n.parentPayTransferNote;
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (state.status == ParentOrderDetailStatus.loading)
          const LinearProgressIndicator(minHeight: 2)
        else
          const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.parentPayOrderedByChild(date),
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.parentP4OrderNumber(order.orderNumber),
                style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.xs),
              OrderStatusText(label: status.label, tone: status.tone),
              if (state.failure != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.parentP4StaleDetail,
                        style: tt.bodySmall?.copyWith(color: cs.error),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.read<ParentOrderDetailCubit>().refreshed(),
                      child: Text(l10n.tryAgainButton),
                    ),
                  ],
                ),
              ],
              if (note != null) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: noteColor,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        note,
                        style: tt.bodyMedium?.copyWith(color: noteColor),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        PaymentSectionHeader(title: l10n.parentPayCourses),
        if (order.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              l10n.parentP4NoData,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        for (final (i, item) in order.items.indexed) ...[
          if (i > 0) const PaymentRowDivider(),
          AppListRow(
            title: item.courseName,
            subtitle: item.className == null
                ? null
                : '${l10n.parentP4Class}: ${item.className}',
            trailing: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.4,
              ),
              child: Text(
                formatVnd(item.price > 0 ? item.price : item.finalPrice),
                textAlign: TextAlign.right,
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Divider(height: AppSpacing.lg, thickness: 0.5),
        ),
        if (order.taxAmount > 0)
          _Kv(label: l10n.parentP4Subtotal, value: formatVnd(order.subtotal)),
        if (order.discountAmount > 0)
          _Kv(
            label: l10n.parentP4Discount,
            value: '− ${formatVnd(order.discountAmount)}',
          ),
        if (order.taxAmount > 0)
          _Kv(label: l10n.parentP4Tax, value: formatVnd(order.taxAmount)),
        _Kv(
          label: l10n.parentP4Total,
          value: formatVnd(order.totalAmount),
          emphasize: true,
        ),
        if (order.paidAt != null)
          _Kv(
            label: l10n.parentP4PaidAt,
            value: formatOrderDateTime(order.paidAt!),
          ),
      ],
    );
  }
}

class _Kv extends StatelessWidget {
  const _Kv({required this.label, required this.value, this.emphasize = false});

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs + 2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text(
              label,
              style: emphasize
                  ? tt.titleSmall?.copyWith(fontWeight: FontWeight.w700)
                  : tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Chữ to/màn hẹp => value xuống dòng thay vì tràn, vẫn sát phải
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: emphasize
                  ? tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)
                  : tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
