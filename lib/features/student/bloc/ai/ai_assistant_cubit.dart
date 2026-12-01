import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_state.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';

export 'ai_assistant_state.dart';

/// Hội thoại với trợ lý AI trong một màn hình (bộ nhớ tạm, không lưu máy).
class AiAssistantCubit extends Cubit<AiAssistantState> {
  AiAssistantCubit(this._repository, {AiLessonContext? lesson})
    : super(AiAssistantState(lesson: lesson));

  final AiRepository _repository;

  // Tăng mỗi lượt/stop/reset để bỏ event cũ
  int _generation = 0;
  int _nextId = 0;
  CancelToken? _cancelToken;
  StreamSubscription<AiStreamEvent>? _subscription;
  Completer<void>? _turnDone;

  Future<void> checkHealth() async {
    if (state.health == AiHealthStatus.checking) return;
    emit(state.copyWith(health: AiHealthStatus.checking));
    final result = await _repository.health();
    if (isClosed) return;
    emit(
      state.copyWith(
        health: result.when(
          success: (h) =>
              h.healthy ? AiHealthStatus.healthy : AiHealthStatus.down,
          // Lỗi mạng khi check → không chặn gửi
          failure: (_) => AiHealthStatus.unknown,
        ),
      ),
    );
  }

  Future<void> send(String raw) async {
    final text = raw.trim();
    // Prevent gửi khi đang trả lời / AI down / rỗng / quá dài
    if (text.isEmpty || !state.canSend) return;
    if (text.runes.length > aiMessageMaxRunes) return;
    final user = AiChatMessage(
      id: _nextId++,
      role: AiMessageRole.user,
      text: text,
    );
    await _startTurn(text, [...state.messages, user]);
  }

  /// Gửi lại câu hỏi của câu trả lời lỗi cuối cùng.
  Future<void> retryLast() async {
    if (!state.canSend || state.messages.length < 2) return;
    final last = state.messages.last;
    final question = state.messages[state.messages.length - 2];
    if (last.isUser || last.status != AiMessageStatus.failed) return;
    if (!question.isUser) return;
    await _startTurn(
      question.text,
      state.messages.sublist(0, state.messages.length - 1),
    );
  }

  void stop() {
    if (!state.isResponding) return;
    _abortTurn();
    final messages = [...state.messages];
    final i = messages.lastIndexWhere(
      (m) => !m.isUser && m.status == AiMessageStatus.streaming,
    );
    if (i >= 0) {
      messages[i] = messages[i].copyWith(status: AiMessageStatus.stopped);
    }
    emit(state.copyWith(messages: messages, isResponding: false));
  }

  /// Bắt đầu hội thoại mới: bỏ session server, xoá tin nhắn.
  void newConversation() {
    _abortTurn();
    emit(
      state.copyWith(
        messages: const [],
        sessionId: () => null,
        isResponding: false,
      ),
    );
  }

  void removeLessonContext() {
    if (state.lesson == null || !state.contextEnabled) return;
    emit(state.copyWith(contextEnabled: false));
  }

  void _abortTurn() {
    _generation++;
    _cancelToken?.cancel();
    _cancelToken = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    _completeTurn();
  }

  void _completeTurn() {
    final done = _turnDone;
    _turnDone = null;
    if (done != null && !done.isCompleted) done.complete();
  }

  Future<void> _startTurn(String question, List<AiChatMessage> base) async {
    final gen = ++_generation;
    final assistantId = _nextId++;
    final token = CancelToken();
    _cancelToken = token;
    emit(
      state.copyWith(
        messages: [
          ...base,
          AiChatMessage(
            id: assistantId,
            role: AiMessageRole.assistant,
            text: '',
            status: AiMessageStatus.streaming,
          ),
        ],
        isResponding: true,
      ),
    );
    final request = AiChatRequest(
      message: question,
      sessionId: state.sessionId,
      context: state.hasLessonContext ? state.lesson!.toPrompt() : null,
    );
    final opened = await _repository.openChatStream(
      request,
      cancelToken: token,
    );
    if (isClosed || gen != _generation) return;
    final stream = opened.valueOrNull;
    if (stream == null) {
      await _onStreamFailure(gen, assistantId, request, opened.errorOrNull!);
      return;
    }
    if (stream.sessionId != null) {
      emit(state.copyWith(sessionId: () => stream.sessionId));
    }
    final done = Completer<void>();
    _turnDone = done;
    _subscription = stream.events.listen(
      (event) => _onEvent(gen, assistantId, request, event),
      onDone: () {
        if (gen == _generation && state.isResponding) {
          // Luồng đóng mà không có event cuối
          _onEvent(
            gen,
            assistantId,
            request,
            const AiStreamFailed(aiInterruptedFailure),
          );
        }
      },
      cancelOnError: true,
      onError: (Object _) => _onEvent(
        gen,
        assistantId,
        request,
        const AiStreamFailed(aiInterruptedFailure),
      ),
    );
    await done.future;
  }

  void _onEvent(
    int gen,
    int assistantId,
    AiChatRequest request,
    AiStreamEvent event,
  ) {
    if (isClosed || gen != _generation) return;
    switch (event) {
      case AiStreamChunk(:final text):
        _updateAssistant(assistantId, (m) => m.copyWith(text: m.text + text));
      case AiStreamDone(:final sessionId):
        _finishTurn(assistantId, AiMessageStatus.done, sessionId: sessionId);
      case AiStreamFailed(:final failure):
        unawaited(_subscription?.cancel());
        _subscription = null;
        unawaited(
          _onStreamFailure(gen, assistantId, request, failure).whenComplete(() {
            if (gen == _generation) _completeTurn();
          }),
        );
    }
  }

  Future<void> _onStreamFailure(
    int gen,
    int assistantId,
    AiChatRequest request,
    Failure failure,
  ) async {
    if (aiErrorKindOf(failure) == AiErrorKind.cancelled) return;
    final current = _assistant(assistantId);
    final hasText = current != null && current.text.isNotEmpty;
    if (hasText || !aiShouldFallback(failure)) {
      _failTurn(assistantId, failure);
      return;
    }
    // Stream lỗi trước khi có chữ → thử /ai/chat
    final fallback = await _repository.chat(
      AiChatRequest(
        message: request.message,
        sessionId: state.sessionId ?? request.sessionId,
        context: request.context,
      ),
      cancelToken: _cancelToken,
    );
    if (isClosed || gen != _generation) return;
    fallback.when(
      success: (reply) {
        _updateAssistant(assistantId, (m) => m.copyWith(text: reply.response));
        _finishTurn(
          assistantId,
          AiMessageStatus.done,
          sessionId: reply.sessionId,
        );
      },
      failure: (f) => _failTurn(assistantId, f),
    );
  }

  void _failTurn(int assistantId, Failure failure) {
    final unavailable = aiErrorKindOf(failure) == AiErrorKind.unavailable;
    _finishTurn(
      assistantId,
      AiMessageStatus.failed,
      failure: failure,
      health: unavailable ? AiHealthStatus.down : null,
    );
  }

  void _finishTurn(
    int assistantId,
    AiMessageStatus status, {
    String? sessionId,
    Failure? failure,
    AiHealthStatus? health,
  }) {
    _cancelToken = null;
    _subscription = null;
    final messages = [
      for (final m in state.messages)
        m.id == assistantId ? m.copyWith(status: status, failure: failure) : m,
    ];
    emit(
      state.copyWith(
        messages: messages,
        isResponding: false,
        sessionId: sessionId != null ? () => sessionId : null,
        health: health,
      ),
    );
    if (status != AiMessageStatus.failed) _completeTurn();
  }

  AiChatMessage? _assistant(int id) {
    for (final m in state.messages) {
      if (m.id == id) return m;
    }
    return null;
  }

  void _updateAssistant(int id, AiChatMessage Function(AiChatMessage) update) {
    emit(
      state.copyWith(
        messages: [for (final m in state.messages) m.id == id ? update(m) : m],
      ),
    );
  }

  @override
  Future<void> close() {
    _abortTurn();
    return super.close();
  }
}
