import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

String walletFailureText(AppLocalizations l10n, Failure failure) {
  if (failure is NetworkFailure) return networkFailureText(l10n, failure);
  if (failure is UnauthorizedFailure) return l10n.studentSessionExpired;
  return switch (failure.code) {
    'IDEMPOTENCY_IN_PROGRESS' => l10n.studentCoinsPending,
    'INSUFFICIENT_COINS' => l10n.studentCoinsInsufficient,
    'OUT_OF_STOCK' => l10n.studentCoinsOutOfStock,
    'VOUCHER_ALREADY_OWNED' => l10n.studentCoinsOwned,
    'REWARD_UNAVAILABLE' => l10n.studentCoinsUnavailable,
    _ => l10n.errorUnknown,
  };
}
