import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';

enum ContestDetailStatus { initial, loading, success, failure }

@immutable
class ContestDetailState extends Equatable {
  const ContestDetailState({
    this.status = ContestDetailStatus.initial,
    this.detail,
    this.failure,
    this.joining = false,
    this.joinFailure,
  });

  final ContestDetailStatus status;
  final ContestDetail? detail;
  final Failure? failure;
  final bool joining;
  final Failure? joinFailure;

  ContestDetailState copyWith({
    ContestDetailStatus? status,
    ContestDetail? Function()? detail,
    Failure? Function()? failure,
    bool? joining,
    Failure? Function()? joinFailure,
  }) => ContestDetailState(
    status: status ?? this.status,
    detail: detail != null ? detail() : this.detail,
    failure: failure != null ? failure() : this.failure,
    joining: joining ?? this.joining,
    joinFailure: joinFailure != null ? joinFailure() : this.joinFailure,
  );

  @override
  List<Object?> get props => [status, detail, failure, joining, joinFailure];
}

class ContestDetailCubit extends Cubit<ContestDetailState> {
  ContestDetailCubit(this._repository) : super(const ContestDetailState());

  final ContestRepository _repository;

  String? _key;
  int _request = 0;

  /// [slugOrId]: slug hoặc id (UUID), vd từ thông báo/deep link.
  Future<void> load(String slugOrId) async {
    _key = slugOrId;
    final request = ++_request;
    // Giữ detail cũ khi refresh cùng cuộc thi (khớp slug hoặc id)
    final current = state.detail?.summary;
    final keep =
        current != null && (current.slug == slugOrId || current.id == slugOrId);
    emit(
      ContestDetailState(
        status: ContestDetailStatus.loading,
        detail: keep ? state.detail : null,
      ),
    );
    final result = await _repository.detail(slugOrId);
    if (isClosed || request != _request) return;
    result.when(
      success: (detail) => emit(
        ContestDetailState(status: ContestDetailStatus.success, detail: detail),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: ContestDetailStatus.failure,
          failure: () => failure,
        ),
      ),
    );
  }

  Future<void> refresh() async {
    final key = _key;
    if (key == null) return;
    await load(key);
  }

  /// Đăng ký; chặn bấm lặp, thành công thì tải lại để lấy viewer mới.
  Future<void> join() async {
    final detail = state.detail;
    if (detail == null || state.joining || !detail.canJoin) return;
    emit(state.copyWith(joining: true, joinFailure: () => null));
    final result = await _repository.join(detail.summary.id);
    if (isClosed) return;
    final failure = result.errorOrNull;
    // Đã đăng ký từ thiết bị khác → coi như thành công
    if (failure == null || failure.code == 'CONTEST_ALREADY_JOINED') {
      emit(state.copyWith(joining: false));
      await refresh();
      return;
    }
    emit(state.copyWith(joining: false, joinFailure: () => failure));
  }
}
