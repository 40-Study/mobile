import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_session.dart';

import 'student_payment_qr_state.dart';

export 'student_payment_qr_state.dart';

/// Seam tạo Timer — test truyền fake để bắn callback thủ công
typedef StudentPaymentTimerFactory =
    Timer Function(Duration delay, void Function() callback);

/// Màn QR học viên: tạo phiên, "Tôi đã chuyển" → kiểm tra, rồi backoff
/// 15/30/60s tối đa 5 lần, chỉ khi foreground.
/// KHÔNG poll đều: mỗi lần kiểm tra backend phải đăng nhập MB Bank.
class StudentPaymentQrCubit extends Cubit<StudentPaymentQrState> {
  StudentPaymentQrCubit(
    this._session, {
    DateTime Function()? clock,
    StudentPaymentTimerFactory? timerFactory,
  }) : _clock = clock ?? DateTime.now,
       _timerFactory = timerFactory ?? Timer.new,
       super(const StudentPaymentQrState());

  static const List<Duration> backoff = [
    Duration(seconds: 15),
    Duration(seconds: 30),
    Duration(seconds: 60),
    Duration(seconds: 60),
    Duration(seconds: 60),
  ];

  /// Trần số lần bấm kiểm tra mỗi lượt mở màn (gồm "Tôi đã chuyển")
  static const int maxManualChecks = 3;

  /// Khoảng chờ tối thiểu giữa 2 lần bấm kiểm tra
  static const Duration manualCooldown = Duration(seconds: 30);

  static const Set<String> _notPayableCodes = {
    'ERR_ORDER_NOT_PAYABLE',
    'ERR_PAYMENT_VERIFYING',
    'COURSE_NOT_FOR_SALE',
    'ERR_PARENT_CANNOT_PURCHASE',
    'ERR_NOT_FOUND',
    'ERR_VALIDATION',
  };

  final StudentPaymentSession _session;
  final DateTime Function() _clock;
  final StudentPaymentTimerFactory _timerFactory;

  int _requestId = 0;
  int _autoChecks = 0;
  int _manualChecks = 0;
  DateTime? _lastManualAt;
  bool _foreground = true;
  bool _retryPending = false;
  // User đã báo chuyển khoản → hết hạn thì coi là đang đối soát
  bool _reported = false;
  Timer? _retryTimer;
  Timer? _expiryTimer;

  Future<void> started() => _createIntent();

  Future<void> createRetried() async {
    if (state.status != StudentPaymentQrStatus.createFailure ||
        !state.canRetryCreate) {
      return;
    }
    await _createIntent();
  }

  Future<void> _createIntent() async {
    final requestId = ++_requestId;
    emit(
      state.copyWith(
        status: StudentPaymentQrStatus.creating,
        failure: () => null,
        canRetryCreate: true,
      ),
    );
    final result = await _session.start();
    if (isClosed || requestId != _requestId) return;
    result.when(
      success: (intent) {
        emit(
          state.copyWith(
            status: StudentPaymentQrStatus.waiting,
            intent: () => intent,
          ),
        );
        final expiresAt = intent.expiresAt;
        if (expiresAt != null) _armExpiry(expiresAt);
      },
      failure: (f) {
        final code = f.code;
        if (code == 'ERR_ORDER_ALREADY_PAID') {
          return _finish(StudentPaymentQrStatus.success);
        }
        if (code == 'ERR_ORDER_EXPIRED') {
          return _finish(StudentPaymentQrStatus.expired);
        }
        emit(
          state.copyWith(
            status: StudentPaymentQrStatus.createFailure,
            failure: () => f,
            canRetryCreate:
                !_notPayableCodes.contains(code) &&
                f is! UnauthorizedFailure &&
                code != 'VOUCHER_FIRST_ORDER_ONLY',
          ),
        );
      },
    );
  }

  /// "Tôi đã chuyển" / "Kiểm tra lại"
  Future<void> transferConfirmed() async {
    const allowed = {
      StudentPaymentQrStatus.waiting,
      StudentPaymentQrStatus.notFound,
      StudentPaymentQrStatus.exhausted,
      StudentPaymentQrStatus.checkFailure,
    };
    // Prevent duplicate request khi đang kiểm tra / đang huỷ
    if (!allowed.contains(state.status) || state.cancelling) return;
    // Kiểm tra lại: chờ lượt tự kiểm tra, cooldown + trần (mỗi lần gọi MB Bank)
    if (state.status != StudentPaymentQrStatus.waiting) {
      if (_retryTimer != null || _retryPending || !_manualAvailable) return;
    }
    _reported = true;
    _manualChecks++;
    _lastManualAt = _clock();
    await _check(manual: true);
  }

  bool get _manualAvailable {
    if (_manualChecks >= maxManualChecks) return false;
    final last = _lastManualAt;
    return last == null || !_clock().isBefore(last.add(manualCooldown));
  }

  // Mốc được bấm lại (null = bấm được ngay / hết lượt)
  DateTime? get _manualAvailableAt {
    final last = _lastManualAt;
    if (last == null || _manualChecks >= maxManualChecks) return null;
    final at = last.add(manualCooldown);
    return at.isAfter(_clock()) ? at : null;
  }

  // Trạng thái chờ bấm lại (exhausted / checkFailure)
  StudentPaymentQrState _idleState(
    StudentPaymentQrStatus status, {
    Failure? failure,
  }) => state.copyWith(
    status: status,
    failure: () => failure,
    nextCheckDelay: () => null,
    nextCheckAt: () => _manualAvailableAt,
    canRecheck: _manualChecks < maxManualChecks,
  );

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
      _onExpired();
      return;
    }
    if (_retryPending) {
      _retryPending = false;
      _scheduleRetry();
    }
  }

  /// Huỷ đơn từ menu ⋯
  Future<void> cancelRequested() async {
    if (!_session.cancellable || state.cancelling || state.isFinal) return;
    if (state.status == StudentPaymentQrStatus.checking) return;
    emit(state.copyWith(cancelling: true, cancelFailure: () => null));
    final result = await _session.cancel();
    if (isClosed || state.isFinal) return;
    result.when(
      success: (_) => _finish(StudentPaymentQrStatus.cancelled),
      failure: (f) {
        if (f.code == 'ERR_ORDER_ALREADY_PAID') {
          return _finish(StudentPaymentQrStatus.success);
        }
        emit(state.copyWith(cancelling: false, cancelFailure: () => f));
      },
    );
  }

  Future<void> _check({required bool manual}) async {
    final requestId = ++_requestId;
    emit(
      state.copyWith(
        status: StudentPaymentQrStatus.checking,
        nextCheckDelay: () => null,
        nextCheckAt: () => null,
        failure: () => null,
      ),
    );
    final result = await _session.check(manual: manual);
    if (isClosed || requestId != _requestId || state.isFinal) return;
    result.when(
      success: (check) {
        switch (check.outcome) {
          case StudentPaymentOutcome.paid:
            return _finish(StudentPaymentQrStatus.success, check: check);
          case StudentPaymentOutcome.expired:
            return _finish(
              check.reconciling
                  ? StudentPaymentQrStatus.processing
                  : StudentPaymentQrStatus.expired,
              check: check,
            );
          case StudentPaymentOutcome.cancelled:
            return _finish(StudentPaymentQrStatus.cancelled, check: check);
          case StudentPaymentOutcome.failed:
            return _finish(StudentPaymentQrStatus.failed, check: check);
          case StudentPaymentOutcome.waiting:
            emit(state.copyWith(lastCheck: () => check));
            _scheduleRetry();
        }
      },
      failure: (f) {
        if (manual) {
          emit(_idleState(StudentPaymentQrStatus.checkFailure, failure: f));
          return;
        }
        // Lượt tự kiểm tra lỗi thì lặng lẽ sang lượt sau
        _scheduleRetry();
      },
    );
  }

  void _scheduleRetry() {
    if (_autoChecks >= backoff.length) {
      emit(_idleState(StudentPaymentQrStatus.exhausted));
      return;
    }
    final delay = backoff[_autoChecks];
    emit(
      state.copyWith(
        status: StudentPaymentQrStatus.notFound,
        nextCheckDelay: () => delay,
        nextCheckAt: () => _clock().add(delay),
        canRecheck: false,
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
      _onExpired();
      return;
    }
    _expiryTimer = _timerFactory(left, () {
      _expiryTimer = null;
      if (isClosed || state.isFinal) return;
      _onExpired();
    });
  }

  // Đã báo chuyển thì tiền có thể đang về → "đang xác nhận" thay vì hết hạn
  void _onExpired() => _finish(
    _reported
        ? StudentPaymentQrStatus.processing
        : StudentPaymentQrStatus.expired,
  );

  void _finish(StudentPaymentQrStatus status, {StudentPaymentCheck? check}) {
    _cancelRetry();
    _expiryTimer?.cancel();
    _expiryTimer = null;
    // Bỏ response đang bay
    _requestId++;
    emit(
      state.copyWith(
        status: status,
        nextCheckDelay: () => null,
        cancelling: false,
        lastCheck: check == null ? null : () => check,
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
