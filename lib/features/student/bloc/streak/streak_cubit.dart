import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
// Meta theo convention Bloc hiện có, không thêm dependency.
// ignore: depend_on_referenced_packages
import 'package:meta/meta.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/streak/streak_repository.dart';
import 'package:study/features/student/data/wallet/wallet_repository.dart';

enum StreakStatus { initial, loading, success, failure }

@immutable
class StreakState extends Equatable {
  const StreakState({
    this.status = StreakStatus.initial,
    this.info,
    this.balance,
    this.purchasing = false,
    this.failure,
    this.purchaseFailure,
    this.receipt = 0,
  });

  final StreakStatus status;
  final StreakInfo? info;

  /// null = chưa lấy được số dư; vẫn cho mua, backend tự chặn thiếu xu.
  final int? balance;
  final bool purchasing;
  final Failure? failure;
  final Failure? purchaseFailure;

  /// Tăng sau mỗi lần mua thành công để UI hiện toast.
  final int receipt;

  bool get notEnoughCoins {
    final price = info?.freezePrice;
    return price != null && balance != null && balance! < price;
  }

  bool get canPurchase =>
      status == StreakStatus.success &&
      info != null &&
      !purchasing &&
      !notEnoughCoins;

  StreakState copyWith({
    StreakStatus? status,
    StreakInfo? info,
    int? balance,
    bool? purchasing,
    Failure? failure,
    Failure? purchaseFailure,
    bool clearPurchaseFailure = false,
    int? receipt,
  }) => StreakState(
    status: status ?? this.status,
    info: info ?? this.info,
    balance: balance ?? this.balance,
    purchasing: purchasing ?? this.purchasing,
    failure: failure,
    purchaseFailure: clearPurchaseFailure
        ? null
        : purchaseFailure ?? this.purchaseFailure,
    receipt: receipt ?? this.receipt,
  );

  @override
  List<Object?> get props => [
    status,
    info,
    balance,
    purchasing,
    failure,
    purchaseFailure,
    receipt,
  ];

  @override
  String toString() => 'StreakState($status, purchasing: $purchasing)';
}

class StreakCubit extends Cubit<StreakState> {
  StreakCubit(this._streaks, this._wallet) : super(const StreakState());

  final StreakRepository _streaks;
  final WalletRepository _wallet;
  int _request = 0;

  /// Key giữ lại khi lỗi mạng để retry không trừ xu hai lần.
  String? _key;

  Future<void> load() async {
    if (isClosed || state.purchasing) return;
    final token = ++_request;
    emit(state.copyWith(status: StreakStatus.loading));
    final streakCall = _streaks.mine();
    final balanceCall = _wallet.balance();
    final streak = await streakCall;
    final balance = await balanceCall;
    if (isClosed || token != _request) return;
    final info = streak.valueOrNull;
    if (info == null) {
      emit(
        StreakState(status: StreakStatus.failure, failure: streak.errorOrNull),
      );
      return;
    }
    emit(
      StreakState(
        status: StreakStatus.success,
        info: info,
        balance: balance.valueOrNull,
        receipt: state.receipt,
      ),
    );
  }

  Future<void> purchaseFreeze() async {
    if (isClosed || !state.canPurchase) return;
    final token = ++_request;
    final key = _key ??= _newKey();
    emit(state.copyWith(purchasing: true, clearPurchaseFailure: true));
    final result = await _streaks.purchaseFreeze(key);
    if (isClosed || token != _request) return;
    if (result.valueOrNull case final receipt?) {
      _key = null;
      emit(
        state.copyWith(
          purchasing: false,
          info: state.info!.withFreezeCount(receipt.freezeCount),
          balance: receipt.coinBalance,
          receipt: state.receipt + 1,
        ),
      );
      return;
    }
    final error = result.errorOrNull!;
    // 409 nghiệp vụ (thiếu xu) không có tác dụng → bỏ key, lấy lại số dư
    final businessConflict =
        error is ServerFailure &&
        error.statusCode == 409 &&
        error.code != 'IDEMPOTENCY_IN_PROGRESS';
    if (businessConflict) _key = null;
    emit(state.copyWith(purchasing: false, purchaseFailure: error));
    if (!businessConflict) return;
    final balance = await _wallet.balance();
    if (isClosed || token != _request) return;
    if (balance.valueOrNull case final value?) {
      emit(state.copyWith(balance: value));
    }
  }

  static String _newKey() {
    final random = Random.secure();
    return List.generate(
      24,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
