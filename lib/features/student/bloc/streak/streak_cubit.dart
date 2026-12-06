import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
// Meta theo convention Bloc hiện có, không thêm dependency.
// ignore: depend_on_referenced_packages
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/streak/streak_repository.dart';
import 'package:study/features/student/data/wallet/wallet_repository.dart';

enum StreakStatus { initial, loading, success, failure }

@immutable
class StreakState extends Equatable {
  const StreakState({
    this.status = StreakStatus.initial,
    this.info,
    this.learning,
    this.balance,
    this.purchasing = false,
    this.failure,
    this.purchaseFailure,
    this.receipt = 0,
  });

  final StreakStatus status;
  final StreakInfo? info;

  /// null = không lấy được (vai trò khác học viên, lỗi) → ẩn phần học tập.
  final LearningStreak? learning;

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
    LearningStreak? learning,
    int? balance,
    bool? purchasing,
    Failure? failure,
    Failure? purchaseFailure,
    bool clearPurchaseFailure = false,
    int? receipt,
  }) => StreakState(
    status: status ?? this.status,
    info: info ?? this.info,
    learning: learning ?? this.learning,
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
    learning,
    balance,
    purchasing,
    failure,
    purchaseFailure,
    receipt,
  ];

  @override
  String toString() => 'StreakState($status, purchasing: $purchasing)';
}

/// Idempotency-Key của lượt mua chưa rõ kết quả, sống ngoài vòng đời sheet
/// để đóng/mở lại sheet rồi mua lại không trừ xu hai lần.
class StreakPurchaseKeyStore {
  String? pending;

  static final shared = StreakPurchaseKeyStore();
}

class StreakCubit extends Cubit<StreakState> {
  StreakCubit(this._streaks, this._wallet, {StreakPurchaseKeyStore? keys})
    : _keys = keys ?? StreakPurchaseKeyStore.shared,
      super(const StreakState());

  final StreakRepository _streaks;
  final WalletRepository _wallet;
  final StreakPurchaseKeyStore _keys;
  int _request = 0;

  Future<void> load() async {
    if (isClosed || state.purchasing) return;
    final token = ++_request;
    emit(state.copyWith(status: StreakStatus.loading));
    final streakCall = _streaks.mine();
    final balanceCall = _wallet.balance();
    final learningCall = _streaks.learning();
    final streak = await streakCall;
    final balance = await balanceCall;
    final learning = await learningCall;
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
        learning: learning.valueOrNull,
        balance: balance.valueOrNull,
        receipt: state.receipt,
      ),
    );
  }

  Future<void> purchaseFreeze() async {
    if (isClosed || !state.canPurchase) return;
    final token = ++_request;
    final key = _keys.pending ??= _newKey();
    emit(state.copyWith(purchasing: true, clearPurchaseFailure: true));
    final result = await _streaks.purchaseFreeze(key);
    final error = result.errorOrNull;
    // Cập nhật key trước check isClosed: sheet đóng giữa chừng vẫn phải nhớ
    if (error == null || _isDefinite(error)) _keys.pending = null;
    if (isClosed || token != _request) return;
    if (result.valueOrNull case final receipt?) {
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
    emit(state.copyWith(purchasing: false, purchaseFailure: error));
    await _refresh(token);
  }

  /// Lỗi chắc chắn chưa trừ xu (4xx nghiệp vụ) → bỏ key; còn lại giữ để retry.
  static bool _isDefinite(Failure error) {
    if (error is UnauthorizedFailure) return true;
    if (error is! ServerFailure) return false;
    final status = error.statusCode ?? 0;
    return status >= 400 &&
        status < 500 &&
        error.code != 'IDEMPOTENCY_IN_PROGRESS';
  }

  // Lấy lại streak + số dư sau lỗi để nút mua phản ánh dữ liệu thật
  Future<void> _refresh(int token) async {
    final streakCall = _streaks.mine();
    final balanceCall = _wallet.balance();
    final streak = await streakCall;
    final balance = await balanceCall;
    if (isClosed || token != _request) return;
    emit(
      state.copyWith(info: streak.valueOrNull, balance: balance.valueOrNull),
    );
  }

  static String _newKey() {
    final random = Random.secure();
    return List.generate(
      24,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
