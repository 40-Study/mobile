import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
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
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
  });

  final ParentChildLiveStatus status;
  final List<ParentChildLiveSession> sessions;

  /// id buổi live → id phiếu đánh giá (nếu có) để mở màn 25.
  final Map<String, String> evaluationBySession;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;

  ParentChildLiveState copyWith({
    ParentChildLiveStatus? status,
    List<ParentChildLiveSession>? sessions,
    Map<String, String>? evaluationBySession,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? Function()? failure,
  }) => ParentChildLiveState(
    status: status ?? this.status,
    sessions: sessions != null ? List.of(sessions) : this.sessions,
    evaluationBySession: evaluationBySession != null
        ? Map.of(evaluationBySession)
        : this.evaluationBySession,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    sessions,
    evaluationBySession,
    page,
    hasMore,
    loadingMore,
    failure,
  ];
}

/// Buổi live của con (màn 26); ghép phiếu đánh giá live theo id buổi.
/// Tải theo trang (`total`/`page`), phiếu tải cùng số trang với buổi.
class ParentChildLiveSessionsCubit extends Cubit<ParentChildLiveState> {
  ParentChildLiveSessionsCubit(
    this._repository, {
    required String childId,
    this.pageSize = 50,
  }) : _childId = childId,
       super(const ParentChildLiveState());

  final ParentChildSessionsRepository _repository;
  final String _childId;
  final int pageSize;
  int _requestId = 0;

  Future<void> load() async {
    final id = ++_requestId;
    emit(
      state.copyWith(
        status: state.sessions.isEmpty
            ? ParentChildLiveStatus.loading
            : state.status,
        loadingMore: false,
        failure: () => null,
      ),
    );
    final (sessions, links) = await _fetch(1);
    if (isClosed || id != _requestId) return;
    sessions.when(
      success: (p) => emit(
        state.copyWith(
          status: ParentChildLiveStatus.success,
          sessions: p.items,
          evaluationBySession: links,
          page: p.page,
          hasMore: p.hasMore,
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

  Future<void> loadMore() async {
    // Prevent duplicate request
    if (!state.hasMore ||
        state.loadingMore ||
        state.status != ParentChildLiveStatus.success) {
      return;
    }
    final id = _requestId;
    emit(state.copyWith(loadingMore: true, failure: () => null));
    final (sessions, links) = await _fetch(state.page + 1);
    if (isClosed || id != _requestId) return;
    sessions.when(
      success: (p) {
        final known = state.sessions.map((s) => s.id).toSet();
        emit(
          state.copyWith(
            sessions: [
              ...state.sessions,
              ...p.items.where((s) => !known.contains(s.id)),
            ],
            evaluationBySession: {...state.evaluationBySession, ...links},
            page: p.page,
            hasMore: p.hasMore,
            loadingMore: false,
          ),
        );
      },
      failure: (f) =>
          emit(state.copyWith(loadingMore: false, failure: () => f)),
    );
  }

  Future<(ApiResult<ParentLiveSessionPage>, Map<String, String>)> _fetch(
    int page,
  ) async {
    final (sessions, evals) = await (
      _repository.listLiveSessions(_childId, page: page, pageSize: pageSize),
      _repository.listEvaluations(
        _childId,
        page: page,
        pageSize: pageSize,
        source: ParentEvalSource.live,
      ),
    ).wait;
    // Phiếu đánh giá lỗi không chặn danh sách buổi
    final links = <String, String>{
      for (final e
          in evals.valueOrNull?.items ?? const <ParentSessionEvaluation>[])
        if (e.sourceSessionId.isNotEmpty) e.sourceSessionId: e.id,
    };
    return (sessions, links);
  }
}
