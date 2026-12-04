import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_state.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/models/family_link_model.dart';

class ParentLinkCubit extends Cubit<ParentLinkState> {
  ParentLinkCubit(this._repository) : super(const ParentLinkState());

  final ParentLinkRepository _repository;
  int _noticeSeq = 0;
  // Bỏ response GET cũ khi có lần load mới hơn
  int _loadSeq = 0;

  Future<void> loadSentRequests() async {
    final seq = ++_loadSeq;
    // Giữ list cũ khi refresh, chỉ loading lần đầu
    if (state.status != ParentLinkStatus.success) {
      emit(
        state.copyWith(
          status: ParentLinkStatus.loading,
          loadFailure: () => null,
        ),
      );
    }
    final result = await _repository.getSentRequests();
    if (isClosed || seq != _loadSeq) return;
    result.when(
      success: (requests) => emit(
        state.copyWith(
          status: ParentLinkStatus.success,
          sentRequests: requests,
          loadFailure: () => null,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: state.status == ParentLinkStatus.success
              ? ParentLinkStatus.success
              : ParentLinkStatus.failure,
          loadFailure: () => failure,
        ),
      ),
    );
  }

  Future<void> submit({
    required String studentEmail,
    required String relationship,
    // YYYY-MM-DD; rỗng/null → lỗi validate dobRequired
    String? studentDateOfBirth,
    String? message,
    bool reloadSentRequests = true,
  }) async {
    // Prevent duplicate request khi đang gửi/hủy
    if (state.isBusy) return;

    final validationError = _validate(
      studentEmail,
      relationship,
      studentDateOfBirth,
      message,
    );
    if (validationError != null) {
      emit(
        state.copyWith(
          submitStatus: ParentLinkSubmitStatus.failure,
          submitValidationError: () => validationError,
          submitFailure: () => null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        submitStatus: ParentLinkSubmitStatus.inProgress,
        submitValidationError: () => null,
        submitFailure: () => null,
        notice: () => null,
      ),
    );

    final result = await _repository.createRequest(
      studentEmail: studentEmail.trim(),
      relationship: relationship,
      studentDateOfBirth: studentDateOfBirth!,
      message: message,
    );
    if (isClosed) return;

    final failure = result.errorOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          submitStatus: ParentLinkSubmitStatus.failure,
          submitFailure: () => failure,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        submitStatus: ParentLinkSubmitStatus.success,
        notice: () => _notice(ParentLinkNoticeKind.requestSent),
      ),
    );
    // Reload từ server, không tự chèn item local
    if (reloadSentRequests) await loadSentRequests();
  }

  Future<void> cancelRequest(String requestId) async {
    if (state.isBusy) return;

    emit(
      state.copyWith(cancellingRequestId: () => requestId, notice: () => null),
    );

    final result = await _repository.cancelRequest(requestId);
    if (isClosed) return;
    final failure = result.errorOrNull;

    emit(
      state.copyWith(
        cancellingRequestId: () => null,
        notice: () => failure == null
            ? _notice(ParentLinkNoticeKind.requestCancelled)
            : _notice(ParentLinkNoticeKind.cancelFailed, failure: failure),
      ),
    );

    // Success hoặc request đã bị xử lý ở nơi khác → sync lại list
    if (failure == null || familyLinkFailureIsStale(failure)) {
      await loadSentRequests();
    }
  }

  /// "Gửi lại" yêu cầu bị từ chối/đã huỷ: tạo yêu cầu mới cùng email + quan hệ.
  Future<void> resendRequest(ParentLinkRequestModel request) async {
    // Prevent duplicate request
    if (state.isBusy) return;
    // Gửi lại dùng đúng ngày sinh đã khai; yêu cầu cũ chưa có thì phải gửi mới
    final dob = request.studentDateOfBirth;
    if (!isValidFamilyLinkBirthDate(dob)) {
      emit(
        state.copyWith(
          notice: () => _notice(ParentLinkNoticeKind.resendNeedsDob),
        ),
      );
      return;
    }
    emit(
      state.copyWith(resendingRequestId: () => request.id, notice: () => null),
    );
    final message = request.message?.trim();
    final result = await _repository.createRequest(
      studentEmail: request.studentEmail.trim(),
      relationship: kFamilyLinkRelationships.contains(request.relationship)
          ? request.relationship
          : kFamilyLinkRelationships.first,
      studentDateOfBirth: dob!,
      message: message == null || message.isEmpty ? null : message,
    );
    if (isClosed) return;
    final failure = result.errorOrNull;
    emit(
      state.copyWith(
        resendingRequestId: () => null,
        notice: () => failure == null
            ? _notice(ParentLinkNoticeKind.requestSent)
            : _notice(ParentLinkNoticeKind.resendFailed, failure: failure),
      ),
    );
    // Thành công hoặc đã có yêu cầu chờ → sync list
    if (failure == null ||
        (failure is ServerFailure &&
            failure.code == FamilyLinkErrorCode.pendingExists)) {
      await loadSentRequests();
    }
  }

  Future<void> unlinkChild(String childId) async {
    // Prevent duplicate request khi đang có thao tác ghi khác
    if (state.isBusy) return;

    emit(state.copyWith(unlinkingChildId: () => childId, notice: () => null));

    final result = await _repository.unlinkChild(childId);
    // Route bị đóng giữa chừng (PopScope chặn back nhưng vẫn guard)
    if (isClosed) return;
    final failure = result.errorOrNull;
    // Chỉ reload khi server đã gỡ hoặc liên kết không còn active
    final shouldSync = failure == null || familyLinkFailureIsStale(failure);

    emit(
      state.copyWith(
        unlinkingChildId: () => null,
        childrenSyncSeq: shouldSync ? state.childrenSyncSeq + 1 : null,
        notice: () => failure == null
            ? _notice(ParentLinkNoticeKind.childUnlinked)
            : _notice(ParentLinkNoticeKind.unlinkFailed, failure: failure),
      ),
    );
  }

  ParentLinkValidationError? _validate(
    String email,
    String relationship,
    String? studentDateOfBirth,
    String? message,
  ) {
    if (email.trim().isEmpty) return ParentLinkValidationError.emailRequired;
    if (!isValidFamilyLinkEmail(email)) {
      return ParentLinkValidationError.emailInvalid;
    }
    if (!kFamilyLinkRelationships.contains(relationship)) {
      return ParentLinkValidationError.relationshipRequired;
    }
    if (!isValidFamilyLinkBirthDate(studentDateOfBirth)) {
      return ParentLinkValidationError.dobRequired;
    }
    if ((message?.trim().length ?? 0) > kFamilyLinkMessageMaxLength) {
      return ParentLinkValidationError.messageTooLong;
    }
    return null;
  }

  ParentLinkNotice _notice(ParentLinkNoticeKind kind, {Failure? failure}) =>
      ParentLinkNotice(id: ++_noticeSeq, kind: kind, failure: failure);
}
