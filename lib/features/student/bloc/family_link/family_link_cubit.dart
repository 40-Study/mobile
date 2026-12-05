import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/family_link/family_link_state.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/repository/student_repository.dart';

class FamilyLinkCubit extends Cubit<FamilyLinkState> {
  FamilyLinkCubit(this._repository) : super(const FamilyLinkInitial());

  final StudentRepository _repository;
  int _noticeSeq = 0;
  // Tăng mỗi lần GET/mutation mới → bỏ kết quả GET cũ về muộn
  int _loadSeq = 0;

  Future<void> load() async {
    final seq = ++_loadSeq;
    emit(const FamilyLinkLoading());
    final next = await _fetch();
    if (isClosed || seq != _loadSeq) return;
    emit(next);
  }

  Future<void> refresh() async {
    final current = state;
    // Pull-to-refresh giữ data cũ, không flash loading
    if (current is! FamilyLinkSuccess) return load();
    if (current.isResponding) return;
    final seq = ++_loadSeq;
    final next = await _fetch(previous: current);
    if (isClosed || seq != _loadSeq) return;
    emit(next);
  }

  Future<void> respondToRequest(
    String requestId, {
    required bool accept,
  }) async {
    final current = state;
    // Prevent duplicate request khi đang có thao tác ghi
    if (current is! FamilyLinkSuccess || current.isResponding) return;

    // Vô hiệu GET đang chạy để không mở khóa nút trước khi POST xong
    _loadSeq++;
    emit(
      current.copyWith(
        respondingRequestId: () => requestId,
        notice: () => null,
      ),
    );

    final result = await _repository.respondLinkRequest(
      requestId,
      accept: accept,
    );
    if (isClosed) return;

    final failure = result.errorOrNull;
    if (failure != null) {
      await _emitFailure(failure, FamilyLinkNoticeType.respondFailed);
      return;
    }

    // Chờ server xong mới reload, không update UI lạc quan
    await _emitReloaded(
      accept ? FamilyLinkNoticeType.accepted : FamilyLinkNoticeType.rejected,
    );
  }

  Future<void> unlinkParent(String parentId) async {
    final current = state;
    if (current is! FamilyLinkSuccess || current.isResponding) return;

    _loadSeq++;
    emit(
      current.copyWith(unlinkingParentId: () => parentId, notice: () => null),
    );

    final result = await _repository.unlinkParent(parentId);
    if (isClosed) return;

    final failure = result.errorOrNull;
    if (failure != null) {
      await _emitFailure(failure, FamilyLinkNoticeType.unlinkFailed);
      return;
    }

    // Backend cũng hủy request pending của cặp này → reload cả 2 list
    await _emitReloaded(FamilyLinkNoticeType.unlinked);
  }

  /// Lưu quyền xem của một phụ huynh; chỉ gửi cờ khác null, không có cờ
  /// nào thì không gọi server. Trả Failure để sheet báo lỗi tại chỗ và đặt lại
  /// công tắc; null = đã lưu (hoặc không có gì để lưu).
  Future<Failure?> updatePermissions(
    String parentId, {
    bool? canViewProgress,
    bool? canViewGrades,
    bool? canViewAttendance,
  }) async {
    final current = state;
    if (current is! FamilyLinkSuccess || current.isResponding) return null;
    if (canViewProgress == null &&
        canViewGrades == null &&
        canViewAttendance == null) {
      return null;
    }

    _loadSeq++;
    emit(
      current.copyWith(updatingParentId: () => parentId, notice: () => null),
    );

    final result = await _repository.updateParentPermissions(
      parentId,
      canViewProgress: canViewProgress,
      canViewGrades: canViewGrades,
      canViewAttendance: canViewAttendance,
    );
    if (isClosed) return null;

    final failure = result.errorOrNull;
    if (failure != null) {
      // Liên kết đã bị huỷ ở nơi khác → reload; lỗi khác giữ nguyên list
      if (familyLinkFailureIsStale(failure)) {
        await _emitReloaded(
          FamilyLinkNoticeType.permissionsFailed,
          failure: failure,
        );
        return failure;
      }
      final latest = state;
      if (latest is FamilyLinkSuccess) {
        emit(latest.copyWith(updatingParentId: () => null));
      }
      return failure;
    }

    // Thay đúng dòng phụ huynh bằng bản server trả, không reload cả màn
    final updated = result.valueOrNull!;
    final latest = state;
    if (latest is FamilyLinkSuccess) {
      emit(
        latest.copyWith(
          linkedParents: [
            for (final p in latest.linkedParents)
              p.id == parentId ? updated : p,
          ],
          updatingParentId: () => null,
          notice: () => _notice(FamilyLinkNoticeType.permissionsSaved),
        ),
      );
    }
    return null;
  }

  /// Fetch 2 list; list nào lỗi giữ data [previous] + Failure riêng.
  Future<FamilyLinkState> _fetch({FamilyLinkSuccess? previous}) async {
    final (requestsResult, parentsResult) = await (
      _repository.getIncomingLinkRequests(),
      _repository.getLinkedParents(),
    ).wait;

    final requestsFailure = requestsResult.errorOrNull;
    final parentsFailure = parentsResult.errorOrNull;
    if (previous == null && requestsFailure != null && parentsFailure != null) {
      return FamilyLinkFailure(requestsFailure);
    }

    return FamilyLinkSuccess(
      pendingRequests:
          requestsResult.valueOrNull ?? previous?.pendingRequests ?? const [],
      linkedParents:
          parentsResult.valueOrNull ?? previous?.linkedParents ?? const [],
      pendingRequestsFailure: requestsFailure,
      linkedParentsFailure: parentsFailure,
    );
  }

  // Reload sau mutation; khóa ghi giữ tới khi emit kết quả reload
  Future<void> _emitReloaded(
    FamilyLinkNoticeType type, {
    Failure? failure,
  }) async {
    final current = state;
    final seq = ++_loadSeq;
    final next = await _fetch(
      previous: current is FamilyLinkSuccess ? current : null,
    );
    if (isClosed || seq != _loadSeq) return;
    emit(
      next is FamilyLinkSuccess
          ? next.copyWith(notice: () => _notice(type, failure: failure))
          : next,
    );
  }

  Future<void> _emitFailure(Failure failure, FamilyLinkNoticeType type) async {
    // Request đã bị xử lý/hủy ở nơi khác → reload để list khớp server
    if (familyLinkFailureIsStale(failure)) {
      await _emitReloaded(type, failure: failure);
      return;
    }
    final current = state;
    if (current is! FamilyLinkSuccess) return;
    emit(
      current.copyWith(
        respondingRequestId: () => null,
        unlinkingParentId: () => null,
        updatingParentId: () => null,
        notice: () => _notice(type, failure: failure),
      ),
    );
  }

  FamilyLinkNotice _notice(FamilyLinkNoticeType type, {Failure? failure}) =>
      FamilyLinkNotice(id: ++_noticeSeq, type: type, failure: failure);
}
