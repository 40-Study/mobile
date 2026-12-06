import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
// Meta theo convention Bloc hiện có, không thêm dependency.
// ignore: depend_on_referenced_packages
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_models.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_repository.dart';

enum SessionEvaluationsStatus { initial, loading, success, failure }

@immutable
class SessionEvaluationsState extends Equatable {
  const SessionEvaluationsState({
    this.status = SessionEvaluationsStatus.initial,
    this.items = const [],
    this.total = 0,
    this.summaryTotal = 0,
    this.avgOverallScore,
    this.page = 0,
    this.loadingMore = false,
    this.failure,
    this.moreFailure,
  });

  final SessionEvaluationsStatus status;
  final List<SessionEvaluationItem> items;
  final int total;
  final int summaryTotal;
  final double? avgOverallScore;
  final int page;
  final bool loadingMore;
  final Failure? failure;

  /// Lỗi khi tải thêm: giữ list cũ, chỉ hiện dòng thử lại cuối list.
  final Failure? moreFailure;

  bool get hasMore => items.length < total;

  @override
  List<Object?> get props => [
    status,
    List.of(items),
    total,
    summaryTotal,
    avgOverallScore,
    page,
    loadingMore,
    failure,
    moreFailure,
  ];

  @override
  String toString() =>
      'SessionEvaluationsState($status, ${items.length}/$total)';
}

class SessionEvaluationsCubit extends Cubit<SessionEvaluationsState> {
  SessionEvaluationsCubit(this._repository)
    : super(const SessionEvaluationsState());

  final SessionEvaluationRepository _repository;
  int _request = 0;

  Future<void> load() async {
    if (isClosed) return;
    final token = ++_request;
    emit(
      SessionEvaluationsState(
        status: SessionEvaluationsStatus.loading,
        items: state.items,
        total: state.total,
        summaryTotal: state.summaryTotal,
        avgOverallScore: state.avgOverallScore,
        page: state.page,
      ),
    );
    final result = await _repository.list();
    // Bỏ response cũ khi đã có request mới
    if (isClosed || token != _request) return;
    result.when(
      success: (page) => emit(
        SessionEvaluationsState(
          status: SessionEvaluationsStatus.success,
          items: page.items,
          total: page.total,
          summaryTotal: page.summaryTotal,
          avgOverallScore: page.avgOverallScore,
          page: 1,
        ),
      ),
      failure: (error) => emit(
        SessionEvaluationsState(
          status: SessionEvaluationsStatus.failure,
          failure: error,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    final s = state;
    if (isClosed ||
        s.status != SessionEvaluationsStatus.success ||
        s.loadingMore ||
        !s.hasMore) {
      return;
    }
    final token = ++_request;
    emit(_copy(s, loadingMore: true));
    final result = await _repository.list(page: s.page + 1);
    if (isClosed || token != _request) return;
    result.when(
      success: (page) {
        final seen = {for (final i in s.items) i.id};
        final items = [...s.items, ...page.items.where((i) => seen.add(i.id))];
        emit(
          SessionEvaluationsState(
            status: SessionEvaluationsStatus.success,
            items: items,
            // Trang rỗng: dừng phân trang tránh gọi lặp
            total: page.items.isEmpty ? items.length : page.total,
            summaryTotal: page.summaryTotal,
            avgOverallScore: page.avgOverallScore,
            page: s.page + 1,
          ),
        );
      },
      failure: (error) => emit(_copy(s, moreFailure: error)),
    );
  }

  SessionEvaluationsState _copy(
    SessionEvaluationsState s, {
    bool loadingMore = false,
    Failure? moreFailure,
  }) => SessionEvaluationsState(
    status: s.status,
    items: s.items,
    total: s.total,
    summaryTotal: s.summaryTotal,
    avgOverallScore: s.avgOverallScore,
    page: s.page,
    loadingMore: loadingMore,
    moreFailure: moreFailure,
  );
}
