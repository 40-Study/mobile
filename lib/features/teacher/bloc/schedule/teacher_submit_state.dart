import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';

enum TeacherSubmitStatus { idle, submitting, success, failure }

/// Trạng thái gửi một lệnh (form/sheet): đang gửi, lỗi, kết quả.
@immutable
class TeacherSubmitState<R> extends Equatable {
  const TeacherSubmitState({
    this.status = TeacherSubmitStatus.idle,
    this.failure,
    this.result,
  });

  final TeacherSubmitStatus status;
  final Failure? failure;

  /// Kết quả lần gửi thành công (vd id vừa tạo).
  final R? result;

  bool get isSubmitting => status == TeacherSubmitStatus.submitting;
  bool get isSuccess => status == TeacherSubmitStatus.success;

  static TeacherSubmitState<R> submitting<R>() =>
      TeacherSubmitState<R>(status: TeacherSubmitStatus.submitting);

  @override
  List<Object?> get props => [status, failure, result];
}
