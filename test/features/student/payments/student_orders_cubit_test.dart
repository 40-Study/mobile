import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/presentation/commerce/orders/cubit/student_order_detail_cubit.dart';
import 'package:study/features/student/presentation/commerce/orders/cubit/student_orders_cubit.dart';
import 'package:study/features/student/presentation/wallet/coins/cubit/coin_gift_cubit.dart';

import '../../../support/student_payment_fake.dart';

StudentOrder _order(String id, StudentOrderStatus status, int day) =>
    StudentOrder(
      id: id,
      orderNumber: id,
      status: status,
      subtotal: 1,
      discountAmount: 0,
      taxAmount: 0,
      totalAmount: 1,
      items: const [],
      createdAt: DateTime(2026, 12, day),
    );

ApiResult<StudentOrderPage> _page(List<StudentOrder> orders, {int total = 1}) =>
    Result.success(
      StudentOrderPage(orders: orders, page: 1, totalPages: total),
    );

void main() {
  group('StudentOrdersCubit', () {
    test(
      'all filter should pin awaiting orders first and not duplicate them',
      () async {
        final repo = FakeStudentPaymentRepository()
          ..pages = {
            'pending': _page([_order('p', StudentOrderStatus.pending, 1)]),
            'processing': _page([
              _order('q', StudentOrderStatus.processing, 2),
            ]),
            null: _page([
              _order('q', StudentOrderStatus.processing, 2),
              _order('c', StudentOrderStatus.completed, 3),
            ], total: 2),
          };
        final cubit = StudentOrdersCubit(repo);
        await cubit.load();
        expect(cubit.state.pinned.map((o) => o.id), ['q', 'p']);
        expect(cubit.state.orders.map((o) => o.id), ['c']);
        expect(cubit.state.hasMore, isTrue);
        await cubit.close();
      },
    );

    test(
      'cancelled filter should merge cancelled, expired and failed',
      () async {
        final repo = FakeStudentPaymentRepository()
          ..pages = {
            'cancelled': _page([_order('a', StudentOrderStatus.cancelled, 1)]),
            'expired': _page([_order('b', StudentOrderStatus.expired, 3)]),
            'failed': _page([_order('c', StudentOrderStatus.failed, 2)]),
          };
        final cubit = StudentOrdersCubit(repo);
        await cubit.filterChanged(StudentOrdersFilter.cancelled);
        expect(cubit.state.orders.map((o) => o.id), ['b', 'c', 'a']);
        expect(cubit.state.hasMore, isFalse);
        await cubit.close();
      },
    );

    test('should emit failure when any request fails', () async {
      final repo = FakeStudentPaymentRepository()
        ..pages = {'processing': const Result.failure(NetworkFailure())};
      final cubit = StudentOrdersCubit(repo);
      await cubit.load();
      expect(cubit.state.status, StudentOrdersStatus.failure);
      await cubit.close();
    });
  });

  group('StudentOrderDetailCubit', () {
    test('cancel should call API once and reload order', () async {
      final repo = FakeStudentPaymentRepository();
      final cubit = StudentOrderDetailCubit(repo, 'order-1');
      await cubit.load();
      expect(cubit.state.canCancel, isTrue);
      await cubit.cancelRequested();
      expect(repo.calls.where((c) => c == 'cancel').length, 1);
      expect(repo.calls.where((c) => c == 'order').length, 2);
      expect(cubit.state.cancelledCount, 1);
      await cubit.close();
    });
  });

  group('CoinGiftCubit', () {
    test('should block submit when amount exceeds balance', () async {
      final repo = FakeStudentPaymentRepository();
      final cubit = CoinGiftCubit(
        repo,
        receiver: const CoinGiftReceiver(id: 'u2', name: 'Mai'),
      );
      await cubit.started();
      cubit.amountChanged(2000);
      expect(cubit.state.insufficient, isTrue);
      await cubit.submitted();
      expect(repo.calls, isEmpty);
      cubit.amountChanged(100);
      await cubit.submitted();
      expect(repo.calls, ['gift:u2:100']);
      expect(cubit.state.status, CoinGiftStatus.done);
      expect(cubit.state.newBalance, 1150);
      await cubit.close();
    });
  });

  group('CoinGiftCubit uncertain send', () {
    Future<CoinGiftCubit> ready(FakeStudentPaymentRepository repo) async {
      final cubit = CoinGiftCubit(
        repo,
        receiver: const CoinGiftReceiver(id: 'u2', name: 'Mai'),
      );
      await cubit.started();
      return cubit;
    }

    test(
      'timeout then ledger has gift should finish without resending',
      () async {
        final repo = FakeStudentPaymentRepository()
          ..gift = const Result.failure(NetworkFailure.timeout())
          ..recentGift = const Result.success(true);
        final cubit = await ready(repo);
        repo.balance = const Result.success(1150);
        await cubit.submitted();
        expect(repo.calls, ['gift:u2:100', 'recentGift:u2:100']);
        expect(cubit.state.status, CoinGiftStatus.done);
        expect(cubit.state.newBalance, 1150);
        await cubit.close();
      },
    );

    test('timeout without ledger entry should unlock with warning', () async {
      final repo = FakeStudentPaymentRepository()
        ..gift = const Result.failure(NetworkFailure.timeout());
      final cubit = await ready(repo);
      await cubit.submitted();
      expect(cubit.state.status, CoinGiftStatus.editing);
      expect(cubit.state.uncertain, isTrue);
      expect(cubit.state.canSubmit, isTrue);
      await cubit.close();
    });

    test(
      'verify failure should keep submit locked until retry succeeds',
      () async {
        final repo = FakeStudentPaymentRepository()
          ..gift = const Result.failure(NetworkFailure())
          ..recentGift = const Result.failure(NetworkFailure());
        final cubit = await ready(repo);
        await cubit.submitted();
        expect(cubit.state.status, CoinGiftStatus.verifyFailed);
        expect(cubit.state.canSubmit, isFalse);
        await cubit.submitted();
        expect(repo.calls.where((c) => c.startsWith('gift')).length, 1);
        repo.recentGift = const Result.success(false);
        await cubit.verifyRetried();
        expect(cubit.state.status, CoinGiftStatus.editing);
        await cubit.close();
      },
    );

    test('400 failure should not trigger ledger check', () async {
      final repo = FakeStudentPaymentRepository()
        ..gift = const Result.failure(ServerFailure(statusCode: 400));
      final cubit = await ready(repo);
      await cubit.submitted();
      expect(repo.calls, ['gift:u2:100']);
      expect(cubit.state.status, CoinGiftStatus.editing);
      expect(cubit.state.uncertain, isFalse);
      await cubit.close();
    });
  });
}
