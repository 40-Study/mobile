import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:uuid/uuid.dart';

import 'parent_payment_qr_state.dart';

export 'parent_payment_qr_state.dart';

/// Seam tạo Timer — test truyền fake để bắn callback thủ công
typedef PaymentTimerFactory =
    Timer Function(Duration delay, void Function() callback);

/// Màn VietQR trả hộ: tạo phiên (Idempotency-Key), "Tôi đã chuyển khoản" →
/// check-payment, rồi backoff 15/30/60s tối đa 5 lần, chỉ khi foreground.
/// KHÔNG poll đều: mỗi lần kiểm tra backend phải đăng nhập MB Bank.
class ParentPaymentQrCubit extends Cubit<ParentPaymentQrState> {
  ParentPaymentQrCubit(
    this._repository,
    ParentChildOrder order, {
    DateTime Function()? clock,
    PaymentTimerFactory? timerFactory,
    String Function()? idempotencyKeyFactory,
  }) : _clock = clock ?? DateTime.now,
       _timerFactory = timerFactory ?? Timer.new,
       _newKey = idempotencyKeyFactory ?? (() => const Uuid().v4()),
       super(ParentPaymentQrState(order: order));

  /// Nhịp tự kiểm tra sau lần bấm; phần tử cuối lặp lại tới hết lượt
  static const List<Duration> backoff = [
    Duration(seconds: 15),
    Duration(seconds: 30),
    Duration(seconds: 60),
    Duration(seconds: 60),
    Duration(seconds: 60),
  ];

  static const Set<String> _notPayableCodes = {
    'ERR_ORDER_NOT_PAYABLE',
    'ERR_PAYMENT_VERIFYING',
    'COURSE_NOT_FOR_SALE',
  };

  final ParentPaymentRepository _repository;
  final DateTime Function() _clock;
  final PaymentTimerFactory _timerFactory;
  final String Function() _newKey;

  // Key của phiên hiện tại; retry cùng phiên gửi lại đúng key này
  String? _idempotencyKey;
  int _requestId = 0;
  int _autoChecks = 0;
  bool _foreground = true;
  bool _retryPending = false;
  Timer? _retryTimer;
  Timer? _expiryTimer;

  Future<void> started() => _createIntent();

  /// Thử tạo lại phiên sau lỗi — dùng lại cùng Idempotency-Key
  Future<void> createRetried() async {
    if (state.status != ParentPaymentQrStatus.createFailure ||
        !state.canRetryCreate) {
      return;
    }
    await _createIntent();
  }

  Future<void> _createIntent() async {
    final order = state.order;
    final key = _idempotencyKey ??= _newKey();
    final requestId = ++_requestId;
    emit(
      state.copyWith(
        status: ParentPaymentQrStatus.creating,
        failure: () => null,
        canRetryCreate: true,
      ),
    );
    final result = await _repository.createPaymentIntent(
      order.childId,
      order.id,
      idempotencyKey: key,
    );
    if (isClosed || requestId != _requestId) return;
    result.when(
      success: (intent) {
        emit(
          state.copyWith(
            status: ParentPaymentQrStatus.waiting,
            intent: () => intent,
          ),
        );
        _armExpiry(intent.expiresAt);
      },
      failure: (f) {
        final code = f is ServerFailure ? f.code : null;
        if (code == 'ERR_ORDER_ALREADY_PAID') {
          return _finish(ParentPaymentQrStatus.success);
        }
        if (code == 'ERR_ORDER_EXPIRED') {
          return _finish(ParentPaymentQrStatus.expired);
        }
        emit(
          state.copyWith(
            status: ParentPaymentQrStatus.createFailure,
            failure: () => f,
            canRetryCreate: !_notPayableCodes.contains(code),
          ),
        );
      },
    );
  }

  /// "Tôi đã chuyển khoản" / "Kiểm tra lại" → POST check-payment
  Future<void> transferConfirmed() async {
    const allowed = {
      ParentPaymentQrStatus.waiting,
      ParentPaymentQrStatus.notFound,
      ParentPaymentQrStatus.exhausted,
      ParentPaymentQrStatus.checkFailure,
    };
    // Prevent duplicate request khi đang kiểm tra / đã có kết quả cuối
    if (!allowed.contains(state.status)) return;
    _cancelRetry();
    _autoChecks = 0;
    await _check(manual: true);
  }

  /// App vào/ra foreground; nền thì hoãn lượt tự kiểm tra
  void appForegroundChanged(bool foreground) {
    if (_foreground == foreground) return;
    _foreground = foreground;
    if (!foreground) {
      if (_retryTimer != null) {
        _retryTimer!.cancel();
        _retryTimer = null;
        _retryPending = true;
      }
      return;
    }
    if (isClosed || state.isFinal) return;
    final expiresAt = state.intent?.expiresAt;
    if (expiresAt != null && !expiresAt.isAfter(_clock())) {
      _finish(ParentPaymentQrStatus.expired);
      return;
    }
    if (_retryPending) {
      _retryPending = false;
      _scheduleRetry();
    }
  }

  Future<void> _check({required bool manual}) async {
    final order = state.order;
    final requestId = ++_requestId;
    emit(
      state.copyWith(
        status: ParentPaymentQrStatus.checking,
        nextCheckDelay: () => null,
        failure: () => null,
      ),
    );
    final result = manual
        ? await _repository.checkPayment(order.childId, order.id)
        : await _repository.getPaymentStatus(order.childId, order.id);
    if (isClosed || requestId != _requestId || state.isFinal) return;
    result.when(
      success: (status) {
        if (status.paymentState == ParentPaymentState.success) {
          return _finish(ParentPaymentQrStatus.success, paymentStatus: status);
        }
        if (status.paymentState == ParentPaymentState.failed ||
            status.status == ParentOrderStatus.expired) {
          return _finish(ParentPaymentQrStatus.expired, paymentStatus: status);
        }
        emit(state.copyWith(paymentStatus: () => status));
        _scheduleRetry();
      },
      failure: (f) {
        if (manual) {
          emit(
            state.copyWith(
              status: ParentPaymentQrStatus.checkFailure,
              failure: () => f,
            ),
          );
          return;
        }
        // Lượt tự kiểm tra lỗi thì lặng lẽ sang lượt sau
        _scheduleRetry();
      },
    );
  }

  void _scheduleRetry() {
    if (_autoChecks >= backoff.length) {
      emit(
        state.copyWith(
          status: ParentPaymentQrStatus.exhausted,
          nextCheckDelay: () => null,
        ),
      );
      return;
    }
    final delay = backoff[_autoChecks];
    emit(
      state.copyWith(
        status: ParentPaymentQrStatus.notFound,
        nextCheckDelay: () => delay,
      ),
    );
    if (!_foreground) {
      _retryPending = true;
      return;
    }
    _retryTimer?.cancel();
    _retryTimer = _timerFactory(delay, () {
      _retryTimer = null;
      if (isClosed || !_foreground || state.isFinal) return;
      _autoChecks++;
      _check(manual: false);
    });
  }

  void _armExpiry(DateTime expiresAt) {
    _expiryTimer?.cancel();
    final left = expiresAt.difference(_clock());
    if (left <= Duration.zero) {
      _finish(ParentPaymentQrStatus.expired);
      return;
    }
    _expiryTimer = _timerFactory(left, () {
      _expiryTimer = null;
      if (isClosed || state.isFinal) return;
      _finish(ParentPaymentQrStatus.expired);
    });
  }

  void _finish(
    ParentPaymentQrStatus status, {
    ParentOrderPaymentStatus? paymentStatus,
  }) {
    _cancelRetry();
    _expiryTimer?.cancel();
    _expiryTimer = null;
    // Bỏ response đang bay
    _requestId++;
    emit(
      state.copyWith(
        status: status,
        nextCheckDelay: () => null,
        paymentStatus: paymentStatus == null ? null : () => paymentStatus,
      ),
    );
  }

  void _cancelRetry() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _retryPending = false;
  }

  @override
  Future<void> close() {
    _cancelRetry();
    _expiryTimer?.cancel();
    return super.close();
  }
}
