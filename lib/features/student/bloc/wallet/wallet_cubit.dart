import 'dart:math';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/wallet/wallet_models.dart';
import 'package:study/features/student/data/wallet/wallet_repository.dart';

enum WalletMode { coins, vouchers }

@immutable
class WalletState extends Equatable {
  const WalletState({
    this.loading = false,
    this.loadingMore = false,
    this.redeeming = false,
    this.balance,
    this.transactions = const [],
    this.rewards = const [],
    this.vouchers = const [],
    this.hasMore = false,
    this.failure,
    this.receipt = 0,
  });
  final bool loading;
  final bool loadingMore;
  final bool redeeming;
  final int? balance;
  final List<CoinTransaction> transactions;
  final List<CoinReward> rewards;
  final List<MyVoucher> vouchers;
  final bool hasMore;
  final Failure? failure;
  final int receipt;
  WalletState copyWith({
    bool? loading,
    bool? loadingMore,
    bool? redeeming,
    int? balance,
    List<CoinTransaction>? transactions,
    List<CoinReward>? rewards,
    List<MyVoucher>? vouchers,
    bool? hasMore,
    Failure? failure,
    bool clearFailure = false,
    int? receipt,
  }) => WalletState(
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    redeeming: redeeming ?? this.redeeming,
    balance: balance ?? this.balance,
    transactions: List.unmodifiable(transactions ?? this.transactions),
    rewards: List.unmodifiable(rewards ?? this.rewards),
    vouchers: List.unmodifiable(vouchers ?? this.vouchers),
    hasMore: hasMore ?? this.hasMore,
    failure: clearFailure ? null : failure ?? this.failure,
    receipt: receipt ?? this.receipt,
  );
  @override
  List<Object?> get props => [
    loading,
    loadingMore,
    redeeming,
    balance,
    transactions,
    rewards,
    vouchers,
    hasMore,
    failure,
    receipt,
  ];
  @override
  String toString() => 'WalletState(loading: $loading, redeeming: $redeeming)';
}

class WalletCubit extends Cubit<WalletState> {
  WalletCubit(this._repository, this._mode) : super(const WalletState());
  final WalletRepository _repository;
  final WalletMode _mode;
  int _request = 0;
  int _page = 0;
  int _offset = 0;
  final Map<String, String> _keys = {};

  Future<void> load() async {
    if (isClosed || state.redeeming) return;
    final token = ++_request;
    _page = 0;
    _offset = 0;
    emit(
      state.copyWith(
        loading: true,
        loadingMore: false,
        hasMore: false,
        clearFailure: true,
      ),
    );
    if (_mode == WalletMode.coins) {
      final balance = await _repository.balance();
      if (isClosed || token != _request) return;
      balance.when(
        success: (value) => emit(state.copyWith(balance: value)),
        failure: (error) => emit(state.copyWith(failure: error)),
      );
      final rewards = await _repository.rewards();
      if (isClosed || token != _request) return;
      rewards.when(
        success: (value) => emit(state.copyWith(rewards: value)),
        failure: (error) => emit(state.copyWith(failure: error)),
      );
    }
    await _fetchPage(token, reset: true);
    if (isClosed || token != _request) return;
    emit(state.copyWith(loading: false));
  }

  Future<void> loadMore() async {
    if (isClosed ||
        state.loading ||
        state.loadingMore ||
        state.redeeming ||
        !state.hasMore) {
      return;
    }
    emit(state.copyWith(loadingMore: true, clearFailure: true));
    await _fetchPage(_request, reset: false);
  }

  Future<void> _fetchPage(int token, {required bool reset}) async {
    if (_mode == WalletMode.coins) {
      final next = reset ? 1 : _page + 1;
      final result = await _repository.transactions(next);
      if (isClosed || token != _request) return;
      result.when(
        success: (page) {
          _page = next;
          final items = {
            for (final item in reset ? <CoinTransaction>[] : state.transactions)
              item.id: item,
            for (final item in page.items) item.id: item,
          };
          emit(
            state.copyWith(
              transactions: items.values.toList(),
              loadingMore: false,
              hasMore: next < 500 && next * page.size < page.total,
            ),
          );
        },
        failure: (error) =>
            emit(state.copyWith(failure: error, loadingMore: false)),
      );
    } else {
      final offset = reset ? 0 : _offset;
      final result = await _repository.vouchers(offset);
      if (isClosed || token != _request) return;
      result.when(
        success: (page) {
          _offset = offset + page.size;
          final items = {
            for (final item in reset ? <MyVoucher>[] : state.vouchers)
              item.id: item,
            for (final item in page.items) item.id: item,
          };
          emit(
            state.copyWith(
              vouchers: items.values.toList(),
              loadingMore: false,
              hasMore: _offset < page.total && _offset < 10000,
            ),
          );
        },
        failure: (error) =>
            emit(state.copyWith(failure: error, loadingMore: false)),
      );
    }
  }

  Future<void> redeem(CoinReward reward) async {
    if (isClosed ||
        _mode != WalletMode.coins ||
        state.loading ||
        state.loadingMore ||
        state.redeeming ||
        reward.stock == 0) {
      return;
    }
    final token = ++_request;
    // Idempotency key giữ lại khi mạng lỗi để retry không trừ xu hai lần.
    final key = _keys.putIfAbsent(reward.id, () {
      final random = Random.secure();
      return List.generate(
        24,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
    });
    emit(state.copyWith(redeeming: true, clearFailure: true));
    final result = await _repository.redeem(reward.id, key);
    if (isClosed || token != _request) return;
    if (result.isFailure) {
      final error = result.errorOrNull!;
      if (error is ServerFailure &&
          error.statusCode == 409 &&
          error.code != 'IDEMPOTENCY_IN_PROGRESS') {
        _keys.remove(reward.id);
      }
      emit(state.copyWith(redeeming: false, failure: error));
      // Lỗi nghiệp vụ (thiếu xu, hết hàng) → lấy lại số dư + tồn kho từ server
      if (error is ServerFailure && error.statusCode == 409) {
        await _refreshBalanceAndRewards(token);
      }
      return;
    }
    _keys.remove(reward.id);
    emit(
      state.copyWith(
        balance: result.valueOrNull!,
        receipt: state.receipt + 1,
        hasMore: false,
      ),
    );
    await _fetchPage(token, reset: true);
    if (isClosed || token != _request) return;
    final rewards = await _repository.rewards();
    if (isClosed || token != _request) return;
    rewards.when(
      success: (items) => emit(state.copyWith(rewards: items)),
      failure: (error) => emit(state.copyWith(failure: error)),
    );
    emit(state.copyWith(redeeming: false));
  }

  Future<void> _refreshBalanceAndRewards(int token) async {
    final balance = await _repository.balance();
    if (isClosed || token != _request) return;
    final rewards = await _repository.rewards();
    if (isClosed || token != _request) return;
    emit(
      state.copyWith(
        balance: balance.valueOrNull ?? state.balance,
        rewards: rewards.valueOrNull ?? state.rewards,
      ),
    );
  }
}
