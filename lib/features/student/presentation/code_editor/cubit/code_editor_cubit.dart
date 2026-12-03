import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:uuid/uuid.dart';

enum CodeEditorStatus { loading, ready, failure }

@immutable
class CodeEditorState extends Equatable {
  const CodeEditorState({
    this.status = CodeEditorStatus.loading,
    this.loadFailure,
    this.problem,
    this.language = '',
    this.code = '',
    this.codeVersion = 0,
    this.savedAt,
    this.running = false,
    this.runOutputs = const [],
    this.customOutput,
    this.runFailure,
    this.submitting = false,
    this.submitFailure,
    this.submitted,
    this.submitSeq = 0,
    this.submittedCode,
    this.lastResult,
  });

  final CodeEditorStatus status;
  final Failure? loadFailure;
  final CodeProblem? problem;
  final String language;

  /// Code nạp vào editor; chỉ đổi khi [codeVersion] tăng (nháp, lịch sử).
  final String code;
  final int codeVersion;
  final DateTime? savedAt;
  final bool running;
  final List<CodeRunOutput> runOutputs;
  final CodeRunOutput? customOutput;
  final Failure? runFailure;
  final bool submitting;
  final Failure? submitFailure;

  /// Kết quả nộp gần nhất; [submitSeq] tăng mỗi lần nộp xong để UI điều hướng.
  final CodeJudgeResult? submitted;
  final int submitSeq;
  final String? submittedCode;

  /// Bài học: lần nộp trước (từ server).
  final CodeJudgeResult? lastResult;

  bool get busy => running || submitting;

  CodeEditorState copyWith({
    CodeEditorStatus? status,
    Failure? Function()? loadFailure,
    CodeProblem? problem,
    String? language,
    String? code,
    int? codeVersion,
    DateTime? savedAt,
    bool? running,
    List<CodeRunOutput>? runOutputs,
    CodeRunOutput? Function()? customOutput,
    Failure? Function()? runFailure,
    bool? submitting,
    Failure? Function()? submitFailure,
    CodeJudgeResult? submitted,
    int? submitSeq,
    String? submittedCode,
    CodeJudgeResult? lastResult,
  }) => CodeEditorState(
    status: status ?? this.status,
    loadFailure: loadFailure != null ? loadFailure() : this.loadFailure,
    problem: problem ?? this.problem,
    language: language ?? this.language,
    code: code ?? this.code,
    codeVersion: codeVersion ?? this.codeVersion,
    savedAt: savedAt ?? this.savedAt,
    running: running ?? this.running,
    runOutputs: runOutputs ?? this.runOutputs,
    customOutput: customOutput != null ? customOutput() : this.customOutput,
    runFailure: runFailure != null ? runFailure() : this.runFailure,
    submitting: submitting ?? this.submitting,
    submitFailure: submitFailure != null ? submitFailure() : this.submitFailure,
    submitted: submitted ?? this.submitted,
    submitSeq: submitSeq ?? this.submitSeq,
    submittedCode: submittedCode ?? this.submittedCode,
    lastResult: lastResult ?? this.lastResult,
  );

  @override
  List<Object?> get props => [
    status,
    loadFailure,
    problem,
    language,
    code,
    codeVersion,
    savedAt,
    running,
    runOutputs,
    customOutput,
    runFailure,
    submitting,
    submitFailure,
    submitted,
    submitSeq,
    submittedCode,
    lastResult,
  ];
}

/// Editor dùng chung bài tập lớp / bài học / cuộc thi.
class CodeEditorCubit extends Cubit<CodeEditorState> {
  CodeEditorCubit(
    this._repo, {
    required this.target,
    CodeProblem? problem,
    String Function()? newRequestId,
  }) : _initialProblem = problem,
       _newRequestId = newRequestId ?? (() => const Uuid().v4()),
       super(const CodeEditorState());

  final CodeSubmissionRepository _repo;
  final CodeTarget target;
  final CodeProblem? _initialProblem;
  final String Function() _newRequestId;

  int _runSeq = 0;

  // Giữ request_id tới khi nộp thành công; chỉ đổi khi code/ngôn ngữ đổi
  // (timeout, JUDGE_BUSY… nộp lại vẫn idempotent)
  ({String id, String language, String code})? _pendingSubmit;

  Future<void> load() async {
    emit(
      state.copyWith(status: CodeEditorStatus.loading, loadFailure: () => null),
    );
    var problem = _initialProblem;
    CodeJudgeResult? last;
    if (target case LessonCodeTarget(:final lessonId, :final exerciseId)) {
      final res = await _repo.lessonExercise(lessonId, exerciseId);
      if (isClosed) return;
      final failure = res.errorOrNull;
      if (failure != null) {
        emit(
          state.copyWith(
            status: CodeEditorStatus.failure,
            loadFailure: () => failure,
          ),
        );
        return;
      }
      problem = res.valueOrNull!.problem;
      last = res.valueOrNull!.lastResult;
    }
    if (problem == null) return;
    final draft = await _repo.loadDraft(target);
    if (isClosed) return;
    final languages = problem.languages;
    final draftLang = draft?.language;
    final language = draftLang != null && languages.contains(draftLang)
        ? draftLang
        : (languages.isEmpty ? '' : languages.first);
    emit(
      state.copyWith(
        status: CodeEditorStatus.ready,
        problem: problem,
        language: language,
        code: draft?.code ?? problem.starterCode,
        codeVersion: state.codeVersion + 1,
        savedAt: draft?.savedAt,
        lastResult: last,
      ),
    );
    // Test mẫu bài tập lớp: tải nền, lỗi thì bỏ qua (đề vẫn có mô tả)
    if (target case AssignmentCodeTarget(
      :final assignmentId,
    ) when problem.samples.isEmpty) {
      final res = await _repo.assignmentSamples(assignmentId);
      final samples = res.valueOrNull;
      if (isClosed || samples == null || samples.isEmpty) return;
      emit(state.copyWith(problem: state.problem?.copyWith(samples: samples)));
    }
  }

  void selectLanguage(String language) {
    if (state.problem?.languages.contains(language) != true) return;
    emit(state.copyWith(language: language));
  }

  /// Lưu nháp cục bộ (UI debounce).
  Future<void> saveDraft(String code) async {
    if (state.status != CodeEditorStatus.ready) return;
    final at = await _repo.saveDraft(target, state.language, code);
    if (isClosed || at == null) return;
    emit(state.copyWith(savedAt: at));
  }

  /// Nạp code từ lịch sử nộp vào editor.
  void replaceCode(String code, String language) {
    final langs = state.problem?.languages ?? const [];
    emit(
      state.copyWith(
        code: code,
        codeVersion: state.codeVersion + 1,
        language: langs.contains(language) ? language : null,
      ),
    );
  }

  Future<void> runSamples(String code) async {
    if (state.busy || state.language.isEmpty) return;
    final seq = ++_runSeq;
    emit(
      state.copyWith(
        running: true,
        runFailure: () => null,
        customOutput: () => null,
      ),
    );
    final res = await _repo.runSamples(
      target,
      language: state.language,
      code: code,
      samples: state.problem?.samples ?? const [],
    );
    if (isClosed || seq != _runSeq) return;
    res.when(
      success: (run) => emit(
        state.copyWith(
          running: false,
          runOutputs: List.of(run.outputs),
          runFailure: () => run.stoppedBy,
        ),
      ),
      failure: (f) => emit(state.copyWith(running: false, runFailure: () => f)),
    );
  }

  Future<void> runCustom(String code, String stdin) async {
    if (state.busy || state.language.isEmpty || stdin.trim().isEmpty) return;
    final seq = ++_runSeq;
    emit(state.copyWith(running: true, runFailure: () => null));
    final res = await _repo.runCustom(
      target,
      language: state.language,
      code: code,
      stdin: stdin,
    );
    if (isClosed || seq != _runSeq) return;
    res.when(
      success: (out) =>
          emit(state.copyWith(running: false, customOutput: () => out)),
      failure: (f) => emit(state.copyWith(running: false, runFailure: () => f)),
    );
  }

  Future<void> submit(String code) async {
    if (state.busy || state.language.isEmpty || code.trim().isEmpty) return;
    final language = state.language;
    final pending = _pendingSubmit;
    final id =
        pending != null && pending.language == language && pending.code == code
        ? pending.id
        : _newRequestId();
    _pendingSubmit = (id: id, language: language, code: code);
    emit(state.copyWith(submitting: true, submitFailure: () => null));
    final res = await _repo.submit(
      target,
      language: language,
      code: code,
      requestId: id,
    );
    if (isClosed) return;
    res.when(
      success: (result) {
        _pendingSubmit = null;
        emit(
          state.copyWith(
            submitting: false,
            submitted: result,
            submitSeq: state.submitSeq + 1,
            submittedCode: code,
          ),
        );
      },
      failure: (f) {
        emit(state.copyWith(submitting: false, submitFailure: () => f));
      },
    );
  }
}
