import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';

/// loading → ready (có/không cảnh báo); blocked = buổi không xin được nữa
/// (đã bắt đầu, đã có đơn, lớp lưu trữ…) nên khoá nút gửi.
enum StudentAbsencePreviewStatus { loading, ready, blocked }

enum StudentAbsenceSubmitStatus { idle, submitting, success, failure }

@immutable
class StudentAbsenceFormState extends Equatable {
  const StudentAbsenceFormState({
    this.previewStatus = StudentAbsencePreviewStatus.loading,
    this.preview,
    this.stats,
    this.blockFailure,
    this.submitStatus = StudentAbsenceSubmitStatus.idle,
    this.submitFailure,
    this.created,
  });

  final StudentAbsencePreviewStatus previewStatus;
  final AbsencePreview? preview;

  /// Thống kê đang hiện: từ preview, hoặc từ 409 khi số liệu vừa đổi.
  final AbsenceStats? stats;

  /// Lý do khoá gửi (lỗi preview/gửi không thể thử lại).
  final Failure? blockFailure;
  final StudentAbsenceSubmitStatus submitStatus;
  final Failure? submitFailure;
  final AbsenceRequest? created;

  /// Đã hiện cảnh báo cho người dùng → gửi `confirm_warnings: true` và nút
  /// thành "Vẫn gửi đơn".
  bool get showsWarnings => stats?.hasWarnings ?? false;

  bool get isSubmitting =>
      submitStatus == StudentAbsenceSubmitStatus.submitting;

  bool get canSubmit =>
      previewStatus == StudentAbsencePreviewStatus.ready &&
      !isSubmitting &&
      submitStatus != StudentAbsenceSubmitStatus.success;

  StudentAbsenceFormState copyWith({
    StudentAbsencePreviewStatus? previewStatus,
    AbsencePreview? Function()? preview,
    AbsenceStats? Function()? stats,
    Failure? Function()? blockFailure,
    StudentAbsenceSubmitStatus? submitStatus,
    Failure? Function()? submitFailure,
    AbsenceRequest? Function()? created,
  }) => StudentAbsenceFormState(
    previewStatus: previewStatus ?? this.previewStatus,
    preview: preview == null ? this.preview : preview(),
    stats: stats == null ? this.stats : stats(),
    blockFailure: blockFailure == null ? this.blockFailure : blockFailure(),
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: submitFailure == null ? this.submitFailure : submitFailure(),
    created: created == null ? this.created : created(),
  );

  @override
  List<Object?> get props => [
    previewStatus,
    preview,
    stats,
    blockFailure,
    submitStatus,
    submitFailure,
    created,
  ];
}
