import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure({this.message, this.code});

  final String? message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

/// Nguyên nhân lỗi mạng để UI chọn câu l10n phù hợp.
enum NetworkFailureKind { connection, timeout, badCertificate }

final class NetworkFailure extends Failure {
  const NetworkFailure([String? message])
    : kind = NetworkFailureKind.connection,
      super(message: message ?? 'Không có kết nối mạng');

  const NetworkFailure.timeout([String? message])
    : kind = NetworkFailureKind.timeout,
      super(message: message);

  const NetworkFailure.badCertificate([String? message])
    : kind = NetworkFailureKind.badCertificate,
      super(message: message);

  final NetworkFailureKind kind;

  @override
  List<Object?> get props => [message, code, kind];
}

final class ServerFailure extends Failure {
  const ServerFailure({
    super.message,
    super.code,
    this.statusCode,
    this.errors,
    this.detail,
  });

  final int? statusCode;
  final List<ValidationError>? errors;

  /// Câu `error` thô (tiếng Anh cũ) để nhận diện lỗi chưa có mã riêng.
  /// Không hiện ra UI, không nằm trong props.
  final String? detail;

  @override
  List<Object?> get props => [message, code, statusCode, errors];
}

final class ValidationError extends Equatable {
  const ValidationError({required this.field, required this.message});

  final String field;
  final String message;

  @override
  List<Object?> get props => [field, message];
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([String? message])
    : super(message: message ?? 'Phiên đăng nhập hết hạn');
}

final class CacheFailure extends Failure {
  const CacheFailure([String? message]) : super(message: message);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([String? message])
    : super(message: message ?? 'Đã có lỗi xảy ra');
}
