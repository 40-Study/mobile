import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/payment/parent_payment_qr_cubit.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

class _Repo extends Mock implements ParentPaymentRepository {}

/// Timer giả: giữ callback để test tự bắn
class _FakeTimer implements Timer {
  _FakeTimer(this.delay, this.callback);

  final Duration delay;
  final void Function() callback;
  bool active = true;

  void fire() {
    if (!active) return;
    active = false;
    callback();
  }

  @override
  void cancel() => active = false;

  @override
  bool get isActive => active;

  @override
  int get tick => 0;
}

final _now = DateTime(2026, 12, 2, 9);

final _order = ParentChildOrder(
  id: 'o1',
  orderNumber: 'ORD-1',
  childId: 'c1',
  status: ParentOrderStatus.pending,
  paymentState: ParentPaymentState.pending,
  totalAmount: 1200000,
  createdAt: DateTime(2026, 12, 2),
  expiresAt: DateTime(2026, 12, 2, 23, 59),
);

final _intent = ParentPaymentIntent(
  orderId: 'o1',
  paymentCode: 'PAY1',
  amount: 1200000,
  expiresAt: _now.add(const Duration(minutes: 15)),
  bankName: 'MB Bank',
  accountNumber: '0801',
  transferContent: '40STUDY PAY1',
);

const _pending = ParentOrderPaymentStatus(
  status: ParentOrderStatus.processing,
  paymentState: ParentPaymentState.pending,
);
const _paid = ParentOrderPaymentStatus(
  status: ParentOrderStatus.completed,
  paymentState: ParentPaymentState.success,
);
const _expired = ParentOrderPaymentStatus(
  status: ParentOrderStatus.expired,
  paymentState: ParentPaymentState.failed,
);

void main() {
  group('ParentPaymentQrCubit', () {
    late _Repo repo;
    late List<_FakeTimer> timers;
    late int keyCount;

    _FakeTimer? retryTimer() => timers
        .where(
          (t) => t.active && t.delay < const Duration(minutes: 1, seconds: 1),
        )
        .lastOrNull;

    ParentPaymentQrCubit build() => ParentPaymentQrCubit(
      repo,
      _order,
      clock: () => _now,
      timerFactory: (delay, cb) {
        final t = _FakeTimer(delay, cb);
        timers.add(t);
        return t;
      },
      idempotencyKeyFactory: () => 'key-${++keyCount}',
    );

    void stubIntent(ApiResult<ParentPaymentIntent> result) => when(
      () => repo.createPaymentIntent(
        'c1',
        'o1',
        idempotencyKey: any(named: 'idempotencyKey'),
      ),
    ).thenAnswer((_) async => result);

    setUp(() {
      repo = _Repo();
      timers = [];
      keyCount = 0;
      stubIntent(Result.success(_intent));
      when(
        () => repo.checkPayment('c1', 'o1'),
      ).thenAnswer((_) async => const Result.success(_pending));
      when(
        () => repo.getPaymentStatus('c1', 'o1'),
      ).thenAnswer((_) async => const Result.success(_pending));
    });

    test('initial state should be creating', () {
      expect(build().state.status, ParentPaymentQrStatus.creating);
    });

    blocTest<ParentPaymentQrCubit, ParentPaymentQrState>(
      'started should create intent with a fresh Idempotency-Key',
      build: build,
      act: (c) => c.started(),
      expect: () => [
        isA<ParentPaymentQrState>().having(
          (s) => s.status,
          'status',
          ParentPaymentQrStatus.creating,
        ),
        isA<ParentPaymentQrState>()
            .having((s) => s.status, 'status', ParentPaymentQrStatus.waiting)
            .having((s) => s.intent, 'intent', _intent),
      ],
      verify: (_) {
        verify(
          () => repo.createPaymentIntent('c1', 'o1', idempotencyKey: 'key-1'),
        ).called(1);
        // Hẹn đồng hồ hạn mã đúng 15 phút
        expect(timers.single.delay, const Duration(minutes: 15));
      },
    );

    blocTest<ParentPaymentQrCubit, ParentPaymentQrState>(
      'createRetried should resend the same Idempotency-Key',
      build: build,
      setUp: () => stubIntent(const Result.failure(NetworkFailure())),
      act: (c) async {
        await c.started();
        expect(c.state.status, ParentPaymentQrStatus.createFailure);
        expect(c.state.canRetryCreate, isTrue);
        stubIntent(Result.success(_intent));
        await c.createRetried();
      },
      verify: (c) {
        expect(c.state.status, ParentPaymentQrStatus.waiting);
        verify(
          () => repo.createPaymentIntent('c1', 'o1', idempotencyKey: 'key-1'),
        ).called(2);
      },
    );

    blocTest<ParentPaymentQrCubit, ParentPaymentQrState>(
      'started should block retry when order is not payable',
      build: build,
      setUp: () => stubIntent(
        const Result.failure(
          ServerFailure(statusCode: 409, code: 'ERR_ORDER_NOT_PAYABLE'),
        ),
      ),
      act: (c) async {
        await c.started();
        await c.createRetried();
      },
      verify: (c) {
        expect(c.state.status, ParentPaymentQrStatus.createFailure);
        expect(c.state.canRetryCreate, isFalse);
        verify(
          () => repo.createPaymentIntent(
            'c1',
            'o1',
            idempotencyKey: any(named: 'idempotencyKey'),
          ),
        ).called(1);
      },
    );

    test('transferConfirmed should POST check-payment then back off '
        '15/30/60s up to 5 auto checks', () async {
      final c = build();
      await c.started();
      await c.transferConfirmed();

      verify(() => repo.checkPayment('c1', 'o1')).called(1);
      expect(c.state.status, ParentPaymentQrStatus.notFound);
      expect(c.state.nextCheckDelay, const Duration(seconds: 15));

      final delays = <Duration>[];
      for (var i = 0; i < 5; i++) {
        final t = retryTimer()!;
        delays.add(t.delay);
        t.fire();
        await pumpEventQueue();
      }
      expect(delays, ParentPaymentQrCubit.backoff);
      expect(delays.take(3), const [
        Duration(seconds: 15),
        Duration(seconds: 30),
        Duration(seconds: 60),
      ]);
      // Tự kiểm tra dùng GET payment-status, không báo chuyển khoản lại
      verify(() => repo.getPaymentStatus('c1', 'o1')).called(5);
      verifyNever(() => repo.checkPayment('c1', 'o1'));
      expect(c.state.status, ParentPaymentQrStatus.exhausted);
      expect(retryTimer(), isNull);
      await c.close();
    });

    test('should stop backoff when payment completes', () async {
      final c = build();
      await c.started();
      await c.transferConfirmed();
      when(
        () => repo.getPaymentStatus('c1', 'o1'),
      ).thenAnswer((_) async => const Result.success(_paid));

      retryTimer()!.fire();
      await pumpEventQueue();

      expect(c.state.status, ParentPaymentQrStatus.success);
      expect(timers.where((t) => t.active), isEmpty);
      await c.close();
    });

    test('should end as expired when check reports failed order', () async {
      when(
        () => repo.checkPayment('c1', 'o1'),
      ).thenAnswer((_) async => const Result.success(_expired));
      final c = build();
      await c.started();
      await c.transferConfirmed();

      expect(c.state.status, ParentPaymentQrStatus.expired);
      expect(timers.where((t) => t.active), isEmpty);
      await c.close();
    });

    test('should expire when the code countdown ends', () async {
      final c = build();
      await c.started();
      await c.transferConfirmed();

      timers.first.fire();
      expect(c.state.status, ParentPaymentQrStatus.expired);
      expect(timers.where((t) => t.active), isEmpty);
      await c.close();
    });

    test('should not auto check while app is in background', () async {
      final c = build();
      await c.started();
      await c.transferConfirmed();

      c.appForegroundChanged(false);
      expect(retryTimer(), isNull);
      verifyNever(() => repo.getPaymentStatus('c1', 'o1'));

      c.appForegroundChanged(true);
      final t = retryTimer()!;
      expect(t.delay, const Duration(seconds: 15));
      t.fire();
      await pumpEventQueue();
      verify(() => repo.getPaymentStatus('c1', 'o1')).called(1);
      await c.close();
    });

    test('transferConfirmed should ignore taps while checking', () async {
      final pending = Completer<ApiResult<ParentOrderPaymentStatus>>();
      when(
        () => repo.checkPayment('c1', 'o1'),
      ).thenAnswer((_) => pending.future);
      final c = build();
      await c.started();

      unawaited(c.transferConfirmed());
      await c.transferConfirmed();
      pending.complete(const Result.success(_pending));
      await pumpEventQueue();

      verify(() => repo.checkPayment('c1', 'o1')).called(1);
      await c.close();
    });

    test('manual check failure should surface checkFailure', () async {
      when(
        () => repo.checkPayment('c1', 'o1'),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final c = build();
      await c.started();
      await c.transferConfirmed();

      expect(c.state.status, ParentPaymentQrStatus.checkFailure);
      expect(retryTimer(), isNull);
      await c.close();
    });

    test('close should cancel pending timers', () async {
      final c = build();
      await c.started();
      await c.transferConfirmed();

      await c.close();
      expect(timers.where((t) => t.active), isEmpty);
    });
  });
}
