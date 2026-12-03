import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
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

enum CoinGiftStatus { editing, sending, done }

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
  });

  final CoinGiftStatus status;
  final int? balance;
  final Failure? balanceFailure;
  final CoinGiftReceiver? receiver;
  final int? amount;
  final String message;
  final Failure? failure;
  final int? newBalance;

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
  ];
}

class CoinGiftCubit extends Cubit<CoinGiftState> {
  CoinGiftCubit(this._repository, {CoinGiftReceiver? receiver})
    : super(CoinGiftState(receiver: receiver, amount: 100));

  final StudentPaymentRepository _repository;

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
    emit(state.copyWith(status: CoinGiftStatus.sending, failure: () => null));
    final result = await _repository.sendCoinGift(
      receiverId: state.receiver!.id,
      amount: state.amount!,
      message: state.message,
    );
    if (isClosed) return;
    result.when(
      success: (balance) => emit(
        state.copyWith(
          status: CoinGiftStatus.done,
          newBalance: () => balance,
          balance: () => balance,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(status: CoinGiftStatus.editing, failure: () => f),
      ),
    );
  }
}
