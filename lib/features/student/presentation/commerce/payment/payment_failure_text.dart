import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

/// Lỗi chung (mạng / phiên / không rõ) → l10n, không lộ message backend
String studentPaymentFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      NetworkFailure() => networkFailureText(l10n, failure),
      UnauthorizedFailure() => l10n.studentSessionExpired,
      _ => l10n.errorUnknown,
    };

/// Lỗi bấm "Tôi đã chuyển"
String studentCheckFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure.code) {
      'ERR_PAYMENT_PROVIDER_UNAVAILABLE' => l10n.parentP4BankUnavailable,
      'ERR_PAYMENT_VERIFYING' => l10n.studentPayVerifying,
      _ when failure is NetworkFailure || failure is UnauthorizedFailure =>
        studentPaymentFailureText(l10n, failure),
      _ => l10n.parentPayResultErrorText,
    };

/// Lỗi huỷ đơn
String studentCancelFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure.code) {
      'ERR_PAYMENT_PROVIDER_UNAVAILABLE' => l10n.parentP4BankUnavailable,
      'ERR_PAYMENT_VERIFYING' => l10n.studentPayVerifying,
      'ERR_ORDER_CREATED_BY_PARENT' => l10n.studentPayParentOrder,
      _ => studentPaymentFailureText(l10n, failure),
    };
