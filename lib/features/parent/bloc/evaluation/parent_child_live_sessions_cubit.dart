import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/evaluation/parent_child_live_session_model.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';

enum ParentChildLiveStatus { initial, loading, success, failure }

@immutable
class ParentChildLiveState extends Equatable {
  const ParentChildLiveState({
    this.status = ParentChildLiveStatus.initial,
    this.sessions = const [],
    this.evaluationBySession = const {},
    this.failure,
  });

  final ParentChildLiveStatus status;
  final List<ParentChildLiveSession> sessions;

  /// id buổi live → id phiếu đánh giá (nếu có) để mở màn 25.
  final Map<String, String> evaluationBySession;
  final Failure? failure;

  ParentChildLiveState copyWith({
    ParentChildLiveStatus? status,
    List<ParentChildLiveSession>? sessions,
    Map<String, String>? evaluationBySession,
    Failure? Function()? failure,
  }) => ParentChildLiveState(
    status: status ?? this.status,
    sessions: sessions != null ? List.of(sessions) : this.sessions,
    evaluationBySession: evaluationBySession != null
        ? Map.of(evaluationBySession)
        : this.evaluationBySession,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [status, sessions, evaluationBySession, failure];
}

/// Buổi live của con (màn 26); ghép phiếu đánh giá live theo id buổi.
class ParentChildLiveSessionsCubit extends Cubit<ParentChildLiveState> {
  ParentChildLiveSessionsCubit(this._repository, {required String childId})
    : _childId = childId,
      super(const ParentChildLiveState());

  final ParentChildSessionsRepository _repository;
  final String _childId;
  int _requestId = 0;

  Future<void> load() async {
    final id = ++_requestId;
    emit(
      state.copyWith(
        status: state.sessions.isEmpty
            ? ParentChildLiveStatus.loading
            : state.status,
        failure: () => null,
      ),
    );
    final (sessions, evals) = await (
      _repository.listLiveSessions(_childId),
      _repository.listEvaluations(
        _childId,
        pageSize: 50,
        source: ParentEvalSource.live,
      ),
    ).wait;
    if (isClosed || id != _requestId) return;
    // Phiếu đánh giá lỗi không chặn danh sách buổi
    final links = <String, String>{
      for (final e
          in evals.valueOrNull?.items ?? const <ParentSessionEvaluation>[])
        if (e.sourceSessionId.isNotEmpty) e.sourceSessionId: e.id,
    };
    sessions.when(
      success: (list) => emit(
        state.copyWith(
          status: ParentChildLiveStatus.success,
          sessions: list,
          evaluationBySession: links,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(
          status: state.sessions.isEmpty
              ? ParentChildLiveStatus.failure
              : ParentChildLiveStatus.success,
          failure: () => f,
        ),
      ),
    );
  }
}
