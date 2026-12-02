import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/order_detail/parent_order_detail_screen.dart';
import 'package:study/features/parent/presentation/payment/parent_payment_screen.dart';
import 'package:study/features/parent/presentation/payment/qr/parent_payment_qr_screen.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

import '../../../../integration/student/support/student_it_harness.dart';

class _Repo extends Mock implements ParentPaymentRepository {}

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

final _now = DateTime(2026, 12, 1, 9);

ParentChildOrder _pending() => ParentChildOrder(
  id: 'o1',
  orderNumber: 'ORD-1',
  childId: 'c1',
  childName: 'An',
  status: ParentOrderStatus.pending,
  paymentState: ParentPaymentState.pending,
  items: const [
    ParentOrderItem(id: 'i1', courseName: 'Toán 6', finalPrice: 1400000),
  ],
  totalAmount: 1400000,
  createdAt: DateTime(2026, 11, 30),
  expiresAt: _now.add(const Duration(hours: 5)),
);

void main() {
  group('ParentPaymentScreen', () {
    late _AuthBloc authBloc;
    late _Repo repo;

    setUp(() {
      authBloc = _AuthBloc();
      whenListen(
        authBloc,
        const Stream<AuthState>.empty(),
        initialState: AuthUnauthenticated(),
      );
      repo = _Repo();
      when(() => repo.isDemoMode).thenReturn(false);
      when(repo.getChildren).thenAnswer(
        (_) async => Result.success([
          FamilyScopeChild.sample(id: 'c1', name: 'An', className: '6A'),
        ]),
      );
    });

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: studentApp(
            ParentPaymentScreen(repository: repo, clock: () => _now),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    void stubOrders(ApiResult<ParentOrderPage> result) => when(
      () => repo.getChildOrders('c1', childName: any(named: 'childName')),
    ).thenAnswer((_) async => result);

    testWidgets('should list pending order and open VietQR to pay', (
      tester,
    ) async {
      stubOrders(Result.success(ParentOrderPage(orders: [_pending()])));
      final created = Completer<ApiResult<ParentPaymentIntent>>();
      when(
        () => repo.createPaymentIntent(
          'c1',
          'o1',
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenAnswer((_) => created.future);

      when(
        () =>
            repo.getChildOrder('c1', 'o1', childName: any(named: 'childName')),
      ).thenAnswer((_) async => Result.success(_pending()));
      when(
        () => repo.getPaymentStatus('c1', 'o1'),
      ).thenAnswer((_) async => const Result.failure(ServerFailure()));

      await pump(tester);

      // Vùng đầu 3 số: chờ trả rút gọn, đã trả năm nay, số đơn chờ
      expect(find.byKey(const Key('parent_tab_hero')), findsOneWidget);
      expect(find.text('1,4tr'), findsOneWidget);
      expect(find.text('Đã trả năm nay'), findsOneWidget);
      expect(find.text('Đơn chờ'), findsOneWidget);
      expect(find.text('Toán 6'), findsOneWidget);
      // Dòng đơn chờ: số tiền đậm + "Thanh toán hộ" ngay trên dòng
      expect(find.text('Con đặt · 30/11 · Giữ chỗ hôm nay'), findsOneWidget);
      expect(find.text('1.400.000 đ'), findsOneWidget);
      expect(find.textContaining('An tạo'), findsNothing);
      expect(find.text('Tổng quan học phí'), findsNothing);
      expect(find.text('Thanh toán trên web'), findsNothing);

      final pay = find.byKey(const Key('parent_order_pay_o1'));
      expect(tester.getSize(pay).height, greaterThanOrEqualTo(44));
      await tester.tap(pay);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ParentOrderDetailScreen), findsNothing);
      expect(find.byType(ParentPaymentQrScreen), findsOneWidget);
      verify(
        () => repo.createPaymentIntent(
          'c1',
          'o1',
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).called(1);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('should open detail from row then pay from detail', (
      tester,
    ) async {
      stubOrders(Result.success(ParentOrderPage(orders: [_pending()])));
      when(
        () => repo.createPaymentIntent(
          'c1',
          'o1',
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenAnswer((_) => Completer<ApiResult<ParentPaymentIntent>>().future);
      when(
        () =>
            repo.getChildOrder('c1', 'o1', childName: any(named: 'childName')),
      ).thenAnswer((_) async => Result.success(_pending()));
      when(
        () => repo.getPaymentStatus('c1', 'o1'),
      ).thenAnswer((_) async => const Result.failure(ServerFailure()));

      await pump(tester);
      await tester.tap(find.text('Toán 6'));
      await tester.pumpAndSettle();
      expect(find.byType(ParentOrderDetailScreen), findsOneWidget);
      await tester.tap(find.byKey(const Key('parent_order_pay_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ParentPaymentQrScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('should filter recent orders by segmented control', (
      tester,
    ) async {
      final done = ParentChildOrder(
        id: 'o2',
        orderNumber: 'ORD-2',
        childId: 'c1',
        status: ParentOrderStatus.completed,
        paymentState: ParentPaymentState.success,
        items: const [
          ParentOrderItem(id: 'i2', courseName: 'Văn 6', finalPrice: 900000),
        ],
        totalAmount: 900000,
        createdAt: DateTime(2026, 11, 2),
      );
      final cancelled = ParentChildOrder(
        id: 'o3',
        orderNumber: 'ORD-3',
        childId: 'c1',
        status: ParentOrderStatus.cancelled,
        paymentState: ParentPaymentState.failed,
        items: const [
          ParentOrderItem(id: 'i3', courseName: 'Anh 6', finalPrice: 500000),
        ],
        totalAmount: 500000,
        createdAt: DateTime(2026, 11, 1),
      );
      stubOrders(Result.success(ParentOrderPage(orders: [done, cancelled])));

      await pump(tester);
      expect(find.text('Văn 6'), findsOneWidget);
      expect(find.text('Anh 6'), findsOneWidget);

      // 3 lựa chọn: Tất cả / Chờ trả / Đã xong
      expect(find.byType(ChoiceChip), findsNothing);
      await tester.tap(find.text('Đã xong'));
      await tester.pumpAndSettle();
      expect(find.text('Văn 6'), findsOneWidget);
      expect(find.text('Anh 6'), findsNothing);

      await tester.tap(find.byKey(const Key('parent_payment_filter_pending')));
      await tester.pumpAndSettle();
      expect(find.text('Văn 6'), findsNothing);
      expect(find.text('Anh 6'), findsNothing);

      await tester.tap(find.text('Tất cả'));
      await tester.pumpAndSettle();
      expect(find.text('Văn 6'), findsOneWidget);
      expect(find.text('Anh 6'), findsOneWidget);
    });

    testWidgets('should filter pending when tapping hero pending amount', (
      tester,
    ) async {
      final done = ParentChildOrder(
        id: 'o2',
        orderNumber: 'ORD-2',
        childId: 'c1',
        status: ParentOrderStatus.completed,
        paymentState: ParentPaymentState.success,
        items: const [
          ParentOrderItem(id: 'i2', courseName: 'Văn 6', finalPrice: 900000),
        ],
        totalAmount: 900000,
        createdAt: DateTime(2026, 11, 2),
        paidAt: DateTime(2026, 11, 2),
      );
      stubOrders(Result.success(ParentOrderPage(orders: [_pending(), done])));

      await pump(tester);
      // Đã trả năm nay = 900k, số đơn chờ = 1
      expect(find.text('900k'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Văn 6'), findsOneWidget);

      await tester.tap(find.byKey(const Key('parent_payment_hero_pending')));
      await tester.pumpAndSettle();
      expect(find.text('Toán 6'), findsOneWidget);
      expect(find.text('Văn 6'), findsNothing);
    });

    testWidgets('should show dashes in hero when load fails', (tester) async {
      stubOrders(const Result.failure(ServerFailure(statusCode: 500)));
      await pump(tester);
      expect(find.text('—'), findsNWidgets(3));
    });

    testWidgets('should follow child selected in shared scope', (tester) async {
      when(repo.getChildren).thenAnswer(
        (_) async => Result.success([
          FamilyScopeChild.sample(id: 'c1', name: 'An'),
          FamilyScopeChild.sample(id: 'c2', name: 'Bình'),
        ]),
      );
      stubOrders(Result.success(ParentOrderPage(orders: [_pending()])));
      when(
        () => repo.getChildOrders('c2', childName: any(named: 'childName')),
      ).thenAnswer(
        (_) async => const Result.success(ParentOrderPage(orders: [])),
      );
      final scope = ParentChildScopeCubit()
        ..childrenLoaded([
          FamilyScopeChild.sample(id: 'c1', name: 'An'),
          FamilyScopeChild.sample(id: 'c2', name: 'Bình'),
        ])
        ..childSelected('c1');
      addTearDown(scope.close);

      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: BlocProvider.value(
            value: scope,
            child: studentApp(
              ParentPaymentScreen(repository: repo, clock: () => _now),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Toán 6'), findsOneWidget);
      verifyNever(
        () => repo.getChildOrders('c2', childName: any(named: 'childName')),
      );

      scope.childSelected('c2');
      await tester.pumpAndSettle();
      expect(find.text('Toán 6'), findsNothing);
      expect(find.text('Chưa có đơn'), findsOneWidget);
    });

    testWidgets('should explain permission denied instead of zero totals', (
      tester,
    ) async {
      stubOrders(
        const Result.failure(
          ServerFailure(
            statusCode: 403,
            code: kChildPaymentPermissionDeniedCode,
          ),
        ),
      );

      await pump(tester);

      expect(find.text('Chưa có quyền xem'), findsOneWidget);
      expect(find.text('Nhờ con bật quyền Học phí.'), findsOneWidget);
    });

    testWidgets('should show retry on load failure', (tester) async {
      stubOrders(const Result.failure(ServerFailure(statusCode: 500)));

      await pump(tester);

      expect(find.text('Không tải được dữ liệu học phí.'), findsOneWidget);
      stubOrders(const Result.success(ParentOrderPage(orders: [])));
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa có đơn'), findsOneWidget);
    });
  });
}
