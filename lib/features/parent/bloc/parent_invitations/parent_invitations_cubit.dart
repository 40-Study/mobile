import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/parent_invitation_model.dart';
import 'package:study/features/parent/repository/parent_invitation_repository.dart';
import 'package:study/features/student/data/family_link_errors.dart';

enum ParentInvitationsStatus { initial, loading, success, failure }

/// Kết quả phản hồi one-shot; [id] tăng dần để listener luôn nhận.
@immutable
class ParentInvitationNotice extends Equatable {
  const ParentInvitationNotice({
    required this.id,
    required this.accepted,
    this.failure,
  });

  final int id;
  final bool accepted;
  final Failure? failure;

  bool get isError => failure != null;

  @override
  List<Object?> get props => [id, accepted, failure];
}

@immutable
class ParentInvitationsState extends Equatable {
  const ParentInvitationsState({
    this.status = ParentInvitationsStatus.initial,
    this.invitations = const [],
    this.loadFailure,
    this.respondingId,
    this.respondingAccept = false,
    this.childrenSyncSeq = 0,
    this.notice,
  });

  final ParentInvitationsStatus status;
  final List<ParentInvitationModel> invitations;
  final Failure? loadFailure;
  final String? respondingId;

  /// Action đang chạy của [respondingId] để spinner đúng nút.
  final bool respondingAccept;

  /// Tăng khi chấp nhận xong → UI reload danh sách con.
  final int childrenSyncSeq;
  final ParentInvitationNotice? notice;

  bool get isBusy => respondingId != null;

  ParentInvitationsState copyWith({
    ParentInvitationsStatus? status,
    List<ParentInvitationModel>? invitations,
    Failure? Function()? loadFailure,
    String? Function()? respondingId,
    bool? respondingAccept,
    int? childrenSyncSeq,
    ParentInvitationNotice? Function()? notice,
  }) => ParentInvitationsState(
    status: status ?? this.status,
    invitations: invitations != null ? List.of(invitations) : this.invitations,
    loadFailure: loadFailure != null ? loadFailure() : this.loadFailure,
    respondingId: respondingId != null ? respondingId() : this.respondingId,
    respondingAccept: respondingAccept ?? this.respondingAccept,
    childrenSyncSeq: childrenSyncSeq ?? this.childrenSyncSeq,
    notice: notice != null ? notice() : this.notice,
  );

  @override
  List<Object?> get props => [
    status,
    invitations,
    loadFailure,
    respondingId,
    respondingAccept,
    childrenSyncSeq,
    notice,
  ];
}

/// Lời mời con gửi phụ huynh (web `PendingInvitationsCard`).
class ParentInvitationsCubit extends Cubit<ParentInvitationsState> {
  ParentInvitationsCubit(this._repository)
    : super(const ParentInvitationsState());

  final ParentInvitationRepository _repository;
  int _loadSeq = 0;
  int _noticeSeq = 0;

  Future<void> load() async {
    final seq = ++_loadSeq;
    // Giữ list cũ khi refresh
    if (state.status != ParentInvitationsStatus.success) {
      emit(
        state.copyWith(
          status: ParentInvitationsStatus.loading,
          loadFailure: () => null,
        ),
      );
    }
    final res = await _repository.getPending();
    if (isClosed || seq != _loadSeq) return;
    res.when(
      success: (list) => emit(
        state.copyWith(
          status: ParentInvitationsStatus.success,
          invitations: list,
          loadFailure: () => null,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(
          status: state.status == ParentInvitationsStatus.success
              ? ParentInvitationsStatus.success
              : ParentInvitationsStatus.failure,
          loadFailure: () => f,
        ),
      ),
    );
  }

  Future<void> respond(String invitationId, {required bool accept}) async {
    // Prevent duplicate request
    if (state.isBusy) return;
    emit(state.copyWith(respondingId: () => invitationId, notice: () => null));
    final res = await _repository.respond(invitationId, accept: accept);
    if (isClosed) return;
    final failure = res.errorOrNull;
    final ok = failure == null;
    // Huỷ GET đang bay để không trả lại item vừa xử lý
    if (ok) _loadSeq++;
    emit(
      state.copyWith(
        respondingId: () => null,
        // Bỏ item đã xử lý khỏi list local
        invitations: ok
            ? state.invitations.where((i) => i.id != invitationId).toList()
            : null,
        childrenSyncSeq: ok && accept ? state.childrenSyncSeq + 1 : null,
        notice: () => ParentInvitationNotice(
          id: ++_noticeSeq,
          accepted: accept,
          failure: failure,
        ),
      ),
    );
    // Lời mời hết hạn/đã xử lý nơi khác → sync lại
    if (!ok && (familyLinkFailureIsStale(failure) || _is4xx(failure))) {
      await load();
    }
  }

  bool _is4xx(Failure f) =>
      f is ServerFailure && (f.statusCode == 400 || f.statusCode == 404);
}
