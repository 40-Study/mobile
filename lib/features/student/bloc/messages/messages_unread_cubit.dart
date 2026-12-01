import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_realtime.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';

@immutable
class MessagesUnreadState extends Equatable {
  const MessagesUnreadState({this.total = 0, this.byConversation = const {}});

  final int total;
  final Map<String, int> byConversation;

  @override
  List<Object?> get props => [total, Map.of(byConversation)];
}

/// Badge tin chưa đọc (M4): `/messages/unread` + realtime.
/// Theo dõi kênh các hội thoại gần đây để biết tin mới ngay cả khi không mở màn tin nhắn.
class MessagesUnreadCubit extends Cubit<MessagesUnreadState> {
  MessagesUnreadCubit(
    this._repository,
    this._realtime, {
    this.debounce = const Duration(milliseconds: 400),
    this.pollInterval = const Duration(seconds: 60),
  }) : super(const MessagesUnreadState());

  final MessagesRepository _repository;
  final MessagesRealtime _realtime;
  final Duration debounce;
  final Duration pollInterval;

  final _watched = <String>{};
  final _subs = <StreamSubscription<Object?>>[];
  Timer? _debounceTimer;
  Timer? _pollTimer;
  int _request = 0;
  bool _started = false;

  /// Gọi 1 lần khi gắn vào header.
  Future<void> start() async {
    if (_started || isClosed) return;
    _started = true;
    _realtime.ensureConnected();
    _subs
      ..add(
        _realtime.events.listen((e) {
          if (e is ChatMessageCreated || e is ChatMessageDeleted) {
            _scheduleRefresh();
          }
        }),
      )
      // Nối (lại)/mở app lại → bắt kịp hội thoại mới + số chưa đọc
      ..add(
        _realtime.connected.listen((_) {
          _scheduleRefresh();
          unawaited(_watchRecent());
        }),
      )
      ..add(_repository.readMarks.listen((_) => _scheduleRefresh()))
      ..add(_realtime.deniedConversations.listen(_watched.remove));
    // Poll định kỳ kể cả khi WS đang nối: hội thoại mới chưa watch không có sự kiện
    _pollTimer = Timer.periodic(pollInterval, (_) => unawaited(refresh()));
    await Future.wait([refresh(), _watchRecent()]);
  }

  Future<void> refresh() async {
    final request = ++_request;
    final result = await _repository.unread();
    if (isClosed || request != _request) return;
    final summary = result.valueOrNull;
    if (summary == null) return;
    // Có hội thoại chưa đọc mà chưa watch (mới tạo / ngoài trang 1) → watch luôn
    for (final id in summary.byConversation.keys) {
      if (_watched.add(id)) _realtime.watch(id);
    }
    emit(
      MessagesUnreadState(
        total: summary.total,
        byConversation: Map.unmodifiable(summary.byConversation),
      ),
    );
  }

  Future<void> _watchRecent() async {
    final result = await _repository.listConversations();
    if (isClosed) return;
    for (final c in result.valueOrNull?.items ?? const <Conversation>[]) {
      if (_watched.add(c.id)) _realtime.watch(c.id);
    }
  }

  void _scheduleRefresh() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => unawaited(refresh()));
  }

  @override
  Future<void> close() async {
    _debounceTimer?.cancel();
    _pollTimer?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
    for (final id in _watched) {
      _realtime.unwatch(id);
    }
    _watched.clear();
    return super.close();
  }
}
