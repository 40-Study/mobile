import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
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
/// Tin mới / hội thoại mới tới qua kênh cá nhân `user:<id>` (server tự đăng ký)
/// nên không cần đăng ký từng `conversation:<id>`.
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
          switch (e) {
            // Số chưa đọc do server đếm → chỉ cần làm mới (có debounce)
            case ChatConversationActivity() ||
                ChatConversationCreated() ||
                ChatMessageCreated() ||
                ChatMessageDeleted():
              _scheduleRefresh();
            default:
              break;
          }
        }),
      )
      // Nối (lại)/mở app lại → bắt kịp số chưa đọc
      ..add(_realtime.connected.listen((_) => _scheduleRefresh()))
      ..add(_repository.readMarks.listen((_) => _scheduleRefresh()));
    // Poll dự phòng: xoá tin không có event ở kênh cá nhân
    _pollTimer = Timer.periodic(pollInterval, (_) => unawaited(refresh()));
    await refresh();
  }

  Future<void> refresh() async {
    final request = ++_request;
    final result = await _repository.unread();
    if (isClosed || request != _request) return;
    final summary = result.valueOrNull;
    if (summary == null) return;
    emit(
      MessagesUnreadState(
        total: summary.total,
        byConversation: Map.unmodifiable(summary.byConversation),
      ),
    );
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
    return super.close();
  }
}
