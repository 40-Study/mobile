import 'package:intl/intl.dart';
import 'package:study/l10n/app_localizations.dart';

String teacherMoney(dynamic value) {
  final amount = num.tryParse('$value');
  return amount == null || !amount.isFinite
      ? '—'
      : '${NumberFormat.decimalPattern('vi').format(amount)} ₫';
}

String teacherMaskedAccount(String account, AppLocalizations l10n) =>
    account.isEmpty
    ? l10n.teacherWalletNoAccountNumber
    : '••••${account.length > 4 ? account.substring(account.length - 4) : ''}';
