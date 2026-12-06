import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';

/// Đồng hồ đơn điệu (không đổi khi user chỉnh giờ máy); test thay bằng fake.
typedef ContestElapsed = Duration Function();

/// Tạo timer định kỳ; test thay bằng fake để tự gọi tick.
typedef ContestTimerFactory =
    Timer Function(Duration interval, void Function(Timer) onTick);

/// Timer một lần cho debounce nháp server; test thay bằng fake.
typedef ContestDebounceFactory =
    Timer Function(Duration delay, void Function() callback);

enum ContestPlayStatus {
  initial,
  starting,
  startFailure,
  playing,
  submitting,
  submitted,
  alreadySubmitted,
  expired,
}

@immutable
class ContestPlayState extends Equatable {
  const ContestPlayState({
    this.status = ContestPlayStatus.initial,
    this.session,
    this.answers = const {},
    this.remaining,
    this.failure,
    this.submitResult,
    this.autoSubmitted = false,
  });

  final ContestPlayStatus status;
  final ContestSession? session;
  final Map<String, ContestAnswerDraft> answers;

  /// Thời gian còn lại theo đồng hồ server; null khi chưa có session.
  final Duration? remaining;

  /// Lỗi start (startFailure) hoặc lỗi nộp gần nhất (vẫn playing, giữ đáp án).
  final Failure? failure;

  /// Điểm do server chấm; chỉ có sau khi nộp thành công.
  final ContestSubmitResult? submitResult;
  final bool autoSubmitted;

  bool get isTimeUp => remaining != null && remaining == Duration.zero;

  bool get canEdit => status == ContestPlayStatus.playing && !isTimeUp;

  int get answeredCount => answers.values.where((a) => a.isAnswered).length;

  ContestPlayState copyWith({
    ContestPlayStatus? status,
    ContestSession? session,
    Map<String, ContestAnswerDraft>? answers,
    Duration? remaining,
    Failure? Function()? failure,
    ContestSubmitResult? submitResult,
    bool? autoSubmitted,
  }) => ContestPlayState(
    status: status ?? this.status,
    session: session ?? this.session,
    answers: answers != null ? Map.of(answers) : this.answers,
    remaining: remaining ?? this.remaining,
    failure: failure != null ? failure() : this.failure,
    submitResult: submitResult ?? this.submitResult,
    autoSubmitted: autoSubmitted ?? this.autoSubmitted,
  );

  @override
  List<Object?> get props => [
    status,
    session,
    answers,
    remaining,
    failure,
    submitResult,
    autoSubmitted,
  ];
}

/// Làm bài cuộc thi QUIZ: start (idempotent) → chọn đáp án → nộp một lần.
class ContestPlayCubit extends Cubit<ContestPlayState> {
  ContestPlayCubit(
    this._repository, {
    ContestElapsed? elapsed,
    ContestTimerFactory? timerFactory,
    ContestDebounceFactory? debounceFactory,
    this.draftDebounce = const Duration(seconds: 2),
  }) : _elapsed = elapsed ?? _stopwatchElapsed(),
       _timerFactory = timerFactory ?? Timer.periodic,
       _debounceFactory = debounceFactory ?? Timer.new,
       super(const ContestPlayState());

  final ContestRepository _repository;
  final ContestElapsed _elapsed;
  final ContestTimerFactory _timerFactory;
  final ContestDebounceFactory _debounceFactory;

  /// Gom thay đổi trước khi PUT /draft (server giới hạn 60 lần/phút).
  final Duration draftDebounce;

  String? _contestId;
  Timer? _timer;

  // Mốc server_time + elapsed đơn điệu lúc nhận response start
  DateTime? _anchorServer;
  Duration _anchorElapsed = Duration.zero;
  bool _autoTried = false;
  int _request = 0;

  // Nháp server: có thay đổi chưa gửi, đang gửi, hay đã tắt vì lỗi CONTEST_*
  Timer? _draftTimer;
  bool _draftDirty = false;
  bool _draftInFlight = false;
  bool _draftSyncOff = false;

  Future<void> start(String contestId) async {
    if (state.status == ContestPlayStatus.starting ||
        state.status == ContestPlayStatus.playing ||
        state.status == ContestPlayStatus.submitting ||
        state.status == ContestPlayStatus.submitted) {
      return;
    }
    _contestId = contestId;
    final request = ++_request;
    emit(const ContestPlayState(status: ContestPlayStatus.starting));
    final result = await _repository.start(contestId);
    if (isClosed || request != _request) return;
    switch (result) {
      case FailureResult(error: final failure):
        emit(
          ContestPlayState(
            status: switch (failure.code) {
              'CONTEST_ALREADY_SUBMITTED' => ContestPlayStatus.alreadySubmitted,
              'CONTEST_DEADLINE_PASSED' => ContestPlayStatus.expired,
              _ => ContestPlayStatus.startFailure,
            },
            failure: failure,
          ),
        );
      case Success(value: final session):
        _anchor(session);
        // Khôi phục nháp của đúng attempt (start trả lại attempt cũ)
        final local = await _repository.loadDraft(session.attemptId);
        if (isClosed || request != _request) return;
        // Nháp local ghi ngay mỗi lần đổi nên mới hơn bản server (debounce);
        // server bù câu còn thiếu khi đổi máy/cài lại app
        final draft = {...session.savedAnswers, ...local};
        if (draft.length > local.length) {
          unawaited(
            _repository.saveDraft(
              session.attemptId,
              draft,
              deadline: session.deadlineAt,
            ),
          );
        }
        _autoTried = false;
        _resetServerDraft();
        emit(
          ContestPlayState(
            status: ContestPlayStatus.playing,
            session: session,
            answers: draft,
            remaining: _remaining(session),
          ),
        );
        _timer?.cancel();
        _timer = _timerFactory(const Duration(seconds: 1), (_) => _tick());
        _tick();
    }
  }

  /// Đồng bộ lại deadline (vd app quay lại foreground); lỗi mạng giữ timer cũ.
  Future<void> resync() async {
    final id = _contestId;
    final current = state.session;
    if (id == null || current == null) return;
    if (state.status != ContestPlayStatus.playing) return;
    final request = ++_request;
    final result = await _repository.start(id);
    // Đang nộp/đã nộp trong lúc chờ → bỏ response
    if (isClosed ||
        request != _request ||
        state.status != ContestPlayStatus.playing) {
      return;
    }
    switch (result) {
      case Success(value: final session):
        if (session.attemptId != current.attemptId) return;
        _anchor(session);
        emit(state.copyWith(session: session, remaining: _remaining(session)));
        _tick();
      case FailureResult(error: final failure):
        if (failure.code == 'CONTEST_ALREADY_SUBMITTED') {
          _stopTimer();
          unawaited(_repository.clearDraft(current.attemptId));
          emit(state.copyWith(status: ContestPlayStatus.alreadySubmitted));
        } else if (failure.code == 'CONTEST_DEADLINE_PASSED') {
          _stopTimer();
          emit(
            state.copyWith(
              status: ContestPlayStatus.expired,
              failure: () => failure,
            ),
          );
        }
    }
  }

  void _anchor(ContestSession session) {
    _anchorServer = session.serverTime;
    _anchorElapsed = _elapsed();
  }

  Future<void> retryStart() async {
    final id = _contestId;
    if (id == null || state.status != ContestPlayStatus.startFailure) return;
    await start(id);
  }

  /// Câu một lựa chọn thay thế, câu nhiều lựa chọn bật/tắt.
  void toggleOption(ContestQuestion question, String optionId) {
    if (!state.canEdit) return;
    final current = state.answers[question.id] ?? const ContestAnswerDraft();
    final List<String> selected;
    if (question.type == ContestQuestionType.multipleChoice) {
      selected = current.selected.contains(optionId)
          ? current.selected.where((id) => id != optionId).toList()
          : [...current.selected, optionId];
    } else {
      selected = [optionId];
    }
    _updateAnswer(question.id, ContestAnswerDraft(selected: selected));
  }

  void setText(ContestQuestion question, String text) {
    if (!state.canEdit) return;
    _updateAnswer(question.id, ContestAnswerDraft(text: text));
  }

  void _updateAnswer(String questionId, ContestAnswerDraft draft) {
    final session = state.session;
    if (session == null) return;
    final answers = {...state.answers, questionId: draft};
    unawaited(
      _repository.saveDraft(
        session.attemptId,
        answers,
        deadline: session.deadlineAt,
      ),
    );
    emit(state.copyWith(answers: answers));
    _scheduleServerDraft();
  }

  void _resetServerDraft() {
    _draftTimer?.cancel();
    _draftTimer = null;
    _draftDirty = false;
    _draftSyncOff = false;
  }

  void _scheduleServerDraft() {
    if (_draftSyncOff) return;
    _draftDirty = true;
    _draftTimer?.cancel();
    _draftTimer = _debounceFactory(draftDebounce, () {
      _draftTimer = null;
      unawaited(_pushServerDraft());
    });
  }

  /// Gửi nháp lên server, lỗi im lặng (đã có bản local); không emit state.
  Future<void> _pushServerDraft() async {
    final session = state.session;
    final id = _contestId;
    if (session == null || id == null || _draftSyncOff || !_draftDirty) return;
    // Đang nộp/đã nộp: nháp không còn cần
    if (state.status != ContestPlayStatus.playing) return;
    if (_draftInFlight) {
      // Đổi đáp án khi request trước chưa về → gửi lại sau
      if (!isClosed) _scheduleServerDraft();
      return;
    }
    _draftDirty = false;
    _draftInFlight = true;
    ApiResult<void> result;
    try {
      result = await _repository.saveServerDraft(
        id,
        attemptId: session.attemptId,
        questions: session.questions,
        answers: state.answers,
      );
    } catch (e) {
      result = Result.failure(UnknownFailure(e.toString()));
    } finally {
      _draftInFlight = false;
    }
    if (result case FailureResult(error: final failure)) {
      // CONTEST_* (đã nộp, hết giờ, sai attempt, quá lớn...) gửi lại vẫn lỗi;
      // lỗi mạng/429 giữ cờ để lần đổi tiếp theo hoặc khi rời màn gửi lại
      if (failure.code?.startsWith('CONTEST_') ?? false) {
        _draftSyncOff = true;
      } else {
        _draftDirty = true;
      }
    }
  }

  /// Nộp một lần; chặn khi đang nộp/đã nộp. Lỗi mạng giữ đáp án để nộp lại.
  Future<void> submit({bool auto = false}) async {
    final session = state.session;
    final id = _contestId;
    if (session == null || id == null) return;
    if (state.status != ContestPlayStatus.playing) return;
    _draftTimer?.cancel();
    _draftTimer = null;
    emit(
      state.copyWith(
        status: ContestPlayStatus.submitting,
        failure: () => null,
        autoSubmitted: auto,
      ),
    );
    final result = await _repository.submit(
      id,
      attemptId: session.attemptId,
      questions: session.questions,
      answers: state.answers,
    );
    if (isClosed) return;
    result.when(
      success: (value) {
        _stopTimer();
        unawaited(_repository.clearDraft(session.attemptId));
        emit(
          state.copyWith(
            status: ContestPlayStatus.submitted,
            submitResult: value,
          ),
        );
      },
      failure: (failure) {
        switch (failure.code) {
          case 'CONTEST_ALREADY_SUBMITTED':
            _stopTimer();
            unawaited(_repository.clearDraft(session.attemptId));
            emit(state.copyWith(status: ContestPlayStatus.alreadySubmitted));
          case 'CONTEST_DEADLINE_PASSED':
            _stopTimer();
            emit(
              state.copyWith(
                status: ContestPlayStatus.expired,
                failure: () => failure,
              ),
            );
          default:
            emit(
              state.copyWith(
                status: ContestPlayStatus.playing,
                failure: () => failure,
              ),
            );
        }
      },
    );
  }

  void _tick() {
    final session = state.session;
    if (isClosed || session == null) return;
    final remaining = _remaining(session);
    if (remaining != state.remaining) {
      emit(state.copyWith(remaining: remaining));
    }
    // Hết giờ: tự nộp đúng một lần; lỗi thì để người dùng bấm nộp lại
    if (remaining == Duration.zero &&
        !_autoTried &&
        state.status == ContestPlayStatus.playing) {
      _autoTried = true;
      unawaited(submit(auto: true));
    }
  }

  Duration _remaining(ContestSession session) {
    final anchor = _anchorServer ?? session.serverTime;
    final serverNow = anchor.add(_elapsed() - _anchorElapsed);
    final left = session.deadlineAt.difference(serverNow);
    return left.isNegative ? Duration.zero : left;
  }

  static ContestElapsed _stopwatchElapsed() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    _stopTimer();
    // Rời màn còn thay đổi chưa gửi → gửi ngay, không chờ debounce
    final pending = _draftTimer != null || _draftDirty;
    _draftTimer?.cancel();
    _draftTimer = null;
    if (pending) unawaited(_pushServerDraft());
    return super.close();
  }
}
