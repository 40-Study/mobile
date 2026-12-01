import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/messages/conversation_chat_state.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_realtime.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:url_launcher/url_launcher.dart';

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
    Future<bool> Function(Uri)? openUrl,
  }) : _openUrl = openUrl ?? _launch,
       super(const ConversationChatState());

  static Future<bool> _launch(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  final MessagesRepository _repository;
  final MessagesRealtime _realtime;
  final String conversationId;
  final String viewerId;
  final String viewerName;
  final Duration typingTtl;
  final Duration typingIdle;
  final Duration typingThrottle;
  final Duration readDebounce;
  final Future<bool> Function(Uri) _openUrl;

  // Tệp đang tải lên theo khoá pending → huỷ được
  final _uploads = <String, CancelToken>{};
  int _attachmentSeq = 0;
  Future<void>? _linkRefresh;
  final _linkIds = <String>{};
  // messageId → số lần tự làm mới link do thumbnail lỗi
  final _linkTried = <String, int>{};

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

  /// Gửi [raw] kèm các tệp đã tải xong; chỉ có tệp thì [raw] được rỗng.
  Future<void> send(String raw) async {
    final text = raw.trim();
    final files = state.pendingAttachments;
    if (text.length > messageMaxLength) return;
    if (text.isEmpty && files.isEmpty) return;
    // Còn tệp đang tải → chờ (nút gửi đã khoá)
    if (state.uploadingAttachments) return;
    if (state.status != ConversationChatStatus.success || state.isBlocked) {
      return;
    }
    _stopTyping();
    final attachments = [
      for (final f in files)
        MessageAttachment(
          id: f.uploadId!,
          fileName: f.fileName,
          fileSize: f.fileSize,
        ),
    ];
    final local = ConversationMessage(
      id: 'local-${++_localSeq}',
      localId: 'local-$_localSeq',
      conversationId: conversationId,
      senderId: viewerId,
      senderName: viewerName,
      type: attachments.isEmpty
          ? 'TEXT'
          : attachments.every((a) => a.isImage)
          ? 'IMAGE'
          : 'FILE',
      content: text,
      attachments: attachments,
      createdAt: DateTime.now(),
      sendState: MessageSendState.sending,
    );
    emit(
      state.copyWith(
        messages: [...state.messages, local],
        pendingAttachments: const [],
      ),
    );
    await _deliver(local);
  }

  /// Thêm tệp vừa chọn: kiểm tra loại/kích thước phía client rồi tải lên ngay.
  Future<void> addAttachment({
    required String path,
    required String fileName,
    required int fileSize,
  }) async {
    if (state.status != ConversationChatStatus.success || state.isBlocked) {
      return;
    }
    final rejected = validateAttachment(fileName, fileSize);
    if (rejected != null) {
      _reportFailure(ServerFailure(code: rejected));
      return;
    }
    if (state.pendingAttachments.length >= messageMaxAttachments) {
      _reportFailure(const ServerFailure(code: AttachmentErrorCodes.tooMany));
      return;
    }
    final key = 'att-${++_attachmentSeq}';
    final token = CancelToken();
    _uploads[key] = token;
    emit(
      state.copyWith(
        pendingAttachments: [
          ...state.pendingAttachments,
          PendingAttachment(key: key, fileName: fileName, fileSize: fileSize),
        ],
      ),
    );
    final result = await _repository.uploadAttachment(
      path,
      fileName,
      cancelToken: token,
    );
    _uploads.remove(key);
    if (isClosed || token.isCancelled) return;
    if (!state.pendingAttachments.any((a) => a.key == key)) return;
    result.when(
      success: (upload) => emit(
        state.copyWith(
          pendingAttachments: [
            for (final a in state.pendingAttachments)
              a.key == key
                  ? PendingAttachment(
                      key: key,
                      fileName: a.fileName,
                      fileSize: upload.fileSize > 0
                          ? upload.fileSize
                          : a.fileSize,
                      uploadId: upload.uploadId,
                    )
                  : a,
          ],
        ),
      ),
      failure: (f) {
        _dropPending(key);
        _reportFailure(f);
      },
    );
  }

  /// Bỏ tệp chờ gửi; đang tải thì cancel (server tự dọn sau 24 giờ).
  void removeAttachment(String key) {
    _uploads.remove(key)?.cancel();
    _dropPending(key);
  }

  void _dropPending(String key) {
    if (isClosed) return;
    emit(
      state.copyWith(
        pendingAttachments: state.pendingAttachments
            .where((a) => a.key != key)
            .toList(),
      ),
    );
  }

  /// Tệp có link còn hạn (hết hạn → đọc lại tin); null = không lấy được.
  Future<MessageAttachment?> freshAttachment(
    String messageId,
    String attachmentId,
  ) async {
    var att = _attachment(messageId, attachmentId);
    if (att == null) return null;
    if (att.isExpired()) {
      await _refreshLinks(messageId);
      att = _attachment(messageId, attachmentId);
    }
    if (att == null || att.safeUri == null || att.isExpired()) {
      _reportFailure(
        const ServerFailure(code: AttachmentErrorCodes.openFailed),
      );
      return null;
    }
    return att;
  }

  /// Mở tệp bằng app ngoài (https); lỗi thì lấy link mới và thử lại 1 lần.
  Future<void> openAttachment(String messageId, String attachmentId) async {
    if (state.openingAttachmentId != null) return;
    if (_attachment(messageId, attachmentId) == null) return;
    emit(state.copyWith(openingAttachmentId: () => attachmentId));
    try {
      var att = _attachment(messageId, attachmentId);
      if (att != null && att.isExpired()) {
        await _refreshLinks(messageId);
        att = _attachment(messageId, attachmentId);
      }
      for (var attempt = 0; attempt < 2; attempt++) {
        if (isClosed) return;
        final uri = att?.safeUri;
        if (uri == null) break;
        try {
          if (await _openUrl(uri)) return;
        } catch (_) {
          // Lỗi nền tảng: không đưa URL ký vào state/log
        }
        if (attempt == 0) {
          await _refreshLinks(messageId);
          att = _attachment(messageId, attachmentId);
        }
      }
      _reportFailure(
        const ServerFailure(code: AttachmentErrorCodes.openFailed),
      );
    } finally {
      if (!isClosed) emit(state.copyWith(openingAttachmentId: () => null));
    }
  }

  MessageAttachment? _attachment(String messageId, String attachmentId) {
    final msg = _find(messageId);
    if (msg == null || msg.isLocal) return null;
    for (final a in msg.attachments) {
      if (a.id == attachmentId) return a;
    }
    return null;
  }

  /// Thumbnail lỗi (thường do link hết hạn) → lấy link mới, có chặn lặp.
  Future<void> refreshExpiredLinks(String messageId) async {
    final msg = _find(messageId);
    if (msg == null || msg.isLocal || msg.attachments.isEmpty) return;
    // Tối đa 2 lần/tin: link mới vẫn lỗi (vd storage lỗi) thì dừng, không lặp
    final tried = _linkTried[messageId] ?? 0;
    if (tried >= 2) return;
    _linkTried[messageId] = tried + 1;
    await _refreshLinks(messageId);
  }

  // Link presigned 15 phút: đọc lại các trang đã tải tới khi gặp đủ tin cần;
  // gom id của mọi lời gọi đồng thời vào 1 vòng fetch.
  Future<void> _refreshLinks(String messageId) {
    _linkIds.add(messageId);
    return _linkRefresh ??= _fetchLinks().whenComplete(
      () => _linkRefresh = null,
    );
  }

  Future<void> _fetchLinks() async {
    while (_linkIds.isNotEmpty && !isClosed) {
      final wanted = Set.of(_linkIds);
      _linkIds.removeAll(wanted);
      // +1: tin mới tới làm tin cũ trôi sang trang sau
      final pages = (state.page < 1 ? 1 : state.page) + 1;
      for (var page = 1; page <= pages && wanted.isNotEmpty; page++) {
        final result = await _repository.listMessages(
          conversationId,
          page: page,
        );
        if (isClosed) return;
        final items = result.valueOrNull?.items;
        if (items == null || items.isEmpty) break;
        final fresh = {
          for (final m in items)
            if (m.attachments.isNotEmpty) m.id: m.attachments,
        };
        if (fresh.isNotEmpty) {
          emit(
            state.copyWith(
              messages: [
                for (final m in state.messages)
                  !m.isLocal && fresh[m.id] != null
                      ? m.copyWith(attachments: fresh[m.id])
                      : m,
              ],
            ),
          );
        }
        wanted.removeAll(items.map((m) => m.id));
      }
    }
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
    if (local == null ||
        (local.sendState != MessageSendState.failed &&
            local.sendState != MessageSendState.rejected)) {
      return;
    }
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
      attachmentIds: [for (final a in local.attachments) a.id],
    );
    if (isClosed) return;
    result.when(
      success: (server) {
        final rest = state.messages.where((m) => m.localId != localId);
        emit(state.copyWith(messages: mergeMessages(rest, [server])));
      },
      failure: (f) {
        final code = f is ServerFailure ? f.code : null;
        // Tệp đã gắn vào tin (vd timeout nhưng server đã tạo) → tin đã gửi
        if (code == AttachmentErrorCodes.alreadyUsed) {
          emit(
            state.copyWith(
              messages: state.messages
                  .where((m) => m.localId != localId)
                  .toList(),
            ),
          );
          unawaited(_resync());
          return;
        }
        final current = _findLocal(localId);
        if (current != null) {
          _replaceLocal(
            localId,
            current.copyWith(
              // Upload hết hạn/không còn → gửi lại vô ích
              sendState: code == AttachmentErrorCodes.notFound
                  ? MessageSendState.rejected
                  : MessageSendState.failed,
            ),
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
    // unwatch để isOpen() hết true (client đã bỏ kênh → no-op phía socket)
    if (_watching) _realtime.unwatch(conversationId);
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
      // Kênh cá nhân: màn chat đã có gói đầy đủ ở kênh hội thoại
      case ChatConversationActivity() || ChatConversationCreated():
        return;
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
    for (final t in _uploads.values) {
      t.cancel();
    }
    _uploads.clear();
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
