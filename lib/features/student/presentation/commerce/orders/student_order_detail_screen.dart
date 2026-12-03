import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import '../payment/open_student_payment.dart';
import '../payment/payment_failure_text.dart';
import '../payment/student_payment_qr_screen.dart';
import '../payment/widgets/payment_widgets.dart';
import 'cubit/student_order_detail_cubit.dart';
import 'order_status_label.dart';

/// Chi tiết đơn: đầu màn, khoá, bảng tiền, mốc thời gian; đơn chờ có đáy.
class StudentOrderDetailScreen extends StatefulWidget {
  const StudentOrderDetailScreen({
    super.key,
    required this.orderId,
    this.repository,
  });

  final String orderId;
  final StudentPaymentRepository? repository;

  @override
  State<StudentOrderDetailScreen> createState() =>
      _StudentOrderDetailScreenState();
}

class _StudentOrderDetailScreenState extends State<StudentOrderDetailScreen> {
  late final StudentPaymentRepository _repository;
  late final StudentOrderDetailCubit _cubit;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? StudentPaymentRepository.fromDi();
    _cubit = StudentOrderDetailCubit(_repository, widget.orderId)..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _continuePay(StudentOrder order) async {
    // Dùng lại phương thức cũ; backend trả lại intent còn hạn nếu có
    final method = order.paymentMethod == 'bank_transfer'
        ? StudentPaymentMethod.bankTransfer
        : StudentPaymentMethod.qrTransfer;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StudentPaymentQrScreen(
          orderId: order.id,
          method: method,
          repository: _repository,
        ),
      ),
    );
    if (mounted) await _cubit.load();
  }

  Future<void> _cancel(StudentOrder order) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showPaymentConfirmSheet(
      context,
      title: l10n.studentPayCancelTitle(order.orderNumber),
      message: l10n.studentPayCancelText,
      cancelLabel: l10n.studentPayKeepOrder,
      confirmLabel: l10n.studentPayCancelOrder,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _cubit.cancelRequested();
  }

  Future<void> _copyCode(String code) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final text = AppLocalizations.of(
      context,
    )!.parentPayQrCopied(AppLocalizations.of(context)!.studentOrderCodeLabel);
    await Clipboard.setData(ClipboardData(text: code));
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: MultiBlocListener(
        listeners: [
          BlocListener<StudentOrderDetailCubit, StudentOrderDetailState>(
            listenWhen: (a, b) =>
                b.cancelFailure != null && a.cancelFailure != b.cancelFailure,
            listener: (context, state) =>
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      studentCancelFailureText(l10n, state.cancelFailure!),
                    ),
                  ),
                ),
          ),
          BlocListener<StudentOrderDetailCubit, StudentOrderDetailState>(
            listenWhen: (a, b) => a.cancelledCount != b.cancelledCount,
            listener: (context, _) =>
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.studentOrderCancelDone)),
                ),
          ),
        ],
        child: BlocBuilder<StudentOrderDetailCubit, StudentOrderDetailState>(
          builder: (context, state) {
            final order = state.order;
            return Scaffold(
              appBar: AppBar(
                title: Text(l10n.studentOrderDetailTitle),
                actions: [
                  if (order != null && order.orderNumber.isNotEmpty)
                    IconButton(
                      key: const Key('student_order_copy_code'),
                      tooltip: l10n.studentOrderCopyCode,
                      onPressed: () => _copyCode(order.orderNumber),
                      icon: const Icon(Icons.copy_rounded),
                    ),
                ],
              ),
              body: _body(context, state),
              bottomNavigationBar:
                  order == null || !order.status.isAwaitingPayment
                  ? null
                  : _Footer(
                      state: state,
                      onPay: () => _continuePay(order),
                      onCancel: () => _cancel(order),
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, StudentOrderDetailState state) {
    final l10n = AppLocalizations.of(context)!;
    final order = state.order;
    if (order == null) {
      if (state.status == StudentOrderDetailStatus.loading) {
        return const Center(child: CircularProgressIndicator());
      }
      final notFound =
          state.failure is ServerFailure &&
          (state.failure! as ServerFailure).statusCode == 404;
      return SingleChildScrollView(
        child: AppStateView(
          icon: notFound ? Icons.search_off_rounded : Icons.cloud_off_rounded,
          isError: !notFound,
          title: notFound
              ? l10n.studentOrderNotFound
              : studentPaymentFailureText(l10n, state.failure!),
          actionLabel: notFound ? null : l10n.tryAgainButton,
          onAction: notFound ? null : _cubit.load,
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _cubit.load,
      child: _OrderContent(order: order),
    );
  }
}

class _OrderContent extends StatelessWidget {
  const _OrderContent({required this.order});

  final StudentOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    final (status, tone) = studentOrderStatusLabel(l10n, order.status);
    final time = DateFormat('dd/MM HH:mm', l10n.localeName);
    final method = switch (order.paymentMethod) {
      'qr_transfer' => l10n.studentOrderMethodQr,
      'bank_transfer' => l10n.studentOrderMethodBank,
      _ => null,
    };

    final events = <(String, String, StatusTone)>[
      (l10n.studentOrderCreated, time.format(order.createdAt), StatusTone.info),
      if (order.paidAt case final paid?)
        (l10n.studentOrderPaid, time.format(paid), StatusTone.success),
      if (order.refundedAt case final refunded?)
        (l10n.studentOrdersRefunded, time.format(refunded), StatusTone.info),
      if (order.status.isAwaitingPayment && order.expiresAt != null)
        (
          l10n.studentOrderPayBy,
          time.format(order.expiresAt!),
          StatusTone.warning,
        ),
      if (order.status == StudentOrderStatus.expired)
        (
          l10n.studentOrderStatusExpired,
          order.expiresAt == null ? '' : time.format(order.expiresAt!),
          StatusTone.neutral,
        ),
      if (order.status == StudentOrderStatus.cancelled)
        (l10n.studentOrderCancelledEvent, '', StatusTone.error),
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.studentPayOrderLabel(order.orderNumber),
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  AppSpacing.vGap4,
                  Text(
                    studentVnd(order.totalAmount),
                    key: const Key('student_order_total'),
                    style: tt.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.hGap8,
            Flexible(
              child: StatusDot(label: status, tone: tone),
            ),
          ],
        ),
        if (order.purchasedByParent) ...[
          AppSpacing.vGap8,
          Text(
            l10n.studentOrderParentNote,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
        if (order.refundNeeded) ...[
          AppSpacing.vGap8,
          Text(
            l10n.studentOrderRefundNeeded,
            style: tt.bodySmall?.copyWith(color: t.warningText),
          ),
        ],
        PaymentSectionTitle(l10n.studentOrderCourses),
        for (final (i, item) in order.items.indexed) ...[
          if (i > 0) const Divider(height: 1, thickness: 0.5),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.courseName,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        item.className ?? l10n.studentOrderSelfStudy,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.hGap12,
                Text(
                  studentVnd(item.finalPrice),
                  style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
        PaymentSectionTitle(l10n.studentOrderPayment),
        PaymentKvRow(
          label: l10n.studentOrderSubtotal,
          value: studentVnd(order.subtotal),
        ),
        if (order.discountAmount > 0)
          PaymentKvRow(
            label: l10n.studentOrderDiscount,
            value: '−${studentVnd(order.discountAmount)}',
            valueColor: t.success,
          ),
        PaymentKvRow(
          label: l10n.studentOrderFee,
          value: studentVnd(order.taxAmount),
        ),
        if (method != null)
          PaymentKvRow(label: l10n.studentOrderMethod, value: method),
        PaymentSectionTitle(l10n.studentOrderTimeline),
        for (final (i, e) in events.indexed)
          _TimelineEntry(
            title: e.$1,
            time: e.$2,
            tone: e.$3,
            last: i == events.length - 1,
          ),
      ],
    );
  }
}

/// Mốc thời gian dạng chấm dọc
class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.title,
    required this.time,
    required this.tone,
    required this.last,
  });

  final String title;
  final String time;
  final StatusTone tone;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final color = statusToneColor(context, tone);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 16,
            child: Column(
              children: [
                const SizedBox(height: 6),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(width: 1.5, color: cs.outlineVariant),
                  ),
              ],
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (time.isNotEmpty)
                    Text(
                      time,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.state,
    required this.onPay,
    required this.onCancel,
  });

  final StudentOrderDetailState state;
  final VoidCallback onPay;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final parentOrder = state.order?.purchasedByParent ?? false;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Row(
        children: [
          if (!parentOrder) ...[
            Expanded(
              child: AppButton(
                key: const Key('student_order_cancel'),
                label: l10n.studentPayCancelOrder,
                variant: AppButtonVariant.secondary,
                loading: state.cancelling,
                onPressed: state.canCancel ? onCancel : null,
              ),
            ),
            AppSpacing.hGap12,
          ],
          Expanded(
            child: AppButton(
              key: const Key('student_order_continue_pay'),
              label: l10n.studentOrderContinuePay,
              onPressed: state.cancelling ? null : onPay,
            ),
          ),
        ],
      ),
    );
  }
}
