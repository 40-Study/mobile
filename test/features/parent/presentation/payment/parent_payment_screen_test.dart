import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/parent_payment_screen.dart';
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
    late List<Uri> opened;

    setUp(() {
      authBloc = _AuthBloc();
      whenListen(
        authBloc,
        const Stream<AuthState>.empty(),
        initialState: AuthUnauthenticated(),
      );
      repo = _Repo();
      opened = [];
      when(() => repo.isDemoMode).thenReturn(false);
      when(repo.getChildren).thenAnswer(
        (_) async => Result.success([
          FamilyScopeChild.sample(id: 'c1', name: 'An', className: '6A'),
        ]),
      );
    });

    Future<void> pump(WidgetTester tester, {String? webBaseUrl}) async {
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: studentApp(
            ParentPaymentScreen(
              repository: repo,
              webBaseUrl: webBaseUrl ?? '',
              clock: () => _now,
              launcher: (uri) async {
                opened.add(uri);
                return true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    void stubOrders(ApiResult<ParentOrderPage> result) => when(
      () => repo.getChildOrders('c1', childName: any(named: 'childName')),
    ).thenAnswer((_) async => result);

    testWidgets('should show real summary and open web tuition to pay', (
      tester,
    ) async {
      stubOrders(Result.success(ParentOrderPage(orders: [_pending()])));

      await pump(tester, webBaseUrl: 'https://web.test');

      expect(find.text('Tổng quan học phí'), findsOneWidget);
      expect(find.text('Toán 6'), findsOneWidget);
      expect(find.text('DỮ LIỆU DEMO'), findsNothing);
      await tester.tap(find.text('Thanh toán trên web'));
      await tester.pumpAndSettle();
      expect(
        opened.single.toString(),
        'https://web.test/parent/children/c1?tab=tuition',
      );
    });

    testWidgets('should show sign-in hint when WEB_URL missing', (
      tester,
    ) async {
      stubOrders(Result.success(ParentOrderPage(orders: [_pending()])));

      await pump(tester);

      expect(find.text('Thanh toán trên web'), findsNothing);
      expect(find.textContaining('đăng nhập 40Study trên web'), findsOneWidget);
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

      expect(find.textContaining('chưa bật quyền'), findsOneWidget);
      expect(find.text('Tổng quan học phí'), findsNothing);
    });

    testWidgets('should show retry on load failure', (tester) async {
      stubOrders(const Result.failure(ServerFailure(statusCode: 500)));

      await pump(tester);

      expect(find.text('Không tải được dữ liệu học phí.'), findsOneWidget);
      stubOrders(const Result.success(ParentOrderPage(orders: [])));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.text('Con chưa có đơn khoá học nào.'), findsOneWidget);
    });
  });
}
