import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/commerce/checkout_cubit.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:study/features/student/presentation/commerce/cart/commerce_ui.dart';
import 'package:study/features/student/presentation/commerce/payment/open_student_payment.dart';
import 'package:study/features/student/presentation/commerce/vouchers/voucher_hub_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở màn xác nhận đơn cho giỏ hàng hoặc "Mua ngay".
Future<void> openOrderConfirm(
  BuildContext context, {
  required List<CheckoutLine> lines,
  required OrderSource source,
  String? voucherCode,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(
    builder: (_) => BlocProvider(
      create: (_) {
        final cubit = CheckoutCubit(
          diContainer<CommerceRepository>(),
          lines: lines,
          source: source,
        );
        if (voucherCode != null) cubit.applyVoucher(voucherCode);
        return cubit;
      },
      child: OrderConfirmScreen(initialVoucher: voucherCode),
    ),
  ),
);

class OrderConfirmScreen extends StatefulWidget {
  const OrderConfirmScreen({super.key, this.initialVoucher});

  final String? initialVoucher;

  @override
  State<OrderConfirmScreen> createState() => _OrderConfirmScreenState();
}

class _OrderConfirmScreenState extends State<OrderConfirmScreen> {
  late final _code = TextEditingController(text: widget.initialVoucher);
  final _note = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickVoucher() async {
    final cubit = context.read<CheckoutCubit>();
    final code = await openVoucherHub(context, pick: true);
    if (!mounted || code == null) return;
    _code.text = code;
    await cubit.applyVoucher(code);
  }

  Future<void> _onOrderCreated(CheckoutState state) async {
    final order = state.order;
    if (order == null) return;
    final navigator = Navigator.of(context);
    await openStudentPayment(
      context,
      orderId: order.id,
      method: state.method == CheckoutPayMethod.qr
          ? StudentPaymentMethod.qrTransfer
          : StudentPaymentMethod.bankTransfer,
    );
    // Đơn đã tạo: không ở lại màn xác nhận để tránh đặt lại
    if (mounted) navigator.pop();
  }

  String? _voucherError(AppLocalizations l10n, CheckoutState state) {
    if (state.voucherCheck != VoucherCheck.invalid) return null;
    final block = state.voucherBlock;
    if (block != null) {
      return switch (block) {
        VoucherBlock.inactive => l10n.studentCheckoutVoucherInactive,
        VoucherBlock.notStarted => l10n.studentCheckoutVoucherNotStarted,
        VoucherBlock.expired => l10n.studentCheckoutVoucherExpired,
        VoucherBlock.pointUnit => l10n.studentCheckoutVoucherPoints,
        VoucherBlock.usedUp => l10n.studentCheckoutVoucherUsedUp,
        VoucherBlock.minPurchase => l10n.studentCheckoutVoucherMin(
          formatMoney(state.voucher?.minPurchaseMoney ?? 0),
        ),
      };
    }
    final failure = state.voucherFailure;
    if (failure is ServerFailure && failure.statusCode == 404) {
      return l10n.studentCheckoutVoucherNotFound;
    }
    return failure == null ? null : commerceFailureText(l10n, failure);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    return BlocConsumer<CheckoutCubit, CheckoutState>(
      listenWhen: (p, c) => p.revision != c.revision,
      listener: (context, state) {
        final failure = state.submitFailure;
        if (failure != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  commerceFailureText(
                    l10n,
                    failure,
                    fallback: l10n.studentCheckoutFailed,
                  ),
                ),
              ),
            );
          return;
        }
        _onOrderCreated(state);
      },
      builder: (context, state) {
        final cubit = context.read<CheckoutCubit>();
        final applied = state.voucherCheck == VoucherCheck.applied;
        final checking = state.voucherCheck == VoucherCheck.checking;
        final error = _voucherError(l10n, state);
        final locked = state.submitting;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.studentCheckoutTitle)),
          body: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              _SectionHead(
                title: l10n.studentCheckoutCourses,
                action: cubit.source == OrderSource.cart
                    ? TextButton(
                        onPressed: locked ? null : () => Navigator.pop(context),
                        child: Text(l10n.studentCheckoutEdit),
                      )
                    : null,
              ),
              for (final line in state.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      CommerceCourseThumb(url: line.thumbnailUrl),
                      AppSpacing.hGap12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              line.title,
                              style: tt.titleSmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              line.className == null
                                  ? l10n.studentCartSelfPaced
                                  : line.className!,
                              style: tt.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.hGap8,
                      CommercePrice(price: line.price, oldPrice: line.oldPrice),
                    ],
                  ),
                ),
              const Divider(height: AppSpacing.xl),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('checkout_voucher_field'),
                            controller: _code,
                            enabled: !applied && !locked,
                            textCapitalization: TextCapitalization.characters,
                            textInputAction: TextInputAction.done,
                            onSubmitted: cubit.applyVoucher,
                            decoration: InputDecoration(
                              labelText: l10n.studentCheckoutVoucherLabel,
                              hintText: l10n.studentCheckoutVoucherHint,
                            ),
                          ),
                        ),
                        AppSpacing.hGap8,
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: AppButton(
                            key: const Key('checkout_voucher_apply'),
                            expand: false,
                            variant: AppButtonVariant.secondary,
                            loading: checking,
                            label: applied
                                ? l10n.studentCheckoutVoucherRemove
                                : l10n.studentCheckoutVoucherApply,
                            onPressed: locked
                                ? null
                                : applied
                                ? () {
                                    _code.clear();
                                    cubit.removeVoucher();
                                  }
                                : () => cubit.applyVoucher(_code.text),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.vGap4,
                    if (applied)
                      Text(
                        l10n.studentCheckoutVoucherApplied(
                          formatMoney(state.discount),
                        ),
                        style: tt.bodySmall?.copyWith(color: tokens.success),
                      )
                    else if (error != null)
                      Text(
                        error,
                        style: tt.bodySmall?.copyWith(color: cs.error),
                      ),
                    if (!applied)
                      TextButton(
                        onPressed: locked ? null : _pickVoucher,
                        child: Text(l10n.studentCheckoutVoucherPick),
                      ),
                    AppSpacing.vGap8,
                    TextField(
                      controller: _note,
                      enabled: !locked,
                      maxLines: 3,
                      minLines: 1,
                      maxLength: 500,
                      decoration: InputDecoration(
                        labelText: l10n.studentCheckoutNote,
                        hintText: l10n.studentCheckoutNoteHint,
                      ),
                    ),
                  ],
                ),
              ),
              _SectionHead(title: l10n.studentCheckoutPayWith),
              RadioGroup<CheckoutPayMethod>(
                groupValue: state.method,
                onChanged: (m) {
                  if (m != null) cubit.selectMethod(m);
                },
                child: Column(
                  children: [
                    _MethodRow(
                      value: CheckoutPayMethod.qr,
                      title: l10n.studentCheckoutQr,
                      subtitle: l10n.studentCheckoutQrSub,
                      enabled: !locked,
                    ),
                    const Divider(
                      height: 1,
                      indent: AppSpacing.lg,
                      endIndent: AppSpacing.lg,
                    ),
                    _MethodRow(
                      value: CheckoutPayMethod.bank,
                      title: l10n.studentCheckoutBank,
                      subtitle: l10n.studentCheckoutBankSub,
                      enabled: !locked,
                    ),
                  ],
                ),
              ),
              const Divider(height: AppSpacing.xl),
              _Kv(l10n.studentCheckoutSubtotal, formatMoney(state.subtotal)),
              if (state.discount > 0)
                _Kv(
                  l10n.studentCheckoutDiscount,
                  '−${formatMoney(state.discount)}',
                  color: tokens.success,
                ),
              _Kv(
                l10n.studentCheckoutTotal,
                formatMoney(state.total),
                strong: true,
              ),
            ],
          ),
          bottomNavigationBar: CommercePayFooter(
            label: l10n.studentCheckoutTotalShort,
            amount: state.total,
            button: AppButton(
              key: const Key('checkout_place'),
              expand: false,
              loading: state.submitting,
              label: state.submitting
                  ? l10n.studentCheckoutPlacing
                  : l10n.studentCheckoutPlace,
              onPressed: checking || state.lines.isEmpty
                  ? null
                  : () => cubit.submit(note: _note.text),
            ),
          ),
        );
      },
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.xs,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?action,
      ],
    ),
  );
}

class _MethodRow extends StatelessWidget {
  const _MethodRow({
    required this.value,
    required this.title,
    required this.subtitle,
    required this.enabled,
  });

  final CheckoutPayMethod value;
  final String title;
  final String subtitle;
  final bool enabled;

  @override
  Widget build(BuildContext context) => RadioListTile<CheckoutPayMethod>(
    value: value,
    enabled: enabled,
    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    title: Text(title),
    subtitle: Text(subtitle),
  );
}

class _Kv extends StatelessWidget {
  const _Kv(this.label, this.value, {this.color, this.strong = false});

  final String label;
  final String value;
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: strong
                  ? tt.titleSmall
                  : tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          Text(
            value,
            style: (strong ? tt.titleMedium : tt.bodyMedium)?.copyWith(
              color: color,
              fontWeight: strong ? FontWeight.w900 : null,
            ),
          ),
        ],
      ),
    );
  }
}
