import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';

@immutable
class SubmissionResultState extends Equatable {
  const SubmissionResultState({
    required this.result,
    this.polling = false,
    this.timedOut = false,
    this.failure,
  });

  final CodeJudgeResult result;
  final bool polling;

  /// Hết lượt hỏi mà vẫn `pending` (máy chấm chậm / chấm tay).
  final bool timedOut;
  final Failure? failure;

  SubmissionResultState copyWith({
    CodeJudgeResult? result,
    bool? polling,
    bool? timedOut,
    Failure? Function()? failure,
  }) => SubmissionResultState(
    result: result ?? this.result,
    polling: polling ?? this.polling,
    timedOut: timedOut ?? this.timedOut,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [result, polling, timedOut, failure];
}

/// Bài tập lớp chấm nền: poll `GET /submissions/:id` có backoff tới khi có verdict.
class SubmissionResultCubit extends Cubit<SubmissionResultState> {
  SubmissionResultCubit(
    this._repo,
    CodeJudgeResult initial, {
    Future<void> Function(Duration)? delay,
  }) : _delay = delay ?? Future<void>.delayed,
       super(SubmissionResultState(result: initial));

  final CodeSubmissionRepository _repo;
  final Future<void> Function(Duration) _delay;

  /// ~60 giây tổng; dừng sớm khi có verdict.
  static const backoff = [1, 2, 2, 3, 3, 5, 5, 8, 10, 10, 12];

  Future<void> start() async {
    final id = state.result.id;
    if (state.result.verdict.isFinal || id == null || state.polling) return;
    emit(state.copyWith(polling: true, timedOut: false, failure: () => null));
    for (final seconds in backoff) {
      await _delay(Duration(seconds: seconds));
      if (isClosed) return;
      final res = await _repo.submission(id);
      if (isClosed) return;
      final next = res.valueOrNull;
      if (next != null) {
        emit(state.copyWith(result: next, failure: () => null));
        if (next.verdict.isFinal) {
          emit(state.copyWith(polling: false));
          return;
        }
      } else if (res.errorOrNull is! NetworkFailure) {
        // Lỗi không phải mạng → dừng, cho bấm thử lại
        emit(state.copyWith(polling: false, failure: () => res.errorOrNull));
        return;
      }
    }
    emit(state.copyWith(polling: false, timedOut: true));
  }
}
