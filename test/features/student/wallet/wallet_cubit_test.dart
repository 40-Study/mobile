import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/wallet/wallet_cubit.dart';
import 'package:study/features/student/data/wallet/wallet_models.dart';
import 'package:study/features/student/data/wallet/wallet_repository.dart';

class MockWalletRepository extends Mock implements WalletRepository {}

void main() {
  group('WalletCubit', () {
    late MockWalletRepository repository;
    late WalletCubit cubit;
    const reward = CoinReward('r1', 'Gift', 50, null);
    setUp(() {
      repository = MockWalletRepository();
      when(
        () => repository.balance(),
      ).thenAnswer((_) async => const Result.success(100));
      when(
        () => repository.rewards(),
      ).thenAnswer((_) async => const Result.success([reward]));
      when(() => repository.transactions(any())).thenAnswer(
        (_) async => Result.success(WalletPage<CoinTransaction>([], 0, 20)),
      );
      when(() => repository.vouchers(any())).thenAnswer(
        (_) async => Result.success(WalletPage<MyVoucher>([], 0, 20)),
      );
      cubit = WalletCubit(repository, WalletMode.coins);
    });
    tearDown(() => cubit.close());
    blocTest<WalletCubit, WalletState>(
      'should emit loading and loaded voucher empty state',
      build: () => WalletCubit(repository, WalletMode.vouchers),
      act: (c) => c.load(),
      expect: () => [
        isA<WalletState>().having((s) => s.loading, 'loading', true),
        isA<WalletState>().having((s) => s.loading, 'loading', false),
      ],
    );
    test('should use server pagination and deduplicate transactions', () async {
      final tx = CoinTransaction('t1', 3, DateTime.utc(2026), null);
      when(
        () => repository.transactions(1),
      ).thenAnswer((_) async => Result.success(WalletPage([tx], 21, 20)));
      when(
        () => repository.transactions(2),
      ).thenAnswer((_) async => Result.success(WalletPage([tx], 21, 20)));
      await cubit.load();
      expect(cubit.state.hasMore, true);
      await cubit.loadMore();
      expect(cubit.state.transactions, [tx]);
      expect(cubit.state.hasMore, false);
      await cubit.loadMore();
      verify(() => repository.transactions(2)).called(1);
    });
    test('should ignore old load responses', () async {
      final first = Completer<ApiResult<int>>();
      var calls = 0;
      when(() => repository.balance()).thenAnswer(
        (_) async => ++calls == 1 ? first.future : const Result.success(9),
      );
      final pending = cubit.load();
      await cubit.load();
      first.complete(const Result.success(1000));
      await pending;
      expect(cubit.state.balance, 9);
    });
    test(
      'should block duplicate redemptions and keep server balance',
      () async {
        await cubit.load();
        final response = Completer<ApiResult<int>>();
        when(
          () => repository.redeem(any(), any()),
        ).thenAnswer((_) => response.future);
        final pending = cubit.redeem(reward);
        await cubit.redeem(reward);
        await cubit.load();
        response.complete(const Result.success(37));
        await pending;
        verify(() => repository.redeem('r1', any())).called(1);
        expect(cubit.state.balance, 37);
        expect(cubit.state.receipt, 1);
        expect(cubit.state.redeeming, false);
      },
    );
    test(
      'should retain idempotency key after ambiguous network failure',
      () async {
        await cubit.load();
        final keys = <String>[];
        when(() => repository.redeem(any(), any())).thenAnswer((
          invocation,
        ) async {
          keys.add(invocation.positionalArguments[1] as String);
          return const Result.failure(NetworkFailure());
        });
        await cubit.redeem(reward);
        await cubit.redeem(reward);
        expect(keys.length, 2);
        expect(keys[0], keys[1]);
        expect(cubit.state.balance, 100);
        expect(cubit.state.receipt, 0);
      },
    );
    test('should preserve typed insufficient coins failure', () async {
      await cubit.load();
      when(() => repository.redeem(any(), any())).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(code: 'INSUFFICIENT_COINS', statusCode: 409),
        ),
      );
      await cubit.redeem(reward);
      expect(cubit.state.failure!.code, 'INSUFFICIENT_COINS');
      expect(cubit.state.balance, 100);
    });
    test(
      'should refresh balance and stock after a 409 redeem failure',
      () async {
        await cubit.load();
        when(() => repository.redeem(any(), any())).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(code: 'OUT_OF_STOCK', statusCode: 409),
          ),
        );
        // Server đã đổi: số dư giảm, quà hết hàng
        when(
          () => repository.balance(),
        ).thenAnswer((_) async => const Result.success(30));
        when(() => repository.rewards()).thenAnswer(
          (_) async => const Result.success([CoinReward('r1', 'Gift', 50, 0)]),
        );

        await cubit.redeem(reward);

        expect(cubit.state.failure!.code, 'OUT_OF_STOCK');
        expect(cubit.state.balance, 30);
        expect(cubit.state.rewards.single.stock, 0);
      },
    );

    test('should reuse key while prior server mutation is pending', () async {
      await cubit.load();
      final keys = <String>[];
      when(() => repository.redeem(any(), any())).thenAnswer((call) async {
        keys.add(call.positionalArguments[1] as String);
        return const Result.failure(
          ServerFailure(code: 'IDEMPOTENCY_IN_PROGRESS', statusCode: 409),
        );
      });
      await cubit.redeem(reward);
      await cubit.redeem(reward);
      expect(keys.length, 2);
      expect(keys[0], keys[1]);
      expect(cubit.state.receipt, 0);
    });
    test(
      'should block duplicate pagination and advance voucher offset',
      () async {
        final vouchers = WalletCubit(repository, WalletMode.vouchers);
        addTearDown(vouchers.close);
        when(() => repository.vouchers(0)).thenAnswer(
          (_) async => Result.success(WalletPage<MyVoucher>([], 41, 20)),
        );
        final second = Completer<ApiResult<WalletPage<MyVoucher>>>();
        when(() => repository.vouchers(20)).thenAnswer((_) => second.future);
        await vouchers.load();
        final pending = vouchers.loadMore();
        await vouchers.loadMore();
        second.complete(Result.success(WalletPage<MyVoucher>([], 41, 20)));
        await pending;
        verify(() => repository.vouchers(20)).called(1);
        expect(vouchers.state.hasMore, true);
        await vouchers.loadMore();
        verify(() => repository.vouchers(40)).called(1);
      },
    );
    test('should drop a page returned after refresh', () async {
      final vouchers = WalletCubit(repository, WalletMode.vouchers);
      addTearDown(vouchers.close);
      when(() => repository.vouchers(0)).thenAnswer(
        (_) async => Result.success(WalletPage<MyVoucher>([], 21, 20)),
      );
      final oldPage = Completer<ApiResult<WalletPage<MyVoucher>>>();
      when(() => repository.vouchers(20)).thenAnswer((_) => oldPage.future);
      await vouchers.load();
      final pending = vouchers.loadMore();
      when(() => repository.vouchers(0)).thenAnswer(
        (_) async => Result.success(WalletPage<MyVoucher>([], 0, 20)),
      );
      await vouchers.load();
      oldPage.complete(Result.success(WalletPage<MyVoucher>([], 100, 20)));
      await pending;
      expect(vouchers.state.hasMore, false);
      expect(vouchers.state.loadingMore, false);
    });
    test('should stop emitting after close', () async {
      final pending = Completer<ApiResult<int>>();
      when(() => repository.balance()).thenAnswer((_) => pending.future);
      final load = cubit.load();
      await cubit.close();
      pending.complete(const Result.success(100));
      await load;
    });
  });
}
