import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';

enum ParentSessionEvaluationsStatus { initial, loading, success, failure }

@immutable
class ParentSessionEvaluationsState extends Equatable {
  const ParentSessionEvaluationsState({
    this.status = ParentSessionEvaluationsStatus.initial,
    this.items = const [],
    this.summary = const ParentEvalSummary(),
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
  });

  final ParentSessionEvaluationsStatus status;
  final List<ParentSessionEvaluation> items;
  final ParentEvalSummary summary;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  /// Lỗi gần nhất; còn list cũ thì UI chỉ báo nhẹ.
  final Failure? failure;

  ParentSessionEvaluationsState copyWith({
    ParentSessionEvaluationsStatus? status,
    List<ParentSessionEvaluation>? items,
    ParentEvalSummary? summary,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? Function()? failure,
  }) => ParentSessionEvaluationsState(
    status: status ?? this.status,
    items: items != null ? List.of(items) : this.items,
    summary: summary ?? this.summary,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    summary,
    page,
    hasMore,
    loadingMore,
    failure,
  ];
}

/// Danh sách đánh giá buổi học của một con (màn 24).
class ParentSessionEvaluationsCubit
    extends Cubit<ParentSessionEvaluationsState> {
  ParentSessionEvaluationsCubit(
    this._repository, {
    required String childId,
    this.pageSize = 20,
  }) : _childId = childId,
       super(const ParentSessionEvaluationsState());

  final ParentChildSessionsRepository _repository;
  final String _childId;
  final int pageSize;
  int _requestId = 0;

  Future<void> load() async {
    final id = ++_requestId;
    emit(
      state.copyWith(
        status: state.items.isEmpty
            ? ParentSessionEvaluationsStatus.loading
            : state.status,
        loadingMore: false,
        failure: () => null,
      ),
    );
    final result = await _repository.listEvaluations(
      _childId,
      pageSize: pageSize,
    );
    // Bỏ response cũ khi đã có lần load mới hơn
    if (isClosed || id != _requestId) return;
    result.when(
      success: (page) => emit(
        state.copyWith(
          status: ParentSessionEvaluationsStatus.success,
          items: page.items,
          summary: page.summary,
          page: page.page,
          hasMore: page.hasMore,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(
          status: state.items.isEmpty
              ? ParentSessionEvaluationsStatus.failure
              : ParentSessionEvaluationsStatus.success,
          failure: () => f,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    // Prevent duplicate request
    if (!state.hasMore ||
        state.loadingMore ||
        state.status != ParentSessionEvaluationsStatus.success) {
      return;
    }
    final id = _requestId;
    emit(state.copyWith(loadingMore: true, failure: () => null));
    final result = await _repository.listEvaluations(
      _childId,
      page: state.page + 1,
      pageSize: pageSize,
    );
    if (isClosed || id != _requestId) return;
    result.when(
      success: (page) {
        final known = state.items.map((e) => e.id).toSet();
        emit(
          state.copyWith(
            items: [
              ...state.items,
              ...page.items.where((e) => !known.contains(e.id)),
            ],
            summary: page.summary,
            page: page.page,
            hasMore: page.hasMore,
            loadingMore: false,
          ),
        );
      },
      failure: (f) =>
          emit(state.copyWith(loadingMore: false, failure: () => f)),
    );
  }

  /// Mở chi tiết = backend đánh dấu đã xem; cập nhật local để bỏ chấm.
  void evaluationViewed(String evalId, {DateTime? at}) {
    final index = state.items.indexWhere((e) => e.id == evalId);
    if (index < 0 || !state.items[index].isUnread) return;
    final items = List.of(state.items)
      ..[index] = state.items[index].markedViewed(at ?? DateTime.now());
    final s = state.summary;
    emit(
      state.copyWith(
        items: items,
        summary: ParentEvalSummary(
          total: s.total,
          avgOverallScore: s.avgOverallScore,
          needsAttentionCount: s.needsAttentionCount,
          unreadCount: s.unreadCount > 0 ? s.unreadCount - 1 : 0,
        ),
      ),
    );
  }
}
