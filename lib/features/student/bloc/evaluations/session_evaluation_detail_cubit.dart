import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
// Meta theo convention Bloc hiện có, không thêm dependency.
// ignore: depend_on_referenced_packages
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_models.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_repository.dart';

enum SessionEvaluationDetailStatus { initial, loading, success, failure }

@immutable
class SessionEvaluationDetailState extends Equatable {
  const SessionEvaluationDetailState({
    this.status = SessionEvaluationDetailStatus.initial,
    this.detail,
    this.failure,
  });

  final SessionEvaluationDetailStatus status;
  final SessionEvaluationDetail? detail;
  final Failure? failure;

  @override
  List<Object?> get props => [status, detail, failure];

  @override
  String toString() => 'SessionEvaluationDetailState($status)';
}

class SessionEvaluationDetailCubit extends Cubit<SessionEvaluationDetailState> {
  SessionEvaluationDetailCubit(this._repository, this._id)
    : super(const SessionEvaluationDetailState());

  final SessionEvaluationRepository _repository;
  final String _id;
  int _request = 0;

  Future<void> load() async {
    if (isClosed) return;
    final token = ++_request;
    emit(
      SessionEvaluationDetailState(
        status: SessionEvaluationDetailStatus.loading,
        detail: state.detail,
      ),
    );
    final result = await _repository.detail(_id);
    if (isClosed || token != _request) return;
    result.when(
      success: (detail) => emit(
        SessionEvaluationDetailState(
          status: SessionEvaluationDetailStatus.success,
          detail: detail,
        ),
      ),
      failure: (error) => emit(
        SessionEvaluationDetailState(
          status: SessionEvaluationDetailStatus.failure,
          failure: error,
        ),
      ),
    );
  }
}
