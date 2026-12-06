import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_submit_state.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';

export '../common/teacher_load_state.dart';
export 'teacher_submit_state.dart';

@immutable
class TeacherLeaveRequestsState extends Equatable {
  const TeacherLeaveRequestsState({
    this.mine = const TeacherLoadState<List<TeacherLeaveRequest>>(),
    this.review,
    this.cancel = const TeacherSubmitState<void>(),
  });

  /// Đơn xin nghỉ của chính GV.
  final TeacherLoadState<List<TeacherLeaveRequest>> mine;

  /// Đơn cần duyệt; null = ẩn tab (403/lỗi/chưa từng có đơn).
  final List<TeacherLeaveRequest>? review;

  /// Lệnh huỷ đơn gần nhất.
  final TeacherSubmitState<void> cancel;

  bool get busy => cancel.isSubmitting;

  TeacherLeaveRequestsState copyWith({
    TeacherLoadState<List<TeacherLeaveRequest>>? mine,
    List<TeacherLeaveRequest>? Function()? review,
    TeacherSubmitState<void>? cancel,
  }) => TeacherLeaveRequestsState(
    mine: mine ?? this.mine,
    review: review == null ? this.review : review(),
    cancel: cancel ?? this.cancel,
  );

  @override
  List<Object?> get props => [mine, review, cancel];
}

/// Đơn xin nghỉ: tab "Của tôi" (xem + huỷ đơn chờ) và tab "Cần duyệt" cho
/// người duyệt được.
class TeacherLeaveRequestsCubit extends Cubit<TeacherLeaveRequestsState> {
  TeacherLeaveRequestsCubit(this._requests)
    : super(const TeacherLeaveRequestsState());

  final TeacherRequestsRepository _requests;
  int _mineSeq = 0;
  int _reviewSeq = 0;

  /// Tải lần đầu: đơn của tôi + đơn cần duyệt.
  Future<void> load() async {
    await Future.wait([_loadMine(keepData: false), loadReview()]);
  }

  /// Kéo để làm mới.
  Future<void> refresh() async {
    await Future.wait([_loadMine(keepData: true), loadReview()]);
  }

  /// Tải lại đơn của tôi (giữ danh sách đang hiện).
  Future<void> refreshMine() => _loadMine(keepData: true);

  /// Thử lại sau lỗi tải đơn của tôi.
  Future<void> retryMine() => _loadMine(keepData: false);

  Future<void> _loadMine({required bool keepData}) async {
    if (isClosed) return;
    final seq = ++_mineSeq;
    final keep = keepData && state.mine.hasData;
    emit(
      state.copyWith(
        mine: TeacherLoadState<List<TeacherLeaveRequest>>(
          status: TeacherLoadStatus.loading,
          data: keep ? state.mine.data : null,
          hasData: keep,
        ),
      ),
    );
    final result = await _requests.leaveRequests();
    // Bỏ response cũ khi đã có lần tải mới hơn
    if (isClosed || seq != _mineSeq) return;
    emit(
      state.copyWith(
        mine: result.when(
          success: (rows) => TeacherLoadState<List<TeacherLeaveRequest>>(
            status: TeacherLoadStatus.success,
            data: rows,
            hasData: true,
          ),
          failure: (failure) => state.mine.copyWith(
            status: TeacherLoadStatus.failure,
            failure: () => failure,
          ),
        ),
      ),
    );
  }

  /// Đơn cần duyệt; lỗi (403 không phải người duyệt…) thì giữ nguyên.
  Future<void> loadReview() async {
    if (isClosed) return;
    final seq = ++_reviewSeq;
    final rows = (await _requests.leaveReviewRequests()).valueOrNull;
    if (isClosed || seq != _reviewSeq || rows == null) return;
    // Đã hiện thì giữ tab dù danh sách rỗng sau khi duyệt hết
    emit(
      state.copyWith(
        review: () => rows.isEmpty && state.review == null ? null : rows,
      ),
    );
  }

  /// Huỷ đơn chờ [id]; xong thì tải lại đơn của tôi.
  Future<void> cancel(String id) async {
    if (isClosed || state.busy) return;
    emit(state.copyWith(cancel: TeacherSubmitState.submitting<void>()));
    final result = await _requests.cancelLeaveRequest(id);
    if (isClosed) return;
    emit(
      state.copyWith(
        cancel: TeacherSubmitState<void>(
          status: result.isSuccess
              ? TeacherSubmitStatus.success
              : TeacherSubmitStatus.failure,
          failure: result.errorOrNull,
        ),
      ),
    );
    if (result.isSuccess) unawaited(_loadMine(keepData: true));
  }
}
