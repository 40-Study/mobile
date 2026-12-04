import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';

enum ChildAbsenceFormStatus { initial, loading, ready, failure }

enum ChildAbsenceSubmitStatus { idle, submitting, success, failure }

@immutable
class ChildAbsenceFormState extends Equatable {
  const ChildAbsenceFormState({
    this.status = ChildAbsenceFormStatus.initial,
    this.sessions = const [],
    this.requestedSessionIds = const {},
    this.loadFailure,
    this.selectedSessionId,
    this.submitStatus = ChildAbsenceSubmitStatus.idle,
    this.submitFailure,
    this.created,
    this.stats,
  });

  final ChildAbsenceFormStatus status;

  /// Buổi sắp tới + buổi trong tuần chưa tới giờ bắt đầu.
  final List<AbsenceSessionOption> sessions;

  /// Buổi đã có đơn chờ duyệt/đã duyệt → khoá chọn.
  final Set<String> requestedSessionIds;
  final Failure? loadFailure;
  final String? selectedSessionId;
  final ChildAbsenceSubmitStatus submitStatus;
  final Failure? submitFailure;
  final AbsenceRequest? created;

  /// Thống kê vắng của buổi đang chọn (preview, hoặc 409 khi số liệu đổi).
  final AbsenceStats? stats;

  /// Đã hiện cảnh báo nghỉ nhiều → nút "Vẫn gửi đơn", gửi confirm_warnings.
  bool get showsWarnings => stats?.hasWarnings ?? false;

  bool get isSubmitting => submitStatus == ChildAbsenceSubmitStatus.submitting;

  ChildAbsenceFormState copyWith({
    ChildAbsenceFormStatus? status,
    List<AbsenceSessionOption>? sessions,
    Set<String>? requestedSessionIds,
    Failure? Function()? loadFailure,
    String? Function()? selectedSessionId,
    ChildAbsenceSubmitStatus? submitStatus,
    Failure? Function()? submitFailure,
    AbsenceRequest? Function()? created,
    AbsenceStats? Function()? stats,
  }) => ChildAbsenceFormState(
    status: status ?? this.status,
    sessions: sessions == null ? this.sessions : List.unmodifiable(sessions),
    requestedSessionIds: requestedSessionIds == null
        ? this.requestedSessionIds
        : Set.unmodifiable(requestedSessionIds),
    loadFailure: loadFailure == null ? this.loadFailure : loadFailure(),
    selectedSessionId: selectedSessionId == null
        ? this.selectedSessionId
        : selectedSessionId(),
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: submitFailure == null ? this.submitFailure : submitFailure(),
    created: created == null ? this.created : created(),
    stats: stats == null ? this.stats : stats(),
  );

  @override
  List<Object?> get props => [
    status,
    sessions,
    requestedSessionIds,
    loadFailure,
    selectedSessionId,
    submitStatus,
    submitFailure,
    created,
    stats,
  ];
}
