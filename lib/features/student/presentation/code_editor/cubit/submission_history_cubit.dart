import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';

enum SubmissionHistoryStatus { loading, success, failure }

@immutable
class SubmissionHistoryState extends Equatable {
  const SubmissionHistoryState({
    this.status = SubmissionHistoryStatus.loading,
    this.items = const [],
    this.failure,
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.moreFailure,
  });

  final SubmissionHistoryStatus status;

  /// Mới nhất trước (backend `created_at DESC`).
  final List<CodeJudgeResult> items;
  final Failure? failure;

  /// Trang đã tải (bài học phân trang; bài tập lớp tải một lần).
  final int page;
  final bool hasMore;
  final bool loadingMore;

  /// Lỗi khi tải trang kế; danh sách cũ vẫn giữ.
  final Failure? moreFailure;

  /// Điểm được tính: cao nhất trong các lần nộp đã chấm.
  int? get bestScore {
    int? best;
    for (final r in items) {
      if (!r.verdict.isFinal) continue;
      if (best == null || r.score > best) best = r.score;
    }
    return best;
  }

  @override
  List<Object?> get props => [
    status,
    items,
    failure,
    page,
    hasMore,
    loadingMore,
    moreFailure,
  ];
}

/// Lịch sử nộp theo nơi làm bài: bài tập lớp (một lần) hoặc bài học (phân
/// trang). Cuộc thi không có lịch sử.
class SubmissionHistoryCubit extends Cubit<SubmissionHistoryState> {
  SubmissionHistoryCubit(this._repo, this.target, {this.passPercentage})
    : super(const SubmissionHistoryState());

  final CodeSubmissionRepository _repo;
  final CodeTarget target;
  int _generation = 0;

  /// Ngưỡng đạt của bài học (tính [CodeJudgeResult.isPassed]).
  final int? passPercentage;

  Future<void> load() async {
    // Refresh vô hiệu cả trang đầu và trang kế đang chờ của lượt tải cũ.
    final generation = ++_generation;
    emit(SubmissionHistoryState(items: state.items));
    switch (target) {
      case AssignmentCodeTarget(:final assignmentId):
        final res = await _repo.history(assignmentId);
        if (isClosed || generation != _generation) return;
        res.when(
          success: (items) => emit(
            SubmissionHistoryState(
              status: SubmissionHistoryStatus.success,
              items: List.of(items),
            ),
          ),
          failure: _fail,
        );
      case LessonCodeTarget(:final exerciseId):
        final res = await _repo.lessonHistory(
          exerciseId,
          passPercentage: passPercentage,
        );
        if (isClosed || generation != _generation) return;
        res.when(
          success: (p) => emit(
            SubmissionHistoryState(
              status: SubmissionHistoryStatus.success,
              items: List.of(p.items),
              page: p.page,
              hasMore: p.hasMore && p.items.isNotEmpty,
            ),
          ),
          failure: _fail,
        );
      case ContestCodeTarget():
        emit(
          const SubmissionHistoryState(status: SubmissionHistoryStatus.success),
        );
    }
  }

  /// Tải trang kế (bài học); bỏ qua khi đang tải hoặc hết trang.
  Future<void> loadMore() async {
    final s = state;
    final t = target;
    if (t is! LessonCodeTarget ||
        s.status != SubmissionHistoryStatus.success ||
        !s.hasMore ||
        s.loadingMore) {
      return;
    }
    final generation = _generation;
    emit(_copy(s, loadingMore: true));
    final res = await _repo.lessonHistory(
      t.exerciseId,
      page: s.page + 1,
      passPercentage: passPercentage,
    );
    if (isClosed || generation != _generation) return;
    res.when(
      success: (p) {
        // Bài mới nộp chen đầu → trang sau lặp lại dòng cũ; lọc theo id
        final seen = {for (final r in state.items) r.id};
        final fresh = p.items.where((r) => r.id == null || seen.add(r.id));
        emit(
          SubmissionHistoryState(
            status: SubmissionHistoryStatus.success,
            items: [...state.items, ...fresh],
            page: p.page,
            hasMore: p.hasMore && p.items.isNotEmpty,
          ),
        );
      },
      failure: (f) => emit(_copy(state, loadingMore: false, moreFailure: f)),
    );
  }

  void _fail(Failure f) => emit(
    SubmissionHistoryState(
      status: SubmissionHistoryStatus.failure,
      items: state.items,
      failure: f,
    ),
  );

  static SubmissionHistoryState _copy(
    SubmissionHistoryState s, {
    required bool loadingMore,
    Failure? moreFailure,
  }) => SubmissionHistoryState(
    status: s.status,
    items: s.items,
    failure: s.failure,
    page: s.page,
    hasMore: s.hasMore,
    loadingMore: loadingMore,
    moreFailure: moreFailure,
  );
}
