import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

/// Lỗi tạo/huỷ đơn mua cho con → câu l10n (mã theo backend parent_child_order).
String parentCheckoutFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      NetworkFailure() => networkFailureText(l10n, failure),
      UnauthorizedFailure() => l10n.parentSessionExpired,
      ServerFailure(:final code) => switch (code) {
        'ERR_CHILD_PERMISSION_DENIED' => l10n.parentBuyErrorNoPermission,
        'ERR_CHILD_NOT_LINKED' => l10n.parentApiNotLinked,
        'ERR_ALREADY_ENROLLED' => l10n.parentBuyErrorEnrolled,
        'ERR_CHILD_ORDER_OPEN' => l10n.parentBuyErrorOrderOpen,
        'ERR_CLASS_REQUIRED' => l10n.parentBuyErrorClassRequired,
        'CLASS_FULL' => l10n.parentBuyErrorClassFull,
        'CLASS_NOT_OPEN' ||
        'COURSE_NO_OPEN_CLASS' => l10n.parentBuyErrorClassNotOpen,
        'ERR_SCHEDULE_CONFLICT' => l10n.parentBuyErrorScheduleConflict,
        'ERR_COUPON_INVALID' ||
        'ERR_VOUCHER_NOT_APPLICABLE' => l10n.parentBuyErrorCoupon,
        'ERR_VOUCHER_USAGE_LIMIT' => l10n.parentBuyErrorCouponUsed,
        'VOUCHER_FIRST_ORDER_ONLY' => l10n.parentBuyErrorCouponFirstOrder,
        'COURSE_NOT_FOR_SALE' => l10n.parentBuyErrorNotForSale,
        'ERR_ORDER_IN_PROGRESS' ||
        'IDEMPOTENCY_IN_PROGRESS' => l10n.parentBuyErrorInProgress,
        'ERR_IDEMPOTENCY_MISMATCH' => l10n.parentBuyErrorIdempotencyMismatch,
        'ERR_PAYMENT_VERIFYING' => l10n.parentBuyErrorVerifying,
        'ERR_NOT_ORDER_PURCHASER' => l10n.parentBuyErrorNotPurchaser,
        'ERR_ORDER_NOT_CANCELLABLE' => l10n.parentBuyErrorNotCancellable,
        'ERR_VALIDATION' => l10n.parentBuyErrorValidation,
        _ => l10n.parentBuyErrorGeneric,
      },
      _ => l10n.parentBuyErrorGeneric,
    };
