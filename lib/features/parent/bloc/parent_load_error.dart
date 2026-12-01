import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';

/// Loại lỗi tải dữ liệu Parent; UI map sang câu l10n.
enum ParentLoadErrorKind { timeout, failure, network, unauthorized, unknown }

class ParentLoadError extends Equatable {
  const ParentLoadError(this.kind, [this.message]);

  // Phân loại lỗi, giữ message server của Failure để hiển thị nguyên văn
  factory ParentLoadError.from(Object error) {
    if (error is TimeoutException) {
      return const ParentLoadError(ParentLoadErrorKind.timeout);
    }
    if (error is Failure) {
      return ParentLoadError(ParentLoadErrorKind.failure, error.message);
    }
    final text = error.toString();
    if (text.contains('SocketException') ||
        text.contains('kết nối') ||
        text.contains('Failed host lookup')) {
      return const ParentLoadError(ParentLoadErrorKind.network);
    }
    if (text.contains('401') || text.contains('Unauthorized')) {
      return const ParentLoadError(ParentLoadErrorKind.unauthorized);
    }
    return const ParentLoadError(ParentLoadErrorKind.unknown);
  }

  final ParentLoadErrorKind kind;
  final String? message;

  @override
  List<Object?> get props => [kind, message];
}
