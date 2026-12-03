import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';

/// Người nhận xu (bạn bè)
@immutable
class CoinGiftReceiver extends Equatable {
  const CoinGiftReceiver({required this.id, required this.name, this.userName});

  final String id;
  final String name;
  final String? userName;

  @override
  List<Object?> get props => [id, name, userName];
}

/// verifying: gửi bị lỗi mạng → đang đối chiếu số dư + ledger;
/// verifyFailed: đối chiếu lỗi → khoá gửi tới khi tải lại được
enum CoinGiftStatus { editing, sending, verifying, verifyFailed, done }

@immutable
class CoinGiftState extends Equatable {
  const CoinGiftState({
    this.status = CoinGiftStatus.editing,
    this.balance,
    this.balanceFailure,
    this.receiver,
    this.amount,
    this.message = '',
    this.failure,
    this.newBalance,
    this.uncertain = false,
  });

  final CoinGiftStatus status;
  final int? balance;
  final Failure? balanceFailure;
  final CoinGiftReceiver? receiver;
  final int? amount;
  final String message;
  final Failure? failure;
  final int? newBalance;

  /// Lượt gửi trước không chắc đã thành công → hiện cảnh báo
  final bool uncertain;

  bool get insufficient =>
      amount != null && balance != null && amount! > balance!;

  bool get canSubmit =>
      status == CoinGiftStatus.editing &&
      receiver != null &&
      balance != null &&
      (amount ?? 0) > 0 &&
      !insufficient;

  CoinGiftState copyWith({
    CoinGiftStatus? status,
    int? Function()? balance,
    Failure? Function()? balanceFailure,
    CoinGiftReceiver? Function()? receiver,
    int? Function()? amount,
    String? message,
    Failure? Function()? failure,
    int? Function()? newBalance,
    bool? uncertain,
  }) => CoinGiftState(
    status: status ?? this.status,
    balance: balance == null ? this.balance : balance(),
    balanceFailure: balanceFailure == null
        ? this.balanceFailure
        : balanceFailure(),
    receiver: receiver == null ? this.receiver : receiver(),
    amount: amount == null ? this.amount : amount(),
    message: message ?? this.message,
    failure: failure == null ? this.failure : failure(),
    newBalance: newBalance == null ? this.newBalance : newBalance(),
    uncertain: uncertain ?? this.uncertain,
  );

  @override
  List<Object?> get props => [
    status,
    balance,
    balanceFailure,
    receiver,
    amount,
    message,
    failure,
    newBalance,
    uncertain,
  ];
}

class CoinGiftCubit extends Cubit<CoinGiftState> {
  CoinGiftCubit(
    this._repository, {
    CoinGiftReceiver? receiver,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(CoinGiftState(receiver: receiver, amount: 100));

  final StudentPaymentRepository _repository;
  final DateTime Function() _clock;

  // Lượt gửi cần đối chiếu (người nhận, số xu, mốc gửi)
  ({String receiverId, int amount, DateTime since})? _pending;

  Future<void> started() async {
    emit(state.copyWith(balanceFailure: () => null));
    final result = await _repository.coinBalance();
    if (isClosed) return;
    result.when(
      success: (b) => emit(state.copyWith(balance: () => b)),
      failure: (f) => emit(state.copyWith(balanceFailure: () => f)),
    );
  }

  void receiverChanged(CoinGiftReceiver receiver) {
    if (state.status != CoinGiftStatus.editing) return;
    emit(state.copyWith(receiver: () => receiver, failure: () => null));
  }

  void amountChanged(int? amount) {
    if (state.status != CoinGiftStatus.editing) return;
    emit(state.copyWith(amount: () => amount, failure: () => null));
  }

  void messageChanged(String message) {
    if (state.status != CoinGiftStatus.editing) return;
    emit(state.copyWith(message: message));
  }

  /// POST /coins/gift sau khi user xác nhận
  Future<void> submitted() async {
    // Prevent duplicate request + chặn khi không đủ xu
    if (!state.canSubmit) return;
    final receiverId = state.receiver!.id;
    final amount = state.amount!;
    final sentAt = _clock();
    emit(state.copyWith(status: CoinGiftStatus.sending, failure: () => null));
    final result = await _repository.sendCoinGift(
      receiverId: receiverId,
      amount: amount,
      message: state.message,
    );
    if (isClosed) return;
    switch (result) {
      case Success(value: final balance):
        _pending = null;
        emit(
          state.copyWith(
            status: CoinGiftStatus.done,
            newBalance: () => balance,
            balance: () => balance,
            uncertain: false,
          ),
        );
      case FailureResult(error: final f) when _uncertain(f):
        // Có thể server đã trừ xu → đối chiếu trước khi cho gửi lại
        _pending = (
          receiverId: receiverId,
          amount: amount,
          // Lùi 2 phút bù lệch giờ máy / server
          since: sentAt.subtract(const Duration(minutes: 2)).toUtc(),
        );
        await _verify();
      case FailureResult(error: final f):
        emit(state.copyWith(status: CoinGiftStatus.editing, failure: () => f));
    }
  }

  /// Thử đối chiếu lại khi lần trước lỗi
  Future<void> verifyRetried() async {
    if (state.status != CoinGiftStatus.verifyFailed) return;
    await _verify();
  }

  static bool _uncertain(Failure f) => switch (f) {
    NetworkFailure() || UnknownFailure() => true,
    ServerFailure(:final statusCode) => statusCode == null || statusCode >= 500,
    _ => false,
  };

  Future<void> _verify() async {
    final pending = _pending;
    if (pending == null) return;
    emit(state.copyWith(status: CoinGiftStatus.verifying, uncertain: true));
    final (balance, sent) = await (
      _repository.coinBalance(),
      _repository.hasRecentGift(
        receiverId: pending.receiverId,
        amount: pending.amount,
        since: pending.since,
      ),
    ).wait;
    if (isClosed) return;
    final b = balance.valueOrNull;
    final found = sent.valueOrNull;
    if (b == null || found == null) {
      emit(state.copyWith(status: CoinGiftStatus.verifyFailed));
      return;
    }
    if (found) {
      _pending = null;
      emit(
        state.copyWith(
          status: CoinGiftStatus.done,
          balance: () => b,
          newBalance: () => b,
          uncertain: false,
        ),
      );
      return;
    }
    // Chưa thấy trong ledger → mở khoá, vẫn giữ cảnh báo
    _pending = null;
    emit(state.copyWith(status: CoinGiftStatus.editing, balance: () => b));
  }
}
