import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/payment/parent_order_history_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

class _Repo extends Mock implements ParentPaymentRepository {}

ParentChildOrder _order(String id, int day) => ParentChildOrder(
  id: id,
  orderNumber: id,
  childId: 'an',
  status: ParentOrderStatus.completed,
  paymentState: ParentPaymentState.success,
  totalAmount: 100,
  createdAt: DateTime(2026, 11, day),
);

void main() {
  group('ParentOrderHistoryCubit', () {
    late _Repo repo;
    final an = FamilyScopeChild.sample(id: 'an', name: 'An');

    setUp(() => repo = _Repo());

    void stubPage(
      int page,
      ApiResult<ParentOrderPage> result, {
      ParentOrderStatus? status,
    }) => when(
      () => repo.getChildOrders(
        'an',
        childName: any(named: 'childName'),
        status: status,
        page: page,
        limit: 2,
      ),
    ).thenAnswer((_) async => result);

    test('should load next page with Xem thêm and stop at last page', () async {
      stubPage(
        1,
        Result.success(
          ParentOrderPage(
            orders: [_order('a', 9), _order('b', 8)],
            totalPages: 2,
          ),
        ),
      );
      stubPage(
        2,
        Result.success(
          ParentOrderPage(orders: [_order('c', 1)], page: 2, totalPages: 2),
        ),
      );
      final cubit = ParentOrderHistoryCubit(repo, [an], pageSize: 2);

      await cubit.started();
      expect(cubit.state.hasMore, isTrue);
      await cubit.moreRequested();

      expect(cubit.state.orders.map((o) => o.id), ['a', 'b', 'c']);
      expect(cubit.state.hasMore, isFalse);
      await cubit.close();
    });

    test('should send status filter to server and reset list', () async {
      stubPage(1, Result.success(ParentOrderPage(orders: [_order('a', 9)])));
      stubPage(
        1,
        const Result.success(ParentOrderPage(orders: [])),
        status: ParentOrderStatus.refunded,
      );
      final cubit = ParentOrderHistoryCubit(repo, [an], pageSize: 2);
      await cubit.started();

      await cubit.filterChanged(ParentOrderStatus.refunded);

      expect(cubit.state.filter, ParentOrderStatus.refunded);
      expect(cubit.state.orders, isEmpty);
      verify(
        () => repo.getChildOrders(
          'an',
          childName: any(named: 'childName'),
          status: ParentOrderStatus.refunded,
          page: 1,
          limit: 2,
        ),
      ).called(1);
      await cubit.close();
    });

    test(
      'should keep loaded orders and allow retry when next page fails',
      () async {
        stubPage(
          1,
          Result.success(
            ParentOrderPage(orders: [_order('a', 9)], totalPages: 2),
          ),
        );
        stubPage(2, const Result.failure(NetworkFailure()));
        final cubit = ParentOrderHistoryCubit(repo, [an], pageSize: 2);
        await cubit.started();

        await cubit.moreRequested();

        expect(cubit.state.status, ParentOrderHistoryStatus.success);
        expect(cubit.state.orders.map((o) => o.id), ['a']);
        expect(cubit.state.failure, isA<NetworkFailure>());
        expect(cubit.state.nextPages, {'an': 2});
        await cubit.close();
      },
    );
  });
}
