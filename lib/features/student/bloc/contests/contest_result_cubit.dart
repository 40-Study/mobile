import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';

enum ContestResultStatus { initial, loading, success, failure }

@immutable
class ContestResultState extends Equatable {
  const ContestResultState({
    this.status = ContestResultStatus.initial,
    this.result,
    this.failure,
  });

  final ContestResultStatus status;
  final ContestMyResult? result;
  final Failure? failure;

  @override
  List<Object?> get props => [status, result, failure];
}

/// Kết quả của chính mình (`GET /contests/:id/my-result`).
class ContestResultCubit extends Cubit<ContestResultState> {
  ContestResultCubit(this._repository) : super(const ContestResultState());

  final ContestRepository _repository;
  String? _contestId;
  int _request = 0;

  Future<void> load(String contestId) async {
    // Chỉ giữ kết quả cũ khi refresh cùng cuộc thi
    final previous = contestId == _contestId ? state.result : null;
    _contestId = contestId;
    final request = ++_request;
    emit(
      ContestResultState(status: ContestResultStatus.loading, result: previous),
    );
    final result = await _repository.myResult(contestId);
    if (isClosed || request != _request) return;
    result.when(
      success: (value) => emit(
        ContestResultState(status: ContestResultStatus.success, result: value),
      ),
      // Refresh lỗi vẫn giữ kết quả đã tải, UI báo lỗi kèm nút thử lại
      failure: (failure) => emit(
        ContestResultState(
          status: ContestResultStatus.failure,
          result: state.result,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> retry() async {
    final id = _contestId;
    if (id == null || state.status == ContestResultStatus.loading) return;
    await load(id);
  }
}
