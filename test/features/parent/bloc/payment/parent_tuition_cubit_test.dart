import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/payment/parent_order_detail_cubit.dart';
import 'package:study/features/parent/bloc/payment/parent_tuition_cubit.dart';
import 'package:study/features/parent/bloc/payment/parent_tuition_state.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

class _Repo extends Mock implements ParentPaymentRepository {}

final _now = DateTime(2026, 12);

ParentChildOrder _order(
  String id,
  String childId, {
  ParentOrderStatus status = ParentOrderStatus.pending,
  ParentPaymentState state = ParentPaymentState.pending,
  double total = 100,
  int day = 1,
}) => ParentChildOrder(
  id: id,
  orderNumber: id,
  childId: childId,
  status: status,
  paymentState: state,
  totalAmount: total,
  createdAt: DateTime(2026, 11, day),
  expiresAt: _now.add(const Duration(days: 1)),
);

final _an = FamilyScopeChild.sample(id: 'an', name: 'An', className: '6A');
final _binh = FamilyScopeChild.sample(id: 'binh', name: 'Bình');

void main() {
  late _Repo repo;

  setUp(() {
    repo = _Repo();
    when(() => repo.isDemoMode).thenReturn(false);
  });

  void stubOrders(String childId, ApiResult<ParentOrderPage> result) => when(
    () => repo.getChildOrders(childId, childName: any(named: 'childName')),
  ).thenAnswer((_) async => result);

  group('ParentTuitionCubit', () {
    test('initial state should be initial', () {
      expect(
        ParentTuitionCubit(repo).state.status,
        ParentTuitionStatus.initial,
      );
    });

    blocTest<ParentTuitionCubit, ParentTuitionState>(
      'should merge orders of all children and compute summary',
      setUp: () {
        when(
          repo.getChildren,
        ).thenAnswer((_) async => Result.success([_an, _binh]));
        stubOrders(
          'an',
          Result.success(ParentOrderPage(orders: [_order('a1', 'an')])),
        );
        stubOrders(
          'binh',
          Result.success(
            ParentOrderPage(
              orders: [
                _order(
                  'b1',
                  'binh',
                  status: ParentOrderStatus.completed,
                  state: ParentPaymentState.success,
                  total: 300,
                  day: 5,
                ),
              ],
            ),
          ),
        );
      },
      build: () => ParentTuitionCubit(repo, clock: () => _now),
      act: (c) => c.started(),
      skip: 1,
      verify: (c) {
        final s = c.state;
        expect(s.status, ParentTuitionStatus.success);
        expect(s.selectedChildId, isNull);
        // Mới nhất trước
        expect(s.orders.map((o) => o.id), ['b1', 'a1']);
        expect(s.summary.paidAmount, 300);
        expect(s.summary.pendingAmount, 100);
      },
    );

    blocTest<ParentTuitionCubit, ParentTuitionState>(
      'should mark child denied on 403 permission and keep others',
      setUp: () {
        when(
          repo.getChildren,
        ).thenAnswer((_) async => Result.success([_an, _binh]));
        stubOrders(
          'an',
          const Result.failure(
            ServerFailure(
              statusCode: 403,
              code: kChildPaymentPermissionDeniedCode,
            ),
          ),
        );
        stubOrders(
          'binh',
          Result.success(ParentOrderPage(orders: [_order('b1', 'binh')])),
        );
      },
      build: () => ParentTuitionCubit(repo, clock: () => _now),
      act: (c) => c.started(),
      skip: 1,
      verify: (c) {
        expect(c.state.status, ParentTuitionStatus.success);
        expect(c.state.deniedChildIds, ['an']);
        expect(c.state.orders.map((o) => o.id), ['b1']);
      },
    );

    blocTest<ParentTuitionCubit, ParentTuitionState>(
      'should fail instead of showing partial totals on server error',
      setUp: () {
        when(
          repo.getChildren,
        ).thenAnswer((_) async => Result.success([_an, _binh]));
        stubOrders('an', const Result.failure(ServerFailure(statusCode: 500)));
        stubOrders(
          'binh',
          Result.success(ParentOrderPage(orders: [_order('b1', 'binh')])),
        );
      },
      build: () => ParentTuitionCubit(repo, clock: () => _now),
      act: (c) => c.started(),
      skip: 1,
      verify: (c) {
        expect(c.state.status, ParentTuitionStatus.failure);
        expect(c.state.failure, isA<ServerFailure>());
      },
    );

    blocTest<ParentTuitionCubit, ParentTuitionState>(
      'should auto-select the only child',
      setUp: () {
        when(repo.getChildren).thenAnswer((_) async => Result.success([_an]));
        stubOrders('an', const Result.success(ParentOrderPage(orders: [])));
      },
      build: () => ParentTuitionCubit(repo, clock: () => _now),
      act: (c) => c.started(),
      verify: (c) => expect(c.state.selectedChildId, 'an'),
    );

    test('should drop stale response when child switched quickly', () async {
      final slow = Completer<ApiResult<ParentOrderPage>>();
      when(
        repo.getChildren,
      ).thenAnswer((_) async => Result.success([_an, _binh]));
      stubOrders('binh', const Result.success(ParentOrderPage(orders: [])));
      when(
        () => repo.getChildOrders('an', childName: any(named: 'childName')),
      ).thenAnswer(
        (_) async => const Result.success(ParentOrderPage(orders: [])),
      );
      final cubit = ParentTuitionCubit(repo, clock: () => _now);
      await cubit.started();
      // Lần chọn "an" sau đó treo để giả response chậm
      when(
        () => repo.getChildOrders('an', childName: any(named: 'childName')),
      ).thenAnswer((_) => slow.future);

      final first = cubit.childSelected('an');
      await cubit.childSelected('binh');
      slow.complete(
        Result.success(ParentOrderPage(orders: [_order('a1', 'an')])),
      );
      await first;

      expect(cubit.state.selectedChildId, 'binh');
      expect(cubit.state.orders, isEmpty);
      await cubit.close();
    });
  });

  group('ParentOrderDetailCubit', () {
    blocTest<ParentOrderDetailCubit, ParentOrderDetailState>(
      'should apply paid payment-status to pending order',
      setUp: () {
        when(
          () => repo.getChildOrder(
            'an',
            'a1',
            childName: any(named: 'childName'),
          ),
        ).thenAnswer((_) async => Result.success(_order('a1', 'an')));
        when(() => repo.getPaymentStatus('an', 'a1')).thenAnswer(
          (_) async => const Result.success(
            ParentOrderPaymentStatus(
              status: ParentOrderStatus.completed,
              paymentState: ParentPaymentState.success,
            ),
          ),
        );
      },
      build: () => ParentOrderDetailCubit(repo, _order('a1', 'an')),
      act: (c) => c.started(),
      skip: 1,
      verify: (c) {
        expect(c.state.status, ParentOrderDetailStatus.success);
        expect(c.state.order.isPaid, isTrue);
        expect(c.state.order.status, ParentOrderStatus.completed);
      },
    );

    blocTest<ParentOrderDetailCubit, ParentOrderDetailState>(
      'should merge failed payment-status into order',
      setUp: () {
        when(
          () => repo.getChildOrder(
            'an',
            'a1',
            childName: any(named: 'childName'),
          ),
        ).thenAnswer((_) async => Result.success(_order('a1', 'an')));
        when(() => repo.getPaymentStatus('an', 'a1')).thenAnswer(
          (_) async => const Result.success(
            ParentOrderPaymentStatus(
              status: ParentOrderStatus.expired,
              paymentState: ParentPaymentState.failed,
            ),
          ),
        );
      },
      build: () => ParentOrderDetailCubit(repo, _order('a1', 'an')),
      act: (c) => c.started(),
      skip: 1,
      verify: (c) {
        expect(c.state.order.paymentState, ParentPaymentState.failed);
        expect(c.state.order.status, ParentOrderStatus.expired);
        expect(c.state.order.isPayable(_now), isFalse);
      },
    );

    blocTest<ParentOrderDetailCubit, ParentOrderDetailState>(
      'should keep initial order and store failure on error',
      setUp: () {
        when(
          () => repo.getChildOrder(
            'an',
            'a1',
            childName: any(named: 'childName'),
          ),
        ).thenAnswer(
          (_) async => const Result.failure(NetworkFailure.timeout()),
        );
      },
      build: () => ParentOrderDetailCubit(repo, _order('a1', 'an')),
      act: (c) => c.started(),
      skip: 1,
      verify: (c) {
        expect(c.state.status, ParentOrderDetailStatus.failure);
        expect(c.state.order.id, 'a1');
        verifyNever(() => repo.getPaymentStatus(any(), any()));
      },
    );

    blocTest<ParentOrderDetailCubit, ParentOrderDetailState>(
      'should not query payment-status for paid order',
      setUp: () {
        when(
          () => repo.getChildOrder(
            'an',
            'a1',
            childName: any(named: 'childName'),
          ),
        ).thenAnswer(
          (_) async => Result.success(
            _order(
              'a1',
              'an',
              status: ParentOrderStatus.completed,
              state: ParentPaymentState.success,
            ),
          ),
        );
      },
      build: () => ParentOrderDetailCubit(repo, _order('a1', 'an')),
      act: (c) => c.started(),
      verify: (_) => verifyNever(() => repo.getPaymentStatus(any(), any())),
    );
  });
}
