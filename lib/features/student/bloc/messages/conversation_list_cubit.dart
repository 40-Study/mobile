import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_realtime.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';

enum ConversationListStatus { initial, loading, success, failure }

@immutable
class ConversationListState extends Equatable {
  const ConversationListState({
    this.status = ConversationListStatus.initial,
    this.conversations = const [],
    this.failure,
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.busyIds = const {},
    this.actionFailure,
    this.actionSerial = 0,
  });

  final ConversationListStatus status;

  /// Đã sắp: ghim trước, rồi theo hoạt động mới nhất.
  final List<Conversation> conversations;
  final Failure? failure;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  /// Hội thoại đang ghim/tắt tiếng → chặn bấm lặp.
  final Set<String> busyIds;
  final Failure? actionFailure;
  final int actionSerial;

  ConversationListState copyWith({
    ConversationListStatus? status,
    List<Conversation>? conversations,
    Failure? Function()? failure,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Set<String>? busyIds,
    Failure? Function()? actionFailure,
    int? actionSerial,
  }) => ConversationListState(
    status: status ?? this.status,
    conversations: conversations != null
        ? List.unmodifiable(sortConversations(conversations))
        : this.conversations,
    failure: failure != null ? failure() : this.failure,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    busyIds: busyIds != null ? Set.unmodifiable(busyIds) : this.busyIds,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
    actionSerial: actionSerial ?? this.actionSerial,
  );

  @override
  List<Object?> get props => [
    status,
    List.of(conversations),
    failure,
    page,
    hasMore,
    loadingMore,
    Set.of(busyIds),
    actionFailure,
    actionSerial,
  ];
}

/// Ghim trước, rồi mới nhất trước; giữ thứ tự ổn định.
List<Conversation> sortConversations(Iterable<Conversation> items) {
  final list = items.toList();
  final index = {for (var i = 0; i < list.length; i++) list[i].id: i};
  list.sort((a, b) {
    if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
    final byTime = b.activityAt.compareTo(a.activityAt);
    return byTime != 0 ? byTime : index[a.id]!.compareTo(index[b.id]!);
  });
  return list;
}

/// Danh sách hội thoại (M1) + cập nhật realtime qua kênh cá nhân `user:<id>`
/// (không subscribe từng `conversation:<id>`; tin đầy đủ chỉ khi đang mở chat).
class ConversationListCubit extends Cubit<ConversationListState> {
  ConversationListCubit(
    this._repository,
    this._realtime, {
    this.viewerId,
    this.pollInterval = const Duration(seconds: 60),
  }) : super(const ConversationListState()) {
    _subs
      ..add(_realtime.events.listen(_onRealtime))
      ..add(_realtime.connected.listen((_) => _resync()))
      ..add(_repository.readMarks.listen(_onRead));
    // Sửa/xoá tin cuối không có trên kênh cá nhân → làm mới định kỳ
    _pollTimer = Timer.periodic(pollInterval, (_) => _resync());
  }

  final Duration pollInterval;
  Timer? _pollTimer;

  final MessagesRepository _repository;
  final MessagesRealtime _realtime;
  final String? viewerId;
  final _subs = <StreamSubscription<Object?>>[];
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    emit(
      state.copyWith(
        status: ConversationListStatus.loading,
        failure: () => null,
      ),
    );
    await _fetchFirst(request);
  }

  /// Pull-to-refresh: giữ danh sách cũ.
  Future<void> refresh() => _fetchFirst(++_request);

  Future<void> _fetchFirst(int request, {bool merge = false}) async {
    final result = await _repository.listConversations();
    if (isClosed || request != _request) return;
    result.when(
      success: (page) {
        final keepPages = merge && state.page > 1;
        emit(
          state.copyWith(
            status: ConversationListStatus.success,
            conversations: keepPages ? _mergeFirstPage(page.items) : page.items,
            page: keepPages ? state.page : 1,
            hasMore: keepPages ? state.hasMore : page.hasMore,
            failure: () => null,
          ),
        );
      },
      failure: (f) => emit(
        state.copyWith(
          status: state.status == ConversationListStatus.success
              ? ConversationListStatus.success
              : ConversationListStatus.failure,
          failure: () => f,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.loadingMore) return;
    if (state.status != ConversationListStatus.success) return;
    final request = _request;
    emit(state.copyWith(loadingMore: true));
    final result = await _repository.listConversations(page: state.page + 1);
    if (isClosed) return;
    if (request != _request) {
      emit(state.copyWith(loadingMore: false));
      return;
    }
    result.when(
      success: (page) {
        final known = {for (final c in state.conversations) c.id};
        emit(
          state.copyWith(
            conversations: [
              ...state.conversations,
              ...page.items.where((c) => !known.contains(c.id)),
            ],
            page: state.page + 1,
            hasMore: page.hasMore,
            loadingMore: false,
          ),
        );
      },
      failure: (f) => emit(
        state.copyWith(
          loadingMore: false,
          actionFailure: () => f,
          actionSerial: state.actionSerial + 1,
        ),
      ),
    );
  }

  Future<void> togglePinned(String id) => _toggle(
    id,
    current: (c) => c.isPinned,
    call: (v) => _repository.setPinned(id, pinned: v),
    apply: (c, v) => c.copyWith(isPinned: v),
  );

  Future<void> toggleMuted(String id) => _toggle(
    id,
    current: (c) => c.isMuted,
    call: (v) => _repository.setMuted(id, muted: v),
    apply: (c, v) => c.copyWith(isMuted: v),
  );

  Future<void> _toggle(
    String id, {
    required bool Function(Conversation) current,
    required Future<ApiResult<void>> Function(bool) call,
    required Conversation Function(Conversation, bool) apply,
  }) async {
    final conv = _find(id);
    if (conv == null || state.busyIds.contains(id)) return;
    final next = !current(conv);
    emit(state.copyWith(busyIds: {...state.busyIds, id}));
    final result = await call(next);
    if (isClosed) return;
    final failure = result.errorOrNull;
    final remaining = {...state.busyIds}..remove(id);
    if (failure != null) {
      emit(
        state.copyWith(
          busyIds: remaining,
          actionFailure: () => failure,
          actionSerial: state.actionSerial + 1,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        busyIds: remaining,
        conversations: _replace(id, (c) => apply(c, next)),
      ),
    );
  }

  void _onRealtime(ChatRealtimeEvent event) {
    if (isClosed || state.status != ConversationListStatus.success) return;
    final conv = _find(event.conversationId);
    switch (event) {
      case ChatMessageCreated(:final message):
        if (conv == null) {
          // Hội thoại mới (vd người khác vừa mở DM) → tải lại
          _resync();
          return;
        }
        // Đã có bản rút gọn từ kênh cá nhân → chỉ thay nội dung đầy đủ
        final known = conv.lastMessage?.id == message.id;
        final fromOther =
            message.senderId != null && message.senderId != viewerId;
        final countUnread = !known && fromOther && !_realtime.isOpen(conv.id);
        emit(
          state.copyWith(
            conversations: _replace(
              conv.id,
              (c) => c.copyWith(
                lastMessage: () => message,
                lastMessageAt: message.createdAt,
                unreadCount: countUnread ? c.unreadCount + 1 : c.unreadCount,
              ),
            ),
          ),
        );
      case ChatConversationActivity(:final messageId, :final isMuted):
        if (conv == null) {
          _resync();
          return;
        }
        // Gói đầy đủ (màn chat đang mở) tới trước → giữ bản đầy đủ
        if (conv.lastMessage?.id == messageId) return;
        // Server vẫn tăng unread khi muted (mute chỉ tắt thông báo)
        final countUnread = !_realtime.isOpen(conv.id);
        emit(
          state.copyWith(
            conversations: _replace(
              conv.id,
              (c) => c.copyWith(
                lastMessage: () => event.toPreviewMessage(),
                lastMessageAt: event.createdAt,
                isMuted: isMuted,
                unreadCount: countUnread ? c.unreadCount + 1 : c.unreadCount,
              ),
            ),
          ),
        );
      case ChatConversationCreated():
        if (conv == null) _resync();
      case ChatMessageEdited(:final message):
        if (conv?.lastMessage?.id != message.id) return;
        emit(
          state.copyWith(
            conversations: _replace(
              conv!.id,
              (c) => c.copyWith(
                lastMessage: () =>
                    c.lastMessage!.copyWith(content: message.content),
              ),
            ),
          ),
        );
      case ChatMessageDeleted(:final messageId):
        if (conv?.lastMessage?.id == messageId) _resync();
      case ChatBlockedChanged(:final isBlocked):
        if (conv == null) return;
        emit(
          state.copyWith(
            conversations: _replace(
              conv.id,
              (c) => c.copyWith(isBlocked: () => isBlocked),
            ),
          ),
        );
      case ChatReactionChanged() || ChatTypingChanged():
        return;
    }
  }

  void _onRead(String id) {
    if (isClosed || _find(id) == null) return;
    emit(
      state.copyWith(
        conversations: _replace(id, (c) => c.copyWith(unreadCount: 0)),
      ),
    );
  }

  // Nối lại WS / poll → gộp trang 1, không cắt các trang đã tải thêm
  void _resync() {
    if (state.status != ConversationListStatus.success || state.loadingMore) {
      return;
    }
    unawaited(_fetchFirst(++_request, merge: true));
  }

  // Trang 1 mới thay phần đầu; giữ hội thoại cũ hơn trang 1 (thuộc trang sau)
  List<Conversation> _mergeFirstPage(List<Conversation> first) {
    if (first.isEmpty) return first;
    final ids = {for (final c in first) c.id};
    final oldest = first
        .map((c) => c.activityAt)
        .fold<DateTime?>(null, (a, b) => a == null || b.isBefore(a) ? b : a);
    final rest = state.conversations.where(
      (c) =>
          !ids.contains(c.id) &&
          oldest != null &&
          c.activityAt.isBefore(oldest),
    );
    return [...first, ...rest];
  }

  Conversation? _find(String id) {
    for (final c in state.conversations) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Conversation> _replace(
    String id,
    Conversation Function(Conversation) update,
  ) => [for (final c in state.conversations) c.id == id ? update(c) : c];

  @override
  Future<void> close() async {
    _pollTimer?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
