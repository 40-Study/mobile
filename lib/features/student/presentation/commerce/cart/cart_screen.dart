import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/commerce/cart_cubit.dart';
import 'package:study/features/student/bloc/commerce/checkout_cubit.dart';
import 'package:study/features/student/bloc/learning/learning_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_event.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:study/features/student/presentation/commerce/checkout/order_confirm_screen.dart';
import 'package:study/features/student/presentation/learning/explore_courses_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'class_picker_sheet.dart';
import 'commerce_ui.dart';

/// Mở giỏ hàng; [voucherCode] điền sẵn ở bước xác nhận đơn (từ kho voucher).
Future<void> openStudentCart(BuildContext context, {String? voucherCode}) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => CartCubit(diContainer<CommerceRepository>())..load(),
          child: CartScreen(voucherCode: voucherCode),
        ),
      ),
    );

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.voucherCode});

  final String? voucherCode;

  Future<void> _clear(BuildContext context, CartState state) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<CartCubit>();
    final ok = await showCommerceConfirm(
      context,
      title: l10n.studentCartClearTitle,
      body: l10n.studentCartClearBody(state.items.length),
      confirmLabel: l10n.studentCartClearConfirm,
    );
    if (ok) await cubit.clear();
  }

  Future<void> _pickClass(BuildContext context, CartItem item) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<CartCubit>();
    final picked = await showClassPickerSheet(
      context,
      courseId: item.courseId,
      courseTitle: item.course.title,
      actionLabel: l10n.confirm,
      initialClassId: item.classId,
    );
    if (picked != null && picked.id != item.classId) {
      await cubit.setClass(item.courseId, picked.id);
    }
  }

  Future<void> _checkout(BuildContext context, CartState state) async {
    final cubit = context.read<CartCubit>();
    await openOrderConfirm(
      context,
      lines: [for (final i in state.items) CheckoutLine.fromCart(i)],
      source: OrderSource.cart,
      voucherCode: voucherCode,
    );
    // Quay lại: giỏ có thể đã đổi (đơn đã tạo / sửa lớp)
    if (!cubit.isClosed) await cubit.load();
  }

  void _explore(BuildContext context) => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) =>
            diContainer<LearningBloc>()..add(const LearningStarted()),
        child: const ExploreCoursesScreen(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    return BlocConsumer<CartCubit, CartState>(
      listenWhen: (p, c) => p.revision != c.revision,
      listener: (context, state) {
        final failure = state.actionFailure;
        final message = failure != null
            ? commerceFailureText(
                l10n,
                failure,
                fallback: l10n.studentCartActionFailed,
              )
            : state.notice == CartNotice.removed
            ? l10n.studentCartRemoved
            : null;
        if (message == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      builder: (context, state) {
        final hasItems =
            state.status == CartStatus.success && state.items.isNotEmpty;
        final missing = state.missingClass;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              hasItems
                  ? l10n.studentCartTitleCount(state.items.length)
                  : l10n.studentCartTitle,
            ),
            actions: [
              if (hasItems)
                IconButton(
                  key: const Key('cart_clear'),
                  tooltip: l10n.studentCartClearTooltip,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: state.clearing || state.busy.isNotEmpty
                      ? null
                      : () => _clear(context, state),
                ),
            ],
          ),
          body: switch (state.status) {
            CartStatus.initial || CartStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            CartStatus.failure => AppStateView(
              icon: Icons.cloud_off_rounded,
              title: l10n.studentCartLoadError,
              message: commerceFailureText(l10n, state.failure!),
              isError: true,
              actionLabel: l10n.tryAgainButton,
              onAction: context.read<CartCubit>().load,
            ),
            CartStatus.success when state.items.isEmpty => AppStateView(
              icon: Icons.shopping_cart_outlined,
              title: l10n.studentCartEmptyTitle,
              message: l10n.studentCartEmptyBody,
              actionLabel: l10n.studentLearningExploreCourses,
              onAction: () => _explore(context),
            ),
            CartStatus.success => RefreshIndicator(
              onRefresh: context.read<CartCubit>().load,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                itemCount: state.items.length,
                separatorBuilder: (_, _) => const Divider(
                  height: 1,
                  indent: AppSpacing.lg,
                  endIndent: AppSpacing.lg,
                ),
                itemBuilder: (context, i) {
                  final item = state.items[i];
                  return _CartRow(
                    item: item,
                    busy: state.busy.contains(item.courseId) || state.clearing,
                    onRemove: () =>
                        context.read<CartCubit>().remove(item.courseId),
                    onPickClass: () => _pickClass(context, item),
                  );
                },
              ),
            ),
          },
          bottomNavigationBar: hasItems
              ? CommercePayFooter(
                  label: missing > 0
                      ? l10n.studentCartNeedClass(missing)
                      : l10n.studentCartTotalCount(state.items.length),
                  labelColor: missing > 0 ? tokens.streak : null,
                  amount: state.total,
                  button: AppButton(
                    key: const Key('cart_checkout'),
                    label: l10n.studentCartCheckout,
                    expand: false,
                    onPressed: state.canCheckout
                        ? () => _checkout(context, state)
                        : null,
                  ),
                )
              : null,
        );
      },
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({
    required this.item,
    required this.busy,
    required this.onRemove,
    required this.onPickClass,
  });

  final CartItem item;
  final bool busy;
  final VoidCallback onRemove;
  final VoidCallback onPickClass;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final course = item.course;
    final sub = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final Widget classLine;
    if (!course.isCohort) {
      classLine = Text(l10n.studentCartSelfPaced, style: sub);
    } else {
      final missing = item.classId == null;
      classLine = Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            missing ? l10n.studentCartNoClass : item.className ?? '',
            style: missing
                ? sub?.copyWith(
                    color: tokens.streak,
                    fontWeight: FontWeight.w700,
                  )
                : sub,
          ),
          Text(' · ', style: sub),
          TextButton(
            onPressed: busy ? null : onPickClass,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 40),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            child: Text(
              missing ? l10n.studentCartPickClass : l10n.studentCartChangeClass,
            ),
          ),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: CommerceCourseThumb(url: course.thumbnailUrl),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  style: tt.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                classLine,
                CommercePrice(
                  price: course.effectivePrice,
                  oldPrice: course.price,
                ),
              ],
            ),
          ),
          busy
              ? const SizedBox.square(
                  dimension: 48,
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  tooltip: l10n.studentCartRemoveTooltip,
                  onPressed: onRemove,
                  icon: Icon(Icons.close_rounded, color: cs.onSurfaceVariant),
                ),
        ],
      ),
    );
  }
}
