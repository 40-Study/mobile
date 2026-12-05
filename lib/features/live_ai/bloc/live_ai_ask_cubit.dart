import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/live_ai/data/live_ai_models.dart';
import 'package:study/features/live_ai/data/live_ai_repository.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_state.dart'
    show AiChatMessage, AiMessageRole, AiMessageStatus;
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:uuid/uuid.dart';

export 'package:study/features/student/bloc/ai/ai_assistant_state.dart'
    show AiChatMessage, AiMessageRole, AiMessageStatus;

class LiveAiAskState extends Equatable {
  const LiveAiAskState({
    this.messages = const [],
    this.isResponding = false,
    this.chatSessionId,
    this.status,
  });

  final List<AiChatMessage> messages;
  final bool isResponding;

  /// `chat_session_id` gửi kèm để server nhớ các lượt trước.
  final String? chatSessionId;

  /// null = chưa tải được lần nào.
  final LiveAiStatus? status;

  bool get canSend => !isResponding;

  LiveAiAskState copyWith({
    List<AiChatMessage>? messages,
    bool? isResponding,
    String? Function()? chatSessionId,
    LiveAiStatus? status,
  }) => LiveAiAskState(
    messages: messages ?? this.messages,
    isResponding: isResponding ?? this.isResponding,
    chatSessionId: chatSessionId != null ? chatSessionId() : this.chatSessionId,
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => [messages, isResponding, chatSessionId, status];
}

/// Hỏi AI trong phòng live của học viên. Sống theo phòng (lịch sử giữ khi đổi
/// tab/xoay màn), chỉ hỏi trạng thái khi tab đang mở.
class LiveAiAskCubit extends Cubit<LiveAiAskState> {
  LiveAiAskCubit(
    this._repository, {
    required this.sessionId,
    this.pollInterval = const Duration(seconds: 15),
  }) : super(const LiveAiAskState());

  final LiveAiRepository _repository;
  final String sessionId;
  final Duration pollInterval;

  Timer? _poll;
  bool _loadingStatus = false;
  int _generation = 0;
  int _nextId = 0;
  CancelToken? _cancelToken;
  StreamSubscription<AiStreamEvent>? _subscription;

  /// Tab mở: tải trạng thái ngay rồi mỗi [pollInterval] (backend 10 lần/phút).
  void startPolling() {
    _poll?.cancel();
    unawaited(refreshStatus());
    _poll = Timer.periodic(pollInterval, (_) => unawaited(refreshStatus()));
  }

  void stopPolling() {
    _poll?.cancel();
    _poll = null;
  }

  Future<void> refreshStatus() async {
    if (_loadingStatus || sessionId.isEmpty) return;
    _loadingStatus = true;
    final result = await _repository.status(sessionId);
    _loadingStatus = false;
    if (isClosed) return;
    // Lỗi mạng: giữ trạng thái cũ như web
    final next = result.valueOrNull;
    if (next == null) return;
    final old = state.status;
    // Giữ tóm tắt cũ khi lượt sau không có pool
    final merged = next.summary.isEmpty && old != null && old.summary.isNotEmpty
        ? LiveAiStatus(context: next.context, summary: old.summary)
        : next;
    emit(state.copyWith(status: merged));
  }

  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || !state.canSend || sessionId.isEmpty) return;
    if (text.runes.length > liveAiQuestionMaxRunes) return;
    final user = AiChatMessage(
      id: _nextId++,
      role: AiMessageRole.user,
      text: text,
    );
    await _startTurn(text, [...state.messages, user]);
  }

  /// Hỏi lại câu của câu trả lời lỗi/dừng cuối cùng.
  Future<void> retryLast() async {
    final messages = state.messages;
    if (!state.canSend || messages.length < 2) return;
    final last = messages.last;
    final question = messages[messages.length - 2];
    if (last.isUser || !question.isUser) return;
    if (last.status != AiMessageStatus.failed &&
        last.status != AiMessageStatus.stopped) {
      return;
    }
    await _startTurn(question.text, messages.sublist(0, messages.length - 1));
  }

  void stop() {
    if (!state.isResponding) return;
    _abort();
    emit(
      state.copyWith(
        messages: [
          for (final m in state.messages)
            m.status == AiMessageStatus.streaming
                ? m.copyWith(status: AiMessageStatus.stopped)
                : m,
        ],
        isResponding: false,
      ),
    );
  }

  /// Cuộc trò chuyện mới: bỏ lịch sử và session hội thoại phía server.
  void newConversation() {
    _abort();
    emit(
      state.copyWith(
        messages: const [],
        isResponding: false,
        chatSessionId: () => null,
      ),
    );
  }

  void _abort() {
    _generation++;
    _cancelToken?.cancel();
    _cancelToken = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  Future<void> _startTurn(String question, List<AiChatMessage> base) async {
    final gen = ++_generation;
    final replyId = _nextId++;
    final token = CancelToken();
    _cancelToken = token;
    final chatSessionId = state.chatSessionId ?? const Uuid().v4();
    emit(
      state.copyWith(
        messages: [
          ...base,
          AiChatMessage(
            id: replyId,
            role: AiMessageRole.assistant,
            text: '',
            status: AiMessageStatus.streaming,
          ),
        ],
        isResponding: true,
        chatSessionId: () => chatSessionId,
      ),
    );
    final opened = await _repository.openAskStream(
      sessionId: sessionId,
      question: question,
      chatSessionId: chatSessionId,
      cancelToken: token,
    );
    if (isClosed || gen != _generation) return;
    final stream = opened.valueOrNull;
    if (stream == null) {
      _fail(replyId, opened.errorOrNull!);
      return;
    }
    if (stream.sessionId != null && stream.sessionId != chatSessionId) {
      emit(state.copyWith(chatSessionId: () => stream.sessionId));
    }
    _subscription = stream.events.listen(
      (event) {
        if (isClosed || gen != _generation) return;
        switch (event) {
          case AiStreamChunk(:final text):
            _update(replyId, (m) => m.copyWith(text: m.text + text));
          case AiStreamDone(:final sessionId):
            _finish(replyId, AiMessageStatus.done, sessionId: sessionId);
          case AiStreamFailed(:final failure):
            _fail(replyId, failure);
        }
      },
      onDone: () {
        if (gen == _generation && state.isResponding) {
          _fail(replyId, aiInterruptedFailure);
        }
      },
      onError: (Object _) {
        if (gen == _generation) _fail(replyId, aiInterruptedFailure);
      },
      cancelOnError: true,
    );
  }

  void _fail(int replyId, Failure failure) {
    if (aiErrorKindOf(failure) == AiErrorKind.cancelled) return;
    _finish(replyId, AiMessageStatus.failed, failure: failure);
  }

  void _finish(
    int replyId,
    AiMessageStatus status, {
    Failure? failure,
    String? sessionId,
  }) {
    _cancelToken = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    emit(
      state.copyWith(
        messages: [
          for (final m in state.messages)
            m.id == replyId ? m.copyWith(status: status, failure: failure) : m,
        ],
        isResponding: false,
        chatSessionId: sessionId != null ? () => sessionId : null,
      ),
    );
  }

  void _update(int id, AiChatMessage Function(AiChatMessage) update) {
    emit(
      state.copyWith(
        messages: [for (final m in state.messages) m.id == id ? update(m) : m],
      ),
    );
  }

  @override
  Future<void> close() {
    stopPolling();
    _abort();
    return super.close();
  }
}
