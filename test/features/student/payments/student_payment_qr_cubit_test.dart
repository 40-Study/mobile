import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_session.dart';
import 'package:study/features/student/presentation/commerce/payment/cubit/student_payment_qr_cubit.dart';

import '../../../support/student_payment_fake.dart';

class _FakeTimer implements Timer {
  _FakeTimer(this.delay, this.callback);

  final Duration delay;
  final void Function() callback;
  bool cancelled = false;

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 0;
}

void main() {
  group('StudentPaymentQrCubit', () {
    late FakeStudentPaymentRepository repo;
    late List<_FakeTimer> timers;
    late DateTime now;

    StudentPaymentQrCubit build({DateTime? expiresAt}) {
      repo.intent = Result.success(
        StudentPaymentIntent(
          paymentCode: 'PAY',
          amount: 100000,
          expiresAt: expiresAt ?? now.add(const Duration(minutes: 15)),
        ),
      );
      return StudentPaymentQrCubit(
        OrderPaymentSession(repo, 'order-1', 'qr_transfer'),
        clock: () => now,
        timerFactory: (d, cb) {
          final t = _FakeTimer(d, cb);
          timers.add(t);
          return t;
        },
      );
    }

    List<_FakeTimer> retryTimers() => timers
        .where((t) => !t.cancelled && t.delay <= const Duration(seconds: 60))
        .toList();

    setUp(() {
      repo = FakeStudentPaymentRepository();
      timers = [];
      now = DateTime(2026, 12, 3, 10);
    });

    test(
      'started should create intent with selected method and attach order',
      () async {
        final cubit = build();
        await cubit.started();
        expect(cubit.state.status, StudentPaymentQrStatus.waiting);
        expect(cubit.state.intent?.order?.orderNumber, 'DH24120017');
        expect(repo.calls, containsAll(['intent:qr_transfer', 'order']));
        await cubit.close();
      },
    );

    test('should not check payment until user confirms transfer', () async {
      final cubit = build();
      await cubit.started();
      expect(repo.calls.where((c) => c == 'check' || c == 'status'), isEmpty);
      expect(retryTimers(), isEmpty);
      await cubit.close();
    });

    test(
      'confirm should POST check then back off 15/30/60s and stop after 5 auto checks',
      () async {
        final cubit = build(expiresAt: now.add(const Duration(hours: 1)));
        await cubit.started();
        await cubit.transferConfirmed();
        expect(repo.calls.last, 'check');
        expect(cubit.state.status, StudentPaymentQrStatus.notFound);
        final delays = <Duration>[];
        for (var i = 0; i < 5; i++) {
          final t = retryTimers().single;
          delays.add(t.delay);
          t.cancelled = true;
          t.callback();
          await Future<void>.delayed(Duration.zero);
        }
        expect(delays.map((d) => d.inSeconds), [15, 30, 60, 60, 60]);
        // Auto check dùng GET payment-status, không POST check-payment
        expect(repo.calls.where((c) => c == 'status').length, 5);
        expect(repo.calls.where((c) => c == 'check').length, 1);
        expect(cubit.state.status, StudentPaymentQrStatus.exhausted);
        expect(retryTimers(), isEmpty);
        await cubit.close();
      },
    );

    test('recheck should be ignored while an auto check is pending', () async {
      final cubit = build(expiresAt: now.add(const Duration(hours: 1)));
      await cubit.started();
      await cubit.transferConfirmed();
      expect(cubit.state.status, StudentPaymentQrStatus.notFound);
      expect(cubit.state.canRecheck, isFalse);
      expect(cubit.state.nextCheckAt, now.add(const Duration(seconds: 15)));
      await cubit.transferConfirmed();
      await cubit.transferConfirmed();
      expect(repo.calls.where((c) => c == 'check').length, 1);
      await cubit.close();
    });

    test(
      'recheck after exhausted should keep auto count, honor cooldown and cap',
      () async {
        final cubit = build(expiresAt: now.add(const Duration(hours: 2)));
        await cubit.started();
        await cubit.transferConfirmed();
        for (var i = 0; i < 5; i++) {
          final t = retryTimers().single;
          t.cancelled = true;
          now = now.add(t.delay);
          t.callback();
          await Future<void>.delayed(Duration.zero);
        }
        expect(cubit.state.status, StudentPaymentQrStatus.exhausted);
        expect(cubit.state.canRecheck, isTrue);

        // Lần 2 (sau >30s): không tạo thêm lượt tự kiểm tra
        await cubit.transferConfirmed();
        expect(repo.calls.where((c) => c == 'check').length, 2);
        expect(retryTimers(), isEmpty);
        expect(cubit.state.status, StudentPaymentQrStatus.exhausted);
        expect(cubit.state.nextCheckAt, now.add(const Duration(seconds: 30)));

        // Trong cooldown → bỏ qua
        now = now.add(const Duration(seconds: 10));
        await cubit.transferConfirmed();
        expect(repo.calls.where((c) => c == 'check').length, 2);

        // Hết cooldown → lần 3 (cuối)
        now = now.add(const Duration(seconds: 20));
        await cubit.transferConfirmed();
        expect(repo.calls.where((c) => c == 'check').length, 3);
        expect(cubit.state.canRecheck, isFalse);

        // Hết lượt → không gọi nữa
        now = now.add(const Duration(minutes: 5));
        await cubit.transferConfirmed();
        expect(repo.calls.where((c) => c == 'check').length, 3);
        expect(repo.calls.where((c) => c == 'status').length, 5);
        await cubit.close();
      },
    );

    test('should defer auto check while app is in background', () async {
      final cubit = build(expiresAt: now.add(const Duration(hours: 1)));
      await cubit.started();
      await cubit.transferConfirmed();
      cubit.appForegroundChanged(false);
      expect(retryTimers(), isEmpty);
      cubit.appForegroundChanged(true);
      expect(retryTimers().single.delay, const Duration(seconds: 15));
      await cubit.close();
    });

    test('confirm should be ignored while a check is in flight', () async {
      final completer = Completer<ApiResult<StudentPaymentCheck>>();
      final cubit = StudentPaymentQrCubit(
        _ManualSession(completer.future),
        clock: () => now,
        timerFactory: _FakeTimer.new,
      );
      await cubit.started();
      unawaited(cubit.transferConfirmed());
      await cubit.transferConfirmed();
      completer.complete(
        const Result.success(
          StudentPaymentCheck(outcome: StudentPaymentOutcome.paid),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(_ManualSession.checks, 1);
      expect(cubit.state.status, StudentPaymentQrStatus.success);
      await cubit.close();
    });

    test(
      'expiry after confirming transfer should end as processing, not expired',
      () async {
        final cubit = build();
        await cubit.started();
        await cubit.transferConfirmed();
        final expiry = timers.firstWhere(
          (t) => t.delay == const Duration(minutes: 15),
        );
        expiry.callback();
        expect(cubit.state.status, StudentPaymentQrStatus.processing);
        await cubit.close();
      },
    );

    test('expiry without confirming should end as expired', () async {
      final cubit = build();
      await cubit.started();
      timers
          .firstWhere((t) => t.delay == const Duration(minutes: 15))
          .callback();
      expect(cubit.state.status, StudentPaymentQrStatus.expired);
      await cubit.close();
    });

    test('already paid on create should finish as success', () async {
      final cubit = build();
      repo.intent = const Result.failure(
        ServerFailure(code: 'ERR_ORDER_ALREADY_PAID', statusCode: 409),
      );
      await cubit.started();
      expect(cubit.state.status, StudentPaymentQrStatus.success);
      await cubit.close();
    });

    test('not-for-sale create failure should not allow retry', () async {
      final cubit = build();
      repo.intent = const Result.failure(
        ServerFailure(code: 'COURSE_NOT_FOR_SALE', statusCode: 409),
      );
      await cubit.started();
      expect(cubit.state.status, StudentPaymentQrStatus.createFailure);
      expect(cubit.state.canRetryCreate, isFalse);
      await cubit.close();
    });

    test(
      'cancel should finish as cancelled on success and keep QR on failure',
      () async {
        final cubit = build();
        await cubit.started();
        repo.cancelResult = const Result.failure(
          ServerFailure(code: 'ERR_PAYMENT_VERIFYING', statusCode: 409),
        );
        await cubit.cancelRequested();
        expect(cubit.state.status, StudentPaymentQrStatus.waiting);
        expect(cubit.state.cancelFailure?.code, 'ERR_PAYMENT_VERIFYING');
        repo.cancelResult = const Result.success(null);
        await cubit.cancelRequested();
        expect(cubit.state.status, StudentPaymentQrStatus.cancelled);
        await cubit.close();
      },
    );

    test(
      'coin session should map bank 503 to waiting with bankUnavailable',
      () async {
        repo.purchase = const Result.failure(
          ServerFailure(
            code: 'ERR_PAYMENT_PROVIDER_UNAVAILABLE',
            statusCode: 503,
          ),
        );
        final cubit = StudentPaymentQrCubit(
          CoinPaymentSession(repo, testCoinPurchase),
          clock: () => now,
          timerFactory: _FakeTimer.new,
        );
        await cubit.started();
        expect(cubit.state.intent?.expiresAt, isNull);
        await cubit.transferConfirmed();
        expect(cubit.state.status, StudentPaymentQrStatus.notFound);
        expect(cubit.state.lastCheck?.bankUnavailable, isTrue);
        await cubit.close();
      },
    );
  });
}

class _ManualSession implements StudentPaymentSession {
  _ManualSession(this._result) {
    checks = 0;
  }

  static int checks = 0;
  final Future<ApiResult<StudentPaymentCheck>> _result;

  @override
  bool get cancellable => false;

  @override
  Future<ApiResult<void>> cancel() async => const Result.success(null);

  @override
  Future<ApiResult<StudentPaymentCheck>> check({required bool manual}) {
    checks++;
    return _result;
  }

  @override
  Future<ApiResult<StudentPaymentIntent>> start() async =>
      const Result.success(StudentPaymentIntent(paymentCode: 'P', amount: 1));
}
