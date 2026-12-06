import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/l10n/app_localizations.dart';

/// The wallet response is the authority for withdrawal limits and availability.
String? withdrawalError(
  Map<String, dynamic> wallet,
  String amount, {
  AppLocalizations? l10n,
}) {
  final t = teacherL10n(l10n);
  final value = num.tryParse(amount.trim());
  num number(String key) => num.tryParse('${wallet[key]}') ?? 0;
  if (wallet['has_open_withdrawal'] == true) {
    return t.teacherWithdrawOpenRequest;
  }
  if ([
    'bank_name',
    'bank_account_number',
    'bank_account_name',
  ].any((key) => '${wallet[key] ?? ''}'.trim().isEmpty)) {
    return t.teacherWithdrawBankIncomplete;
  }
  if (value == null ||
      !value.isFinite ||
      value <= 0 ||
      value != value.truncate()) {
    return t.teacherWithdrawAmountInvalid;
  }
  if (value < number('min_withdrawal_amount')) {
    return t.teacherWithdrawBelowMinimum;
  }
  if (value > number('available_balance')) return t.teacherWithdrawInsufficient;
  return null;
}

/// Che số tiền khi đang ẩn (nút 👁).
String teacherMaskMoney(String formatted, {required bool hidden}) =>
    hidden ? '•••••• đ' : formatted;
