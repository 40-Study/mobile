import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/family_link_model.dart';

/// Loại notice, UI map sang l10n.
enum FamilyLinkNoticeType {
  accepted,
  rejected,
  unlinked,
  respondFailed,
  unlinkFailed,
  permissionsSaved,
  permissionsFailed,
}

/// Thông báo one-shot cho SnackBar; [id] tăng dần để state luôn khác nhau.
@immutable
class FamilyLinkNotice extends Equatable {
  const FamilyLinkNotice({required this.id, required this.type, this.failure});

  final int id;
  final FamilyLinkNoticeType type;

  /// Có khi thao tác lỗi, UI ưu tiên message theo failure
  final Failure? failure;

  bool get isError => failure != null;

  @override
  List<Object?> get props => [id, type, failure];
}

@immutable
sealed class FamilyLinkState extends Equatable {
  const FamilyLinkState();

  @override
  List<Object?> get props => [];
}

class FamilyLinkInitial extends FamilyLinkState {
  const FamilyLinkInitial();
}

class FamilyLinkLoading extends FamilyLinkState {
  const FamilyLinkLoading();
}

class FamilyLinkSuccess extends FamilyLinkState {
  const FamilyLinkSuccess({
    required this.pendingRequests,
    required this.linkedParents,
    this.respondingRequestId,
    this.unlinkingParentId,
    this.updatingParentId,
    this.pendingRequestsFailure,
    this.linkedParentsFailure,
    this.notice,
  });

  final List<ParentLinkRequestModel> pendingRequests;
  final List<LinkedParentModel> linkedParents;

  /// Request đang chờ server trả lời accept/reject.
  final String? respondingRequestId;

  /// Parent đang chờ server hủy liên kết.
  final String? unlinkingParentId;

  /// Parent đang chờ server lưu quyền xem.
  final String? updatingParentId;

  /// Lỗi tải riêng từng list; list giữ data cũ (hoặc rỗng) khi có lỗi.
  final Failure? pendingRequestsFailure;
  final Failure? linkedParentsFailure;
  final FamilyLinkNotice? notice;

  // Một thao tác ghi tại một thời điểm, khóa mọi nút ghi
  bool get isResponding =>
      respondingRequestId != null ||
      unlinkingParentId != null ||
      updatingParentId != null;

  @override
  List<Object?> get props => [
    pendingRequests,
    linkedParents,
    respondingRequestId,
    unlinkingParentId,
    updatingParentId,
    pendingRequestsFailure,
    linkedParentsFailure,
    notice,
  ];

  FamilyLinkSuccess copyWith({
    List<ParentLinkRequestModel>? pendingRequests,
    List<LinkedParentModel>? linkedParents,
    String? Function()? respondingRequestId,
    String? Function()? unlinkingParentId,
    String? Function()? updatingParentId,
    Failure? Function()? pendingRequestsFailure,
    Failure? Function()? linkedParentsFailure,
    FamilyLinkNotice? Function()? notice,
  }) {
    return FamilyLinkSuccess(
      pendingRequests: pendingRequests != null
          ? List.of(pendingRequests)
          : this.pendingRequests,
      linkedParents: linkedParents != null
          ? List.of(linkedParents)
          : this.linkedParents,
      respondingRequestId: respondingRequestId != null
          ? respondingRequestId()
          : this.respondingRequestId,
      unlinkingParentId: unlinkingParentId != null
          ? unlinkingParentId()
          : this.unlinkingParentId,
      updatingParentId: updatingParentId != null
          ? updatingParentId()
          : this.updatingParentId,
      pendingRequestsFailure: pendingRequestsFailure != null
          ? pendingRequestsFailure()
          : this.pendingRequestsFailure,
      linkedParentsFailure: linkedParentsFailure != null
          ? linkedParentsFailure()
          : this.linkedParentsFailure,
      notice: notice != null ? notice() : this.notice,
    );
  }
}

class FamilyLinkFailure extends FamilyLinkState {
  const FamilyLinkFailure(this.failure);
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
