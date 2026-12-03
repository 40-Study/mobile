import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

enum DeleteAccountStatus { initial, submitting, success, failure }

/// Lý do lỗi để UI map sang câu l10n (không giữ message server).
enum DeleteAccountError {
  wrongPassword,
  hasBalance,
  network,
  sessionExpired,
  unknown,
}

@immutable
class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    this.status = DeleteAccountStatus.initial,
    this.error,
  });

  final DeleteAccountStatus status;
  final DeleteAccountError? error;

  bool get isSubmitting => status == DeleteAccountStatus.submitting;

  @override
  List<Object?> get props => [status, error];
}
