import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_open_class.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/checkout/parent_child_checkout_screen.dart';
import 'package:study/features/parent/presentation/payment/order_detail/parent_order_detail_screen.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Payment extends Mock implements ParentPaymentRepository {}

class _Courses extends Mock implements StudentRepository {}

const _cohort = CourseModel(
  id: 'c-cohort',
  title: 'Lập trình Python',
  price: 1200000,
  deliveryMode: 'cohort',
);

const _kids = [
  FamilyScopeChild(
    id: 'kid',
    name: 'Minh Anh',
    className: '10A1',
    initialLetter: 'M',
    badgeColor: Color(0xFFDBEAFE),
  ),
  FamilyScopeChild(
    id: 'kid2',
    name: 'Gia Bảo',
    initialLetter: 'G',
    badgeColor: Color(0xFFFCE7F3),
  ),
];

Future<void> _pump(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

ParentChildOrder _order({bool byParent = true, String? purchaser = 'p1'}) =>
    ParentChildOrder(
      id: 'o1',
      orderNumber: 'DH24120044',
      childId: 'kid',
      status: ParentOrderStatus.pending,
      paymentState: ParentPaymentState.pending,
      totalAmount: 1200000,
      createdAt: DateTime(2026, 12, 2),
      expiresAt: DateTime(2026, 12, 4),
      purchasedByParent: byParent,
      purchaserId: purchaser,
    );

void main() {
  group('ParentChildCheckoutScreen', () {
    late _Payment payment;

    setUp(() {
      payment = _Payment();
      when(() => payment.getOpenClasses('c-cohort')).thenAnswer(
        (_) async => const Result.success([
          ParentOpenClass(id: 'cl-1', name: 'PY-12', seatsLeft: 8),
          ParentOpenClass(id: 'cl-2', name: 'PY-09', isFull: true),
        ]),
      );
    });

    testWidgets('should require class then create order for chosen child', (
      tester,
    ) async {
      when(
        () => payment.createChildOrder(
          any(),
          courseIds: any(named: 'courseIds'),
          classSelections: any(named: 'classSelections'),
          couponCode: any(named: 'couponCode'),
          note: any(named: 'note'),
          idempotencyKey: any(named: 'idempotencyKey'),
          childName: any(named: 'childName'),
        ),
      ).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(code: 'ERR_ALREADY_ENROLLED', statusCode: 409),
        ),
      );
      await mockNetworkImagesFor(() async {
        await _pump(
          tester,
          ParentChildCheckoutScreen(
            childId: 'kid',
            initialCourses: const [_cohort],
            paymentRepository: payment,
            courseRepository: _Courses(),
            children: _kids,
            idempotencyKeyFactory: () => 'k1',
          ),
        );

        expect(find.text('Mua cho Minh Anh'), findsOneWidget);
        expect(find.text('Chọn lớp cho 1 khoá'), findsOneWidget);
        await tester.tap(find.byKey(const Key('parent_buy_submit')));
        await tester.pump();
        verifyNever(
          () => payment.createChildOrder(
            any(),
            courseIds: any(named: 'courseIds'),
            idempotencyKey: any(named: 'idempotencyKey'),
          ),
        );

        // Đổi sang con thứ hai qua sheet
        await tester.tap(find.byKey(const Key('parent_buy_change_child')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('parent_buy_child_option_kid2')));
        await tester.pumpAndSettle();
        expect(find.text('Mua cho Gia Bảo'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('parent_buy_pick_class_c-cohort')),
        );
        await tester.pumpAndSettle();
        // Lớp hết chỗ không chọn được
        await tester.tap(find.byKey(const Key('parent_class_option_cl-2')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('parent_class_option_cl-1')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('parent_class_picker_confirm')));
        await tester.pumpAndSettle();
        expect(find.text('PY-12'), findsOneWidget);

        await tester.tap(find.byKey(const Key('parent_buy_submit')));
        await tester.pumpAndSettle();

        verify(
          () => payment.createChildOrder(
            'kid2',
            courseIds: ['c-cohort'],
            classSelections: {'c-cohort': 'cl-1'},
            couponCode: '',
            note: '',
            idempotencyKey: 'k1',
          ),
        ).called(1);
        expect(find.text('Con đã học khoá này rồi.'), findsOneWidget);
      });
    });
  });

  group('ParentOrderDetailScreen cancel', () {
    late _Payment payment;

    setUp(() {
      payment = _Payment();
      when(
        () => payment.getChildOrder(
          'kid',
          'o1',
          childName: any(named: 'childName'),
        ),
      ).thenAnswer((_) async => Result.success(_order()));
      when(
        () => payment.getPaymentStatus('kid', 'o1'),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
    });

    testWidgets('should cancel own order only after confirm', (tester) async {
      when(
        () => payment.cancelChildOrder('kid', 'o1'),
      ).thenAnswer((_) async => const Result.success(null));
      await _pump(
        tester,
        ParentOrderDetailScreen(
          order: _order(),
          repository: payment,
          viewerId: 'p1',
          clock: () => DateTime(2026, 12, 3),
        ),
      );

      await tester.tap(find.byKey(const Key('parent_order_cancel_button')));
      await tester.pumpAndSettle();
      verifyNever(() => payment.cancelChildOrder(any(), any()));
      await tester.tap(find.byKey(const Key('parent_order_cancel_confirm')));
      await tester.pumpAndSettle();

      verify(() => payment.cancelChildOrder('kid', 'o1')).called(1);
      expect(find.text('Đã huỷ đơn.'), findsOneWidget);
    });

    testWidgets('should hide cancel for order placed by child', (tester) async {
      when(
        () => payment.getChildOrder(
          'kid',
          'o1',
          childName: any(named: 'childName'),
        ),
      ).thenAnswer((_) async => Result.success(_order(byParent: false)));
      await _pump(
        tester,
        ParentOrderDetailScreen(
          order: _order(byParent: false),
          repository: payment,
          viewerId: 'p1',
          clock: () => DateTime(2026, 12, 3),
        ),
      );

      expect(find.byKey(const Key('parent_order_cancel_button')), findsNothing);
      expect(find.byKey(const Key('parent_order_pay_button')), findsOneWidget);
    });

    testWidgets('should hide cancel for order of another parent', (
      tester,
    ) async {
      when(
        () => payment.getChildOrder(
          'kid',
          'o1',
          childName: any(named: 'childName'),
        ),
      ).thenAnswer((_) async => Result.success(_order(purchaser: 'p2')));
      await _pump(
        tester,
        ParentOrderDetailScreen(
          order: _order(purchaser: 'p2'),
          repository: payment,
          viewerId: 'p1',
          clock: () => DateTime(2026, 12, 3),
        ),
      );

      expect(find.byKey(const Key('parent_order_cancel_button')), findsNothing);
    });
  });
}
