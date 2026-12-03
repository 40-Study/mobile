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
  });

  final SubmissionHistoryStatus status;

  /// Mới nhất trước (backend `created_at DESC`).
  final List<CodeJudgeResult> items;
  final Failure? failure;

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
  List<Object?> get props => [status, items, failure];
}

class SubmissionHistoryCubit extends Cubit<SubmissionHistoryState> {
  SubmissionHistoryCubit(this._repo, this.assignmentId)
    : super(const SubmissionHistoryState());

  final CodeSubmissionRepository _repo;
  final String assignmentId;

  Future<void> load() async {
    emit(SubmissionHistoryState(items: state.items));
    final res = await _repo.history(assignmentId);
    if (isClosed) return;
    res.when(
      success: (items) => emit(
        SubmissionHistoryState(
          status: SubmissionHistoryStatus.success,
          items: List.of(items),
        ),
      ),
      failure: (f) => emit(
        SubmissionHistoryState(
          status: SubmissionHistoryStatus.failure,
          items: state.items,
          failure: f,
        ),
      ),
    );
  }
}
