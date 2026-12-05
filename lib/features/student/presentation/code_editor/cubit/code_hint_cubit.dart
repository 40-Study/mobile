import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/ai/code_hint_repository.dart';

/// Lý do sheet gợi ý không có nội dung để hiện.
enum CodeHintProblem { emptyCode, tooLong, busy }

@immutable
class CodeHintState extends Equatable {
  const CodeHintState({
    this.level = 1,
    this.hints = const {},
    this.loading = false,
    this.category,
    this.problem,
    this.failure,
  });

  final int level;

  /// Gợi ý đã nhận theo mức, giữ để chuyển qua lại không hỏi lại.
  final Map<int, String> hints;
  final bool loading;
  final CodeHintCategory? category;
  final CodeHintProblem? problem;
  final Failure? failure;

  String? get hint => hints[level];

  bool get canGoDeeper =>
      !loading && hint != null && level < CodeHintRequest.maxLevel;

  CodeHintState copyWith({
    int? level,
    Map<int, String>? hints,
    bool? loading,
    CodeHintCategory? Function()? category,
    CodeHintProblem? Function()? problem,
    Failure? Function()? failure,
  }) => CodeHintState(
    level: level ?? this.level,
    hints: hints ?? this.hints,
    loading: loading ?? this.loading,
    category: category != null ? category() : this.category,
    problem: problem != null ? problem() : this.problem,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    level,
    hints,
    loading,
    category,
    problem,
    failure,
  ];
}

/// Một lần mở sheet gợi ý: code chụp lúc mở, hỏi mức 1 trước, lên mức cao
/// hơn khi người học muốn.
class CodeHintCubit extends Cubit<CodeHintState> {
  CodeHintCubit(this._repo, this._request) : super(const CodeHintState());

  final CodeHintRepository _repo;

  /// Mẫu request (mức bị ghi đè theo mức đang chọn).
  final CodeHintRequest _request;

  int _seq = 0;

  Future<void> start() => select(1);

  Future<void> deeper() => select(state.level + 1);

  Future<void> retry() => select(state.level, force: true);

  Future<void> select(int level, {bool force = false}) async {
    if (level < 1 || level > CodeHintRequest.maxLevel) return;
    if (!force && state.hints.containsKey(level)) {
      emit(
        state.copyWith(
          level: level,
          loading: false,
          problem: () => null,
          failure: () => null,
        ),
      );
      return;
    }
    final code = _request.sourceCode;
    final problem = code.trim().isEmpty
        ? CodeHintProblem.emptyCode
        : code.runes.length > CodeHintRequest.maxSourceRunes
        ? CodeHintProblem.tooLong
        : null;
    if (problem != null) {
      emit(state.copyWith(level: level, problem: () => problem));
      return;
    }
    final seq = ++_seq;
    emit(
      state.copyWith(
        level: level,
        loading: true,
        problem: () => null,
        failure: () => null,
      ),
    );
    final res = await _repo.codeHint(_request.atLevel(level));
    if (isClosed || seq != _seq) return;
    res.when(
      success: (hint) => emit(
        state.copyWith(
          loading: false,
          category: () => hint.category ?? state.category,
          hints: hint.available ? {...state.hints, level: hint.hint!} : null,
          problem: () => hint.available ? null : CodeHintProblem.busy,
        ),
      ),
      failure: (f) => emit(state.copyWith(loading: false, failure: () => f)),
    );
  }
}
