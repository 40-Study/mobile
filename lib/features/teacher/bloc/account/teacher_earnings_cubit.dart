import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/account_api.dart';
import 'package:study/features/teacher/data/models/teacher_withdrawal_input.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';

export '../common/teacher_load_state.dart';

/// Lỗi gửi rút tiền không rõ kết quả (timeout / mất mạng / 5xx): yêu cầu có
/// thể đã tới BE nên không được gửi lại từ cùng form.
bool teacherWithdrawalUncertain(Failure failure) => switch (failure) {
  NetworkFailure() => true,
  ServerFailure(:final statusCode) => statusCode == null || statusCode >= 500,
  _ => false,
};

@immutable
class TeacherEarningsState extends Equatable {
  const TeacherEarningsState({
    this.load = const TeacherLoadState(),
    this.sending = false,
    this.uncertain = false,
    this.uncertainNotice = false,
  });

  final TeacherLoadState<TeacherEarningsData> load;

  /// Đang gửi yêu cầu rút.
  final bool sending;

  /// Lần gửi trước không rõ kết quả → chặn rút cho tới khi tải lại thấy
  /// không có yêu cầu mở.
  final bool uncertain;

  /// Hiện cảnh báo "kiểm tra trước khi gửi lại" (giữ cả sau khi mở khoá).
  final bool uncertainNotice;

  TeacherEarningsState copyWith({
    TeacherLoadState<TeacherEarningsData>? load,
    bool? sending,
    bool? uncertain,
    bool? uncertainNotice,
  }) => TeacherEarningsState(
    load: load ?? this.load,
    sending: sending ?? this.sending,
    uncertain: uncertain ?? this.uncertain,
    uncertainNotice: uncertainNotice ?? this.uncertainNotice,
  );

  @override
  List<Object?> get props => [load, sending, uncertain, uncertainNotice];
}

/// Thu nhập: ví + giao dịch gần đây + yêu cầu rút đang mở; rút tiền, huỷ
/// yêu cầu, sửa tài khoản nhận.
class TeacherEarningsCubit extends Cubit<TeacherEarningsState> {
  TeacherEarningsCubit({required TeacherAccountRepository account})
    : _repo = account,
      super(const TeacherEarningsState());

  final TeacherAccountRepository _repo;
  int _seq = 0;

  Future<void> load() => _fetch(keepData: false);

  /// Tải lại, giữ dữ liệu đang hiện.
  Future<void> refresh() => _fetch(keepData: true);

  Future<void> _fetch({required bool keepData}) async {
    if (isClosed) return;
    final seq = ++_seq;
    emit(state.copyWith(load: state.load.loading(keepData: keepData)));
    final result = await _repo.earnings();
    if (isClosed || seq != _seq) return;
    final data = result.valueOrNull;
    // Sau timeout/5xx: tải lại thành công mà không có yêu cầu mở → cho rút
    // lại (BE chỉ cho 1 yêu cầu mở nên gửi lại không tạo trùng)
    final unlock =
        state.uncertain &&
        data != null &&
        data.wallet['has_open_withdrawal'] != true;
    emit(
      state.copyWith(
        load: state.load.loaded(result),
        uncertain: unlock ? false : null,
      ),
    );
  }

  /// Gửi yêu cầu rút; đang gửi/không rõ kết quả thì bỏ qua (null).
  /// Lỗi không rõ kết quả → khoá rút + bật cảnh báo. Luôn tải lại sau đó.
  Future<ApiResult<void>?> withdraw(TeacherWithdrawalInput input) async {
    if (isClosed || state.sending || state.uncertain) return null;
    emit(state.copyWith(sending: true, uncertainNotice: false));
    final result = await _repo.requestWithdrawal(input);
    if (isClosed) return result;
    final failure = result.errorOrNull;
    final uncertain = failure != null && teacherWithdrawalUncertain(failure);
    emit(
      state.copyWith(
        sending: false,
        uncertain: uncertain ? true : null,
        uncertainNotice: uncertain ? true : null,
      ),
    );
    unawaited(refresh());

    return result;
  }

  Future<ApiResult<void>> cancelWithdrawal(String id) =>
      _repo.cancelWithdrawal(id);

  Future<ApiResult<void>> updateBankInfo({
    required String bankName,
    required String accountNumber,
    required String accountName,
  }) => _repo.updateBankInfo(
    bankName: bankName,
    accountNumber: accountNumber,
    accountName: accountName,
  );
}
