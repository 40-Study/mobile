import 'package:freezed_annotation/freezed_annotation.dart';

part 'teacher_withdrawal_input.freezed.dart';

/// Input yêu cầu rút tiền — POST /wallet/teacher/withdrawals.
/// [amount] giữ nguyên chuỗi đã validate (`withdrawalError`) như form gửi.
@freezed
abstract class TeacherWithdrawalInput with _$TeacherWithdrawalInput {
  const TeacherWithdrawalInput._();

  const factory TeacherWithdrawalInput({required String amount}) =
      _TeacherWithdrawalInput;

  /// Payload BE (viết tay, không fromJson).
  Map<String, dynamic> toMap() => {'amount': amount};
}
