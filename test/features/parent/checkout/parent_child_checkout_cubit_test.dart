import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/parent/bloc/payment/parent_child_checkout_cubit.dart';
import 'package:study/features/parent/data/models/parent_open_class.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Payment extends Mock implements ParentPaymentRepository {}

class _Courses extends Mock implements StudentRepository {}

const _selfPaced = CourseModel(id: 'c-self', title: 'Toán', price: 500000);
const _cohort = CourseModel(
  id: 'c-cohort',
  title: 'Python',
  price: 1200000,
  discountPrice: 1000000,
  deliveryMode: 'cohort',
);
const _class = ParentOpenClass(id: 'cl-1', name: 'PY-12');

final _order = ParentChildOrder(
  id: 'o1',
  orderNumber: 'DH1',
  childId: 'kid',
  status: ParentOrderStatus.pending,
  paymentState: ParentPaymentState.pending,
  totalAmount: 1500000,
  createdAt: DateTime(2026, 12, 3),
);

void main() {
  group('ParentChildCheckoutCubit', () {
    late _Payment payment;
    late _Courses courses;
    late int keySeq;

    ParentChildCheckoutCubit build({List<CourseModel> initial = const []}) =>
        ParentChildCheckoutCubit(
          payment: payment,
          courses: courses,
          childId: 'kid',
          initialCourses: initial,
          idempotencyKeyFactory: () => 'key-${++keySeq}',
        );

    void stubCreate(ApiResult<ParentChildOrder> result) => when(
      () => payment.createChildOrder(
        any(),
        courseIds: any(named: 'courseIds'),
        classSelections: any(named: 'classSelections'),
        couponCode: any(named: 'couponCode'),
        note: any(named: 'note'),
        idempotencyKey: any(named: 'idempotencyKey'),
        childName: any(named: 'childName'),
      ),
    ).thenAnswer((_) async => result);

    List<String> sentKeys() => verify(
      () => payment.createChildOrder(
        any(),
        courseIds: any(named: 'courseIds'),
        classSelections: any(named: 'classSelections'),
        couponCode: any(named: 'couponCode'),
        note: any(named: 'note'),
        idempotencyKey: captureAny(named: 'idempotencyKey'),
        childName: any(named: 'childName'),
      ),
    ).captured.cast<String>();

    setUp(() {
      payment = _Payment();
      courses = _Courses();
      keySeq = 0;
    });

    test('should block submit until cohort course has a class', () async {
      final cubit = build(initial: [_selfPaced, _cohort]);

      expect(cubit.state.missingClassCount, 1);
      expect(cubit.state.canSubmit, isFalse);
      await cubit.submit();
      verifyNever(
        () => payment.createChildOrder(
          any(),
          courseIds: any(named: 'courseIds'),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      );
      await cubit.close();
    });

    test('should send course ids, class selections and coupon', () async {
      stubCreate(Result.success(_order));
      final cubit = build(initial: [_selfPaced, _cohort])
        ..classSelected('c-cohort', _class)
        ..couponApplied(' GIAM10 ')
        ..noteChanged('Nhờ cô kèm');

      await cubit.submit();

      verify(
        () => payment.createChildOrder(
          'kid',
          courseIds: ['c-self', 'c-cohort'],
          classSelections: {'c-cohort': 'cl-1'},
          couponCode: 'GIAM10',
          note: 'Nhờ cô kèm',
          idempotencyKey: 'key-1',
        ),
      ).called(1);
      expect(cubit.state.createdOrder, _order);
      // Tạm tính dùng giá giảm hợp lệ
      expect(cubit.state.subtotal, 1500000);
      await cubit.close();
    });

    test('should reuse idempotency key after network failure', () async {
      stubCreate(const Result.failure(NetworkFailure()));
      final cubit = build(initial: [_selfPaced]);

      await cubit.submit();
      await cubit.submit();

      expect(sentKeys(), ['key-1', 'key-1']);
      await cubit.close();
    });

    test(
      'should keep key when only note changes (not in backend hash)',
      () async {
        stubCreate(const Result.failure(NetworkFailure()));
        final cubit = build(initial: [_selfPaced]);

        await cubit.submit();
        cubit.noteChanged('Thêm ghi chú');
        await cubit.submit();
        cubit.couponApplied('MOI');
        await cubit.submit();

        expect(sentKeys(), ['key-1', 'key-1', 'key-2']);
        await cubit.close();
      },
    );

    test('should use new key after business error', () async {
      stubCreate(
        const Result.failure(
          ServerFailure(code: 'ERR_COUPON_INVALID', statusCode: 400),
        ),
      );
      final cubit = build(initial: [_selfPaced]);

      await cubit.submit();
      await cubit.submit();

      expect(sentKeys(), ['key-1', 'key-2']);
      await cubit.close();
    });

    test('should clear chosen class when class is full', () async {
      stubCreate(
        const Result.failure(
          ServerFailure(code: 'CLASS_FULL', statusCode: 409),
        ),
      );
      final cubit = build(initial: [_cohort])
        ..classSelected('c-cohort', _class);

      await cubit.submit();

      expect(cubit.state.items.single.selectedClass, isNull);
      expect(cubit.state.submitFailure?.code, 'CLASS_FULL');
      await cubit.close();
    });

    test('should not add more than 10 courses or duplicates', () async {
      final initial = [
        for (var i = 0; i < 10; i++) CourseModel(id: 'c$i', title: 'K$i'),
      ];
      final cubit = build(initial: initial);

      await cubit.courseAdded('c-new');
      await cubit.courseAdded('c1');

      expect(cubit.state.items, hasLength(10));
      verifyNever(() => courses.getCourseById(any()));
      await cubit.close();
    });

    test('should add course with fetched detail', () async {
      when(
        () => courses.getCourseById('c-cohort'),
      ).thenAnswer((_) async => const Result.success(_cohort));
      final cubit = build(initial: [_selfPaced]);

      await cubit.courseAdded('c-cohort');
      cubit.courseRemoved('c-self');

      expect(cubit.state.items.map((i) => i.course.id), ['c-cohort']);
      expect(cubit.state.items.single.needsClass, isTrue);
      await cubit.close();
    });
  });
}
