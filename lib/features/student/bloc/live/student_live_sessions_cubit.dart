import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/realtime/live_session_events.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';

enum StudentLiveSessionsStatus { initial, loading, success, failure }

@immutable
class StudentLiveSessionsState extends Equatable {
  const StudentLiveSessionsState({
    this.status = StudentLiveSessionsStatus.initial,
    this.sessions = const [],
    this.failure,
  });

  final StudentLiveSessionsStatus status;
  final List<StudentLiveSession> sessions;
  final Failure? failure;

  @override
  List<Object?> get props => [status, sessions, failure];
}

/// Danh sách buổi live đang diễn ra (lịch học → nút "Vào lớp trực tiếp").
class StudentLiveSessionsCubit extends Cubit<StudentLiveSessionsState> {
  StudentLiveSessionsCubit(this._repository, {RealtimeClient? realtime})
    : super(const StudentLiveSessionsState()) {
    _endedSubscription = realtime?.on(LiveSessionEvents.socketEnded).listen((
      event,
    ) {
      final id = liveEndedSessionIdFromRealtime(event);
      if (id == null || isClosed || _closing) return;
      emit(
        StudentLiveSessionsState(
          status: _hasLoaded ? StudentLiveSessionsStatus.success : state.status,
          sessions: List.unmodifiable(
            state.sessions.where((s) => s.id.toLowerCase() != id),
          ),
          failure: state.failure,
        ),
      );
      if (_hasLoaded) _refreshSoon();
    });
    _connectedSubscription = realtime?.connected.listen((_) {
      if (_hasLoaded && !isClosed && !_closing) _refreshSoon();
    });
    realtime?.connect();
  }

  final StudentLiveRepository _repository;
  StreamSubscription<dynamic>? _endedSubscription;
  StreamSubscription<void>? _connectedSubscription;
  Timer? _refreshTimer;
  bool _hasLoaded = false;
  bool _closing = false;

  // Giới hạn an toàn khi duyệt hết các trang
  static const maxPages = 5;
  int _request = 0;

  Future<void> load() async {
    if (isClosed || _closing) return;
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _hasLoaded = true;
    final request = ++_request;
    emit(
      StudentLiveSessionsState(
        status: StudentLiveSessionsStatus.loading,
        sessions: state.sessions,
      ),
    );
    final sessions = <StudentLiveSession>[];
    for (var page = 1; page <= maxPages; page++) {
      final result = await _repository.getLiveSessions(page: page);
      if (isClosed || _closing || request != _request) return;
      final value = result.valueOrNull;
      if (value == null) {
        emit(
          StudentLiveSessionsState(
            status: StudentLiveSessionsStatus.failure,
            sessions: state.sessions,
            failure: result.errorOrNull ?? const UnknownFailure(),
          ),
        );
        return;
      }
      for (final s in value.items) {
        if (!sessions.any((e) => e.id == s.id)) sessions.add(s);
      }
      if (!value.hasMore) break;
    }
    emit(
      StudentLiveSessionsState(
        status: StudentLiveSessionsStatus.success,
        sessions: List.unmodifiable(sessions),
      ),
    );
  }

  void _refreshSoon() {
    // Bỏ response trước sự kiện; REST mới vẫn được trả buổi đã mở lại hợp lệ.
    _request++;
    _refreshTimer ??= Timer(Duration.zero, () {
      _refreshTimer = null;
      if (!isClosed && !_closing) unawaited(load());
    });
  }

  @override
  Future<void> close() async {
    _closing = true;
    _request++;
    _refreshTimer?.cancel();
    await _endedSubscription?.cancel();
    await _connectedSubscription?.cancel();
    return super.close();
  }
}
