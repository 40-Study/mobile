import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/family_link_model.dart';

enum ParentLinkStatus { initial, loading, success, failure }

enum ParentLinkSubmitStatus { idle, inProgress, success, failure }

/// Lỗi validate form liên kết; UI map sang chuỗi l10n.
enum ParentLinkValidationError {
  emailRequired,
  emailInvalid,
  relationshipRequired,
  dobRequired,
  messageTooLong,
}

/// Loại thông báo one-shot; UI map sang chuỗi l10n.
enum ParentLinkNoticeKind {
  requestSent,
  requestCancelled,
  cancelFailed,
  childUnlinked,
  unlinkFailed,
  resendFailed,
  // Yêu cầu cũ (trước khi bắt buộc ngày sinh) không gửi lại được, cần gửi mới
  resendNeedsDob,
}

/// Thông báo one-shot cho SnackBar; [id] tăng dần để state luôn khác nhau.
@immutable
class ParentLinkNotice extends Equatable {
  const ParentLinkNotice({required this.id, required this.kind, this.failure});

  final int id;
  final ParentLinkNoticeKind kind;

  /// Lỗi backend kèm theo khi [kind] là loại thất bại.
  final Failure? failure;

  bool get isError =>
      kind == ParentLinkNoticeKind.cancelFailed ||
      kind == ParentLinkNoticeKind.unlinkFailed ||
      kind == ParentLinkNoticeKind.resendFailed ||
      kind == ParentLinkNoticeKind.resendNeedsDob;

  @override
  List<Object?> get props => [id, kind, failure];
}

@immutable
class ParentLinkState extends Equatable {
  const ParentLinkState({
    this.status = ParentLinkStatus.initial,
    this.sentRequests = const [],
    this.loadFailure,
    this.submitStatus = ParentLinkSubmitStatus.idle,
    this.submitValidationError,
    this.submitFailure,
    this.cancellingRequestId,
    this.unlinkingChildId,
    this.resendingRequestId,
    this.childrenSyncSeq = 0,
    this.notice,
  });

  final ParentLinkStatus status;
  final List<ParentLinkRequestModel> sentRequests;
  final Failure? loadFailure;
  final ParentLinkSubmitStatus submitStatus;

  /// Lỗi validate khi gửi yêu cầu, hiện inline dưới form.
  final ParentLinkValidationError? submitValidationError;

  /// Lỗi backend khi gửi yêu cầu, hiện inline dưới form.
  final Failure? submitFailure;

  bool get hasLoadError => loadFailure != null;

  bool get hasSubmitError =>
      submitValidationError != null || submitFailure != null;
  final String? cancellingRequestId;
  final String? unlinkingChildId;

  /// Yêu cầu bị từ chối/đã huỷ đang được gửi lại.
  final String? resendingRequestId;

  /// Tăng khi danh sách con local đã cũ → UI reload `/me/children` từ server.
  final int childrenSyncSeq;
  final ParentLinkNotice? notice;

  bool get isSubmitting => submitStatus == ParentLinkSubmitStatus.inProgress;

  // Một thao tác ghi tại một thời điểm
  bool get isBusy =>
      isSubmitting ||
      cancellingRequestId != null ||
      unlinkingChildId != null ||
      resendingRequestId != null;

  ParentLinkState copyWith({
    ParentLinkStatus? status,
    List<ParentLinkRequestModel>? sentRequests,
    Failure? Function()? loadFailure,
    ParentLinkSubmitStatus? submitStatus,
    ParentLinkValidationError? Function()? submitValidationError,
    Failure? Function()? submitFailure,
    String? Function()? cancellingRequestId,
    String? Function()? unlinkingChildId,
    String? Function()? resendingRequestId,
    int? childrenSyncSeq,
    ParentLinkNotice? Function()? notice,
  }) {
    return ParentLinkState(
      status: status ?? this.status,
      sentRequests: sentRequests != null
          ? List.of(sentRequests)
          : this.sentRequests,
      loadFailure: loadFailure != null ? loadFailure() : this.loadFailure,
      submitStatus: submitStatus ?? this.submitStatus,
      submitValidationError: submitValidationError != null
          ? submitValidationError()
          : this.submitValidationError,
      submitFailure: submitFailure != null
          ? submitFailure()
          : this.submitFailure,
      cancellingRequestId: cancellingRequestId != null
          ? cancellingRequestId()
          : this.cancellingRequestId,
      unlinkingChildId: unlinkingChildId != null
          ? unlinkingChildId()
          : this.unlinkingChildId,
      resendingRequestId: resendingRequestId != null
          ? resendingRequestId()
          : this.resendingRequestId,
      childrenSyncSeq: childrenSyncSeq ?? this.childrenSyncSeq,
      notice: notice != null ? notice() : this.notice,
    );
  }

  @override
  List<Object?> get props => [
    status,
    sentRequests,
    loadFailure,
    submitStatus,
    submitValidationError,
    submitFailure,
    cancellingRequestId,
    unlinkingChildId,
    resendingRequestId,
    childrenSyncSeq,
    notice,
  ];
}
