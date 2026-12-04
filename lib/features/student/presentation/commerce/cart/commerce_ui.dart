import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:study/features/student/presentation/learning/widgets/thumbnail_placeholder.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

/// 1200000 → "1.200.000 đ"
String formatMoney(num amount) {
  final value = amount.round().abs().toString();
  final buffer = StringBuffer(amount < 0 ? '-' : '');
  for (var i = 0; i < value.length; i++) {
    if (i > 0 && (value.length - i) % 3 == 0) buffer.write('.');
    buffer.write(value[i]);
  }
  buffer.write(' đ');
  return buffer.toString();
}

/// Map mã lỗi giỏ hàng / chọn lớp / tạo đơn sang câu l10n.
String commerceFailureText(
  AppLocalizations l10n,
  Failure failure, {
  String? fallback,
}) {
  if (failure is NetworkFailure) return networkFailureText(l10n, failure);
  if (failure is UnauthorizedFailure) return l10n.studentSessionExpired;
  if (isAlreadyEnrolled(failure)) return l10n.studentCartAlreadyEnrolled;
  return switch (failure.code) {
    'ERR_PARENT_CANNOT_PURCHASE' => l10n.studentCartParentBlocked,
    'CLASS_FULL' => l10n.studentClassFull,
    'CLASS_NOT_OPEN' => l10n.studentClassNotOpen,
    'COURSE_NO_OPEN_CLASS' => l10n.courseEnrollNoOpenClass,
    'COURSE_NOT_FOR_SALE' => l10n.studentCheckoutNotForSale,
    'ERR_ORDER_IN_PROGRESS' => l10n.studentCheckoutInProgress,
    'ERR_PAYMENT_VERIFYING' => l10n.studentCheckoutVerifying,
    'VOUCHER_FIRST_ORDER_ONLY' => l10n.studentCheckoutVoucherFirstOrder,
    // POST /orders từ chối coupon_code (order_service.go newCouponRejection)
    'ERR_VOUCHER_NOT_FOUND' => l10n.studentCheckoutVoucherNotFound,
    'ERR_VOUCHER_INACTIVE' => l10n.studentCheckoutVoucherInactive,
    'ERR_VOUCHER_NOT_STARTED' => l10n.studentCheckoutVoucherNotStarted,
    'ERR_VOUCHER_EXPIRED' => l10n.studentCheckoutVoucherExpired,
    'ERR_VOUCHER_MIN_PURCHASE' => l10n.studentCheckoutVoucherMinNotMet,
    'ERR_VOUCHER_PAYMENT_METHOD' => l10n.studentCheckoutVoucherPaymentMethod,
    'ERR_VOUCHER_USAGE_LIMIT' => l10n.studentCheckoutVoucherUsedUp,
    'ERR_VOUCHER_USER_LIMIT' => l10n.studentCheckoutVoucherUserLimit,
    'ERR_VOUCHER_NOT_MONEY_UNIT' => l10n.studentCheckoutVoucherPoints,
    'ERR_VOUCHER_NOT_APPLICABLE' => l10n.studentCheckoutVoucherNotApplicable,
    'ERR_COUPON_INVALID' => l10n.studentCheckoutVoucherInvalid,
    _ => fallback ?? l10n.errorUnknown,
  };
}

/// Lỗi GET /vouchers/code/:code → câu l10n. Mã không có → 404 ERR_NOT_FOUND
/// (voucher_error_responses.go voucherLookupFailed).
String voucherLookupFailureText(AppLocalizations l10n, Failure failure) =>
    failure.code == 'ERR_NOT_FOUND'
    ? l10n.studentCheckoutVoucherNotFound
    : commerceFailureText(l10n, failure);

/// Ảnh bìa vuông nhỏ đầu dòng khoá học.
class CommerceCourseThumb extends StatelessWidget {
  const CommerceCourseThumb({super.key, this.url, this.size = 48});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final u = url;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: SizedBox.square(
          dimension: size,
          child: u == null
              ? ThumbnailPlaceholder(cs: cs)
              : CachedNetworkImage(
                  imageUrl: u,
                  fit: BoxFit.cover,
                  memCacheWidth: (size * dpr).round(),
                  placeholder: (_, _) => ThumbnailPlaceholder(cs: cs),
                  errorWidget: (_, _, _) => ThumbnailPlaceholder(cs: cs),
                ),
        ),
      ),
    );
  }
}

/// Giá in đậm + giá gốc gạch ngang (nếu có).
class CommercePrice extends StatelessWidget {
  const CommercePrice({super.key, required this.price, this.oldPrice});

  final num price;
  final num? oldPrice;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final old = oldPrice;
    return Wrap(
      spacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          formatMoney(price),
          style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (old != null && old > price)
          Text(
            formatMoney(old),
            style: tt.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }
}

/// Đáy cố định: nhãn + tổng tiền bên trái, nút chính bên phải.
class CommercePayFooter extends StatelessWidget {
  const CommercePayFooter({
    super.key,
    required this.label,
    required this.amount,
    required this.button,
    this.labelColor,
  });

  final String label;
  final num amount;
  final Widget button;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodySmall?.copyWith(
                        color: labelColor ?? cs.onSurfaceVariant,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        formatMoney(amount),
                        style: tt.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.hGap12,
              Flexible(child: button),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet xác nhận (Huỷ / hành động nguy hiểm).
Future<bool> showCommerceConfirm(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final tt = Theme.of(ctx).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: tt.titleLarge),
              AppSpacing.vGap8,
              Text(body, style: tt.bodyMedium),
              AppSpacing.vGap24,
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      variant: AppButtonVariant.secondary,
                      label: l10n.cancel,
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: AppButton(
                      variant: AppButtonVariant.danger,
                      label: confirmLabel,
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return ok ?? false;
}
