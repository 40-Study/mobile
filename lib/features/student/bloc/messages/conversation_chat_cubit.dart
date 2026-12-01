import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/messages/conversation_chat_state.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_realtime.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';

export 'package:study/features/student/bloc/messages/conversation_chat_state.dart';

/// Màn chat 1 hội thoại (M2 + M5): REST + kênh `conversation:<id>`.
class ConversationChatCubit extends Cubit<ConversationChatState> {
  ConversationChatCubit(
    this._repository,
    this._realtime, {
    required this.conversationId,
    required this.viewerId,
    this.viewerName = '',
    this.typingTtl = const Duration(seconds: 6),
    this.typingIdle = const Duration(seconds: 4),
    this.typingThrottle = const Duration(seconds: 3),
    this.readDebounce = const Duration(milliseconds: 800),
  }) : super(const ConversationChatState());

  final MessagesRepository _repository;
  final MessagesRealtime _realtime;
  final String conversationId;
  final String viewerId;
  final String viewerName;
  final Duration typingTtl;
  final Duration typingIdle;
  final Duration typingThrottle;
  final Duration readDebounce;

  final _subs = <StreamSubscription<Object?>>[];
  final _typingTimers = <String, Timer>{};
  Timer? _typingStopTimer;
  Timer? _readTimer;
  DateTime? _typingSentAt;
  bool _watching = false;
  int _request = 0;
  int _resyncSeq = 0;

  // Id nhận/xoá qua WS trong lúc resync đang chạy (null = không resync)
  Set<String>? _liveIds;
  Set<String>? _liveDeleted;

  // App ở nền → hoãn đánh dấu đã đọc tới khi mở lại
  bool _foreground = true;
  bool _readPending = false;
  int _localSeq = 0;

  Future<void> load() async {
    _startRealtime();
    final request = ++_request;
    emit(
      state.copyWith(
        status: ConversationChatStatus.loading,
        failure: () => null,
      ),
    );
    final results = await Future.wait([
      _repository.getConversation(conversationId),
      _repository.listMessages(conversationId),
    ]);
    if (isClosed || request != _request) return;
    final convResult = results[0] as ApiResult<Conversation>;
    final pageResult =
        results[1] as ApiResult<PagedResult<ConversationMessage>>;
    final failure = convResult.errorOrNull ?? pageResult.errorOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          status: ConversationChatStatus.failure,
          failure: () => failure,
        ),
      );
      return;
    }
    final conv = convResult.valueOrNull!;
    final page = pageResult.valueOrNull!;
    emit(
      state.copyWith(
        status: ConversationChatStatus.success,
        conversation: () => conv,
        // Gộp với tin realtime có thể đã tới trong lúc tải
        messages: mergeMessages(state.messages, page.items),
        page: 1,
        hasMore: page.hasMore,
        isBlocked: conv.isBlocked ?? false,
        failure: () => null,
      ),
    );
    unawaited(_markRead());
  }

  /// Tải trang tin cũ hơn (cuộn lên đầu).
  Future<void> loadOlder() async {
    if (!state.hasMore || state.loadingOlder) return;
    if (state.status != ConversationChatStatus.success) return;
    emit(state.copyWith(loadingOlder: true));
    final next = state.page + 1;
    final result = await _repository.listMessages(conversationId, page: next);
    if (isClosed) return;
    result.when(
      success: (page) => emit(
        state.copyWith(
          messages: mergeMessages(state.messages, page.items),
          page: next,
          hasMore: page.hasMore,
          loadingOlder: false,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(
          loadingOlder: false,
          actionFailure: () => f,
          actionSerial: state.actionSerial + 1,
        ),
      ),
    );
  }

  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || text.length > messageMaxLength) return;
    if (state.status != ConversationChatStatus.success || state.isBlocked) {
      return;
    }
    _stopTyping();
    final local = ConversationMessage(
      id: 'local-${++_localSeq}',
      localId: 'local-$_localSeq',
      conversationId: conversationId,
      senderId: viewerId,
      senderName: viewerName,
      content: text,
      createdAt: DateTime.now(),
      sendState: MessageSendState.sending,
    );
    emit(state.copyWith(messages: [...state.messages, local]));
    await _deliver(local);
  }

  /// Gửi lại tin lỗi.
  Future<void> retry(String localId) async {
    final local = _findLocal(localId);
    if (local == null || local.sendState != MessageSendState.failed) return;
    if (state.isBlocked) return;
    _replaceLocal(localId, local.copyWith(sendState: MessageSendState.sending));
    await _deliver(local);
  }

  /// Bỏ tin lỗi khỏi danh sách.
  void discardFailed(String localId) {
    final local = _findLocal(localId);
    if (local == null || local.sendState != MessageSendState.failed) return;
    emit(
      state.copyWith(
        messages: state.messages.where((m) => m.localId != localId).toList(),
      ),
    );
  }

  Future<void> _deliver(ConversationMessage local) async {
    final localId = local.localId!;
    final result = await _repository.sendMessage(
      conversationId,
      local.content ?? '',
    );
    if (isClosed) return;
    result.when(
      success: (server) {
        final rest = state.messages.where((m) => m.localId != localId);
        emit(state.copyWith(messages: mergeMessages(rest, [server])));
      },
      failure: (f) {
        final current = _findLocal(localId);
        if (current != null) {
          _replaceLocal(
            localId,
            current.copyWith(sendState: MessageSendState.failed),
          );
        }
        _reportFailure(f);
      },
    );
  }

  Future<void> edit(String messageId, String raw) async {
    final text = raw.trim();
    final msg = _find(messageId);
    if (msg == null || msg.isLocal || msg.senderId != viewerId) return;
    if (text.isEmpty || text.length > messageMaxLength) return;
    if (text == msg.content || state.busyIds.contains(messageId)) return;
    _setBusy(messageId, true);
    final result = await _repository.editMessage(
      conversationId,
      messageId,
      text,
    );
    if (isClosed) return;
    _setBusy(messageId, false);
    result.when(
      success: (server) => _update(
        messageId,
        (m) => m.copyWith(content: server.content ?? text, isEdited: true),
      ),
      failure: _reportFailure,
    );
  }

  Future<void> delete(String messageId) async {
    final msg = _find(messageId);
    if (msg == null || msg.isLocal || msg.senderId != viewerId) return;
    if (state.busyIds.contains(messageId)) return;
    _setBusy(messageId, true);
    final result = await _repository.deleteMessage(conversationId, messageId);
    if (isClosed) return;
    _setBusy(messageId, false);
    final failure = result.errorOrNull;
    if (failure != null) {
      _reportFailure(failure);
      return;
    }
    _remove(messageId);
  }

  Future<void> togglePin(String messageId) async {
    final msg = _find(messageId);
    if (msg == null || msg.isLocal || state.busyIds.contains(messageId)) return;
    final pinned = !msg.isPinned;
    _setBusy(messageId, true);
    final result = await _repository.setMessagePinned(
      conversationId,
      messageId,
      pinned: pinned,
    );
    if (isClosed) return;
    _setBusy(messageId, false);
    final failure = result.errorOrNull;
    if (failure != null) {
      _reportFailure(failure);
      return;
    }
    // Backend không phát WS cho ghim → cập nhật local
    _update(messageId, (m) => m.copyWith(isPinned: pinned));
  }

  /// Thả/bỏ reaction của mình; optimistic, lỗi thì hoàn tác.
  Future<void> toggleReaction(String messageId, String emoji) async {
    final msg = _find(messageId);
    if (msg == null || msg.isLocal || state.isBlocked) return;
    final key = '$messageId:$emoji';
    if (state.busyIds.contains(key)) return;
    final mine = msg.reactions.any(
      (r) => r.emoji == emoji && r.userIds.contains(viewerId),
    );
    _update(messageId, (m) => m.applyReaction(emoji, viewerId, add: !mine));
    _setBusy(key, true);
    final result = await _repository.setReaction(
      conversationId,
      messageId,
      emoji,
      add: !mine,
    );
    if (isClosed) return;
    _setBusy(key, false);
    final failure = result.errorOrNull;
    if (failure == null) return;
    _update(messageId, (m) => m.applyReaction(emoji, viewerId, add: mine));
    _reportFailure(failure);
  }

  /// Gọi khi ô nhập đổi; gửi "đang nhập" có throttle.
  void composerChanged(String text) {
    if (state.isBlocked || state.status != ConversationChatStatus.success) {
      return;
    }
    if (text.trim().isEmpty) {
      _stopTyping();
      return;
    }
    final now = DateTime.now();
    final last = _typingSentAt;
    if (last == null || now.difference(last) >= typingThrottle) {
      if (_realtime.sendTyping(conversationId, isTyping: true)) {
        _typingSentAt = now;
      }
    }
    _typingStopTimer?.cancel();
    _typingStopTimer = Timer(typingIdle, _stopTyping);
  }

  void _stopTyping() {
    _typingStopTimer?.cancel();
    _typingStopTimer = null;
    if (_typingSentAt == null) return;
    _typingSentAt = null;
    _realtime.sendTyping(conversationId, isTyping: false);
  }

  void _startRealtime() {
    if (_watching) return;
    _watching = true;
    _realtime.watch(conversationId);
    _subs
      ..add(_realtime.events.listen(_onRealtime))
      ..add(_realtime.connected.listen((_) => unawaited(_resync())))
      ..add(_realtime.deniedConversations.listen(_onDenied));
  }

  // Bị gỡ khỏi hội thoại → client đã bỏ kênh, báo không còn truy cập
  void _onDenied(String id) {
    if (isClosed || id != conversationId) return;
    _watching = false;
    _stopTyping();
    emit(
      state.copyWith(
        status: ConversationChatStatus.failure,
        failure: () => const ServerFailure(statusCode: 404),
      ),
    );
  }

  void _onRealtime(ChatRealtimeEvent event) {
    if (isClosed || event.conversationId != conversationId) return;
    switch (event) {
      case ChatMessageCreated(:final message):
        emit(
          state.copyWith(messages: mergeMessages(state.messages, [message])),
        );
        _liveIds?.add(message.id);
        _clearTyping(message.senderId);
        if (message.senderId != viewerId) _scheduleMarkRead();
      case ChatMessageEdited(:final message):
        _liveIds?.add(message.id);
        _update(
          message.id,
          (m) => m.copyWith(content: message.content, isEdited: true),
        );
      case ChatMessageDeleted(:final messageId):
        _liveDeleted?.add(messageId);
        _remove(messageId);
      case ChatReactionChanged(
        :final messageId,
        :final emoji,
        :final userId,
        :final added,
      ):
        _liveIds?.add(messageId);
        _update(messageId, (m) => m.applyReaction(emoji, userId, add: added));
      case ChatTypingChanged(:final userId, :final userName, :final isTyping):
        if (userId == viewerId) return;
        isTyping ? _setTyping(userId, userName) : _clearTyping(userId);
      case ChatBlockedChanged(:final isBlocked):
        if (isBlocked) _stopTyping();
        emit(
          state.copyWith(
            isBlocked: isBlocked,
            typingNames: isBlocked ? const {} : null,
          ),
        );
    }
  }

  // Nối lại WS → lấy trang mới nhất; tin vắng trong [oldest, newest] của trang
  // coi như đã xoá. Tin/sửa/xoá nhận qua WS trong lúc resync luôn thắng.
  Future<void> _resync() async {
    if (state.status != ConversationChatStatus.success) return;
    final seq = ++_resyncSeq;
    final loadRequest = _request;
    _liveIds = <String>{};
    _liveDeleted = <String>{};
    final results = await Future.wait([
      _repository.listMessages(conversationId),
      _repository.getConversation(conversationId),
    ]);
    final live = _liveIds ?? const <String>{};
    final deleted = _liveDeleted ?? const <String>{};
    if (seq == _resyncSeq) {
      _liveIds = null;
      _liveDeleted = null;
    }
    if (isClosed || seq != _resyncSeq || loadRequest != _request) return;
    final page =
        (results[0] as ApiResult<PagedResult<ConversationMessage>>).valueOrNull;
    final conv = (results[1] as ApiResult<Conversation>).valueOrNull;
    if (page == null) return;
    final fresh = {for (final m in page.items) m.id};
    final times = page.items.map((m) => m.createdAt).whereType<DateTime>();
    DateTime? oldest;
    DateTime? newest;
    for (final t in times) {
      if (oldest == null || t.isBefore(oldest)) oldest = t;
      if (newest == null || t.isAfter(newest)) newest = t;
    }
    final kept = state.messages.where((m) {
      if (m.isLocal || fresh.contains(m.id) || live.contains(m.id)) {
        return true;
      }
      final at = m.createdAt;
      if (at == null || oldest == null || newest == null) return true;
      // Trong khoảng trang 1 mà server không trả → đã bị xoá
      return at.isBefore(oldest) || at.isAfter(newest);
    }).toList();
    final keptIds = {for (final m in kept) m.id};
    final incoming = page.items.where(
      (m) =>
          !deleted.contains(m.id) &&
          // Bản WS mới hơn bản trong trang → giữ bản đang có
          !(live.contains(m.id) && keptIds.contains(m.id)),
    );
    emit(
      state.copyWith(
        messages: mergeMessages(kept, incoming),
        conversation: conv == null ? null : () => conv,
        isBlocked: conv?.isBlocked ?? state.isBlocked,
      ),
    );
    _scheduleMarkRead();
  }

  void _setTyping(String userId, String userName) {
    var name = userName.trim();
    if (name.isEmpty) {
      for (final p
          in state.conversation?.participants ?? const <ChatParticipant>[]) {
        if (p.userId == userId) name = p.displayName;
      }
    }
    _typingTimers[userId]?.cancel();
    _typingTimers[userId] = Timer(typingTtl, () => _clearTyping(userId));
    emit(state.copyWith(typingNames: {...state.typingNames, userId: name}));
  }

  void _clearTyping(String? userId) {
    if (userId == null || isClosed) return;
    _typingTimers.remove(userId)?.cancel();
    if (!state.typingNames.containsKey(userId)) return;
    emit(state.copyWith(typingNames: {...state.typingNames}..remove(userId)));
  }

  void _scheduleMarkRead() {
    _readTimer?.cancel();
    _readTimer = Timer(readDebounce, () => unawaited(_markRead()));
  }

  /// Screen báo app vào nền/mở lại; ở nền không đánh dấu đã đọc.
  void appVisibilityChanged({required bool foreground}) {
    if (isClosed || foreground == _foreground) return;
    _foreground = foreground;
    if (foreground && _readPending) unawaited(_markRead());
  }

  Future<void> _markRead() async {
    if (isClosed) return;
    if (!_foreground) {
      _readPending = true;
      return;
    }
    _readPending = false;
    await _repository.markRead(conversationId);
  }

  void _reportFailure(Failure f) {
    if (isClosed) return;
    emit(
      state.copyWith(
        isBlocked: isConversationBlockedFailure(f) ? true : null,
        actionFailure: () => f,
        actionSerial: state.actionSerial + 1,
      ),
    );
  }

  ConversationMessage? _find(String id) {
    for (final m in state.messages) {
      if (m.id == id) return m;
    }
    return null;
  }

  ConversationMessage? _findLocal(String localId) {
    for (final m in state.messages) {
      if (m.localId == localId) return m;
    }
    return null;
  }

  void _replaceLocal(String localId, ConversationMessage next) => emit(
    state.copyWith(
      messages: [
        for (final m in state.messages) m.localId == localId ? next : m,
      ],
    ),
  );

  void _update(
    String id,
    ConversationMessage Function(ConversationMessage) change,
  ) {
    if (_find(id) == null) return;
    emit(
      state.copyWith(
        messages: [
          for (final m in state.messages)
            m.id == id && !m.isLocal ? change(m) : m,
        ],
      ),
    );
  }

  void _remove(String id) {
    if (_find(id) == null) return;
    emit(
      state.copyWith(
        messages: state.messages.where((m) => m.id != id).toList(),
      ),
    );
  }

  void _setBusy(String key, bool busy) => emit(
    state.copyWith(
      busyIds: busy
          ? {...state.busyIds, key}
          : ({...state.busyIds}..remove(key)),
    ),
  );

  @override
  Future<void> close() async {
    _stopTyping();
    _readTimer?.cancel();
    for (final t in _typingTimers.values) {
      t.cancel();
    }
    for (final s in _subs) {
      await s.cancel();
    }
    if (_watching) _realtime.unwatch(conversationId);
    return super.close();
  }
}
