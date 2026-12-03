import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';

enum StudentPaymentQrStatus {
  creating,
  createFailure,
  waiting,
  checking,
  notFound,
  exhausted,
  checkFailure,
  success,
  processing,
  expired,
  cancelled,
  failed,
}

@immutable
class StudentPaymentQrState extends Equatable {
  const StudentPaymentQrState({
    this.status = StudentPaymentQrStatus.creating,
    this.intent,
    this.failure,
    this.canRetryCreate = true,
    this.nextCheckDelay,
    this.nextCheckAt,
    this.canRecheck = true,
    this.lastCheck,
    this.cancelling = false,
    this.cancelFailure,
  });

  final StudentPaymentQrStatus status;
  final StudentPaymentIntent? intent;
  final Failure? failure;
  final bool canRetryCreate;
  final Duration? nextCheckDelay;

  /// Mốc tự kiểm tra kế tiếp / được bấm kiểm tra lại (cooldown)
  final DateTime? nextCheckAt;

  /// Còn lượt bấm kiểm tra lại không
  final bool canRecheck;
  final StudentPaymentCheck? lastCheck;
  final bool cancelling;
  final Failure? cancelFailure;

  bool get isFinal => const {
    StudentPaymentQrStatus.success,
    StudentPaymentQrStatus.processing,
    StudentPaymentQrStatus.expired,
    StudentPaymentQrStatus.cancelled,
    StudentPaymentQrStatus.failed,
  }.contains(status);

  StudentPaymentQrState copyWith({
    StudentPaymentQrStatus? status,
    StudentPaymentIntent? Function()? intent,
    Failure? Function()? failure,
    bool? canRetryCreate,
    Duration? Function()? nextCheckDelay,
    DateTime? Function()? nextCheckAt,
    bool? canRecheck,
    StudentPaymentCheck? Function()? lastCheck,
    bool? cancelling,
    Failure? Function()? cancelFailure,
  }) => StudentPaymentQrState(
    status: status ?? this.status,
    intent: intent == null ? this.intent : intent(),
    failure: failure == null ? this.failure : failure(),
    canRetryCreate: canRetryCreate ?? this.canRetryCreate,
    nextCheckDelay: nextCheckDelay == null
        ? this.nextCheckDelay
        : nextCheckDelay(),
    nextCheckAt: nextCheckAt == null ? this.nextCheckAt : nextCheckAt(),
    canRecheck: canRecheck ?? this.canRecheck,
    lastCheck: lastCheck == null ? this.lastCheck : lastCheck(),
    cancelling: cancelling ?? this.cancelling,
    cancelFailure: cancelFailure == null ? this.cancelFailure : cancelFailure(),
  );

  @override
  List<Object?> get props => [
    status,
    intent,
    failure,
    canRetryCreate,
    nextCheckDelay,
    nextCheckAt,
    canRecheck,
    lastCheck,
    cancelling,
    cancelFailure,
  ];
}
