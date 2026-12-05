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
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.evaluationPage = 0,
    this.evaluationHasMore = false,
    this.loadingEvaluations = false,
    this.evaluationFailure,
    this.failure,
  });

  final ParentChildLiveStatus status;
  final List<ParentChildLiveSession> sessions;

  /// id buổi live → id phiếu đánh giá (nếu có) để mở màn 25.
  final Map<String, String> evaluationBySession;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final int evaluationPage;
  final bool evaluationHasMore;
  final bool loadingEvaluations;
  final Failure? evaluationFailure;
  final Failure? failure;

  ParentChildLiveState copyWith({
    ParentChildLiveStatus? status,
    List<ParentChildLiveSession>? sessions,
    Map<String, String>? evaluationBySession,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    int? evaluationPage,
    bool? evaluationHasMore,
    bool? loadingEvaluations,
    Failure? Function()? evaluationFailure,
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
    evaluationPage: evaluationPage ?? this.evaluationPage,
    evaluationHasMore: evaluationHasMore ?? this.evaluationHasMore,
    loadingEvaluations: loadingEvaluations ?? this.loadingEvaluations,
    evaluationFailure: evaluationFailure != null
        ? evaluationFailure()
        : this.evaluationFailure,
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
    evaluationPage,
    evaluationHasMore,
    loadingEvaluations,
    evaluationFailure,
    failure,
  ];
}

/// Buổi live của con (màn 26); ghép phiếu đánh giá live theo id buổi.
/// Hai danh sách có thứ tự và tập lọc khác nhau nên phân trang độc lập.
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
  final _evaluationIds = <String>{};
  static const evaluationBatchPages = 5;

  Future<void> load() async {
    if (isClosed) return;
    final id = ++_requestId;
    emit(
      state.copyWith(
        status: state.sessions.isEmpty
            ? ParentChildLiveStatus.loading
            : state.status,
        loadingMore: false,
        // Khoá tra cứu đánh giá trong lúc trang buổi đầu đang refresh.
        loadingEvaluations: true,
        failure: () => null,
      ),
    );
    final sessions = await _repository.listLiveSessions(
      _childId,
      page: 1,
      pageSize: pageSize,
    );
    if (isClosed || id != _requestId) return;
    if (sessions.valueOrNull != null) _evaluationIds.clear();
    sessions.when(
      success: (p) => emit(
        state.copyWith(
          status: ParentChildLiveStatus.success,
          sessions: p.items,
          evaluationBySession: const {},
          evaluationPage: 0,
          evaluationHasMore: true,
          loadingEvaluations: false,
          evaluationFailure: () => null,
          page: p.page,
          hasMore: p.hasMore,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(
          status: state.sessions.isEmpty
              ? ParentChildLiveStatus.failure
              : ParentChildLiveStatus.success,
          loadingEvaluations: false,
          failure: () => f,
        ),
      ),
    );
    if (sessions.valueOrNull != null) await loadMoreEvaluations();
  }

  Future<void> loadMore() async {
    // Prevent duplicate request
    if (isClosed ||
        !state.hasMore ||
        state.loadingMore ||
        state.status != ParentChildLiveStatus.success) {
      return;
    }
    final id = _requestId;
    emit(state.copyWith(loadingMore: true, failure: () => null));
    final sessions = await _repository.listLiveSessions(
      _childId,
      page: state.page + 1,
      pageSize: pageSize,
    );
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

  /// Tối đa 5 trang/lượt; phần còn lại có nút tải tiếp riêng với danh sách buổi.
  Future<void> loadMoreEvaluations() async {
    if (isClosed || !state.evaluationHasMore || state.loadingEvaluations) {
      return;
    }
    final request = _requestId;
    final links = Map<String, String>.of(state.evaluationBySession);
    emit(
      state.copyWith(loadingEvaluations: true, evaluationFailure: () => null),
    );
    for (var batch = 0; batch < evaluationBatchPages; batch++) {
      if (isClosed || request != _requestId) return;
      final page = state.evaluationPage + 1;
      final result = await _repository.listEvaluations(
        _childId,
        page: page,
        pageSize: pageSize,
        source: ParentEvalSource.live,
      );
      if (isClosed || request != _requestId) return;
      final evaluations = result.valueOrNull;
      if (evaluations == null) {
        emit(
          state.copyWith(
            loadingEvaluations: false,
            evaluationFailure: () => result.errorOrNull,
          ),
        );
        return;
      }
      final fresh = evaluations.items
          .where((e) => !_evaluationIds.contains(e.id))
          .toList();
      if (evaluations.items.isNotEmpty && fresh.isEmpty) {
        // Server lặp lại trang: dừng và hiện lỗi để người dùng refresh.
        emit(
          state.copyWith(
            loadingEvaluations: false,
            evaluationHasMore: false,
            evaluationFailure: () =>
                const ServerFailure(code: 'EVALUATION_PAGE_REPEATED'),
          ),
        );
        return;
      }
      for (final evaluation in fresh) {
        _evaluationIds.add(evaluation.id);
        if (evaluation.sourceSessionId.isNotEmpty) {
          links.putIfAbsent(evaluation.sourceSessionId, () => evaluation.id);
        }
      }
      final more =
          evaluations.pageSize > 0 &&
          page * evaluations.pageSize < evaluations.total &&
          evaluations.items.isNotEmpty;
      emit(
        state.copyWith(
          evaluationBySession: links,
          evaluationPage: page,
          evaluationHasMore: more,
        ),
      );
      if (!more) break;
    }
    if (!isClosed && request == _requestId) {
      emit(state.copyWith(loadingEvaluations: false));
    }
  }
}
