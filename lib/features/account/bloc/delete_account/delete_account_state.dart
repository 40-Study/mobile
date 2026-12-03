import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

enum DeleteAccountStatus { initial, submitting, success, failure }

/// Cách xác minh chủ tài khoản khi xoá (auth_service_account.go DeleteAccount).
enum DeleteAccountMethod { password, otp }

/// Trạng thái gửi OTP xoá tài khoản qua email.
enum DeleteOtpStatus { idle, sending, sent }

/// Lý do lỗi để UI map sang câu l10n (không giữ message server).
enum DeleteAccountError {
  wrongPassword,
  passwordRequired,
  otpRequired,
  invalidOtp,
  otpExpired,
  otpTooManyAttempts,
  otpRateLimited,
  otpUnavailable,
  hasPassword,
  hasBalance,
  network,
  sessionExpired,
  unknown,
}

/// Không chứa mật khẩu/OTP: talker log toàn bộ state.
@immutable
class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    this.status = DeleteAccountStatus.initial,
    this.error,
    this.method,
    this.otpStatus = DeleteOtpStatus.idle,
    this.otpExpiresInSeconds,
  });

  final DeleteAccountStatus status;
  final DeleteAccountError? error;

  /// Server báo cách xác minh khác `has_password` đang cache; null = theo user
  final DeleteAccountMethod? method;
  final DeleteOtpStatus otpStatus;
  final int? otpExpiresInSeconds;

  bool get isSubmitting => status == DeleteAccountStatus.submitting;
  bool get isSendingOtp => otpStatus == DeleteOtpStatus.sending;

  DeleteAccountState copyWith({
    DeleteAccountStatus? status,
    DeleteAccountError? error,
    bool clearError = false,
    DeleteAccountMethod? method,
    DeleteOtpStatus? otpStatus,
    int? otpExpiresInSeconds,
  }) => DeleteAccountState(
    status: status ?? this.status,
    error: clearError ? null : error ?? this.error,
    method: method ?? this.method,
    otpStatus: otpStatus ?? this.otpStatus,
    otpExpiresInSeconds: otpExpiresInSeconds ?? this.otpExpiresInSeconds,
  );

  @override
  List<Object?> get props => [
    status,
    error,
    method,
    otpStatus,
    otpExpiresInSeconds,
  ];
}
