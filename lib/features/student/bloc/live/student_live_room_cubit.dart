import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';

/// Vòng đời phòng live: check buổi → lấy token → kết nối LiveKit → rời.
class StudentLiveRoomCubit extends Cubit<StudentLiveRoomState> {
  StudentLiveRoomCubit(this._repository, this._connector)
    : super(const StudentLiveRoomState());

  final StudentLiveRepository _repository;
  final StudentLiveConnector _connector;
  StreamSubscription<StudentLiveRoomSnapshot>? _subscription;
  String? _sessionId;
  bool _joined = false;

  // Request token: bỏ kết quả của lần vào phòng cũ về muộn
  int _attempt = 0;

  Future<void> start(String sessionId) async {
    if (_sessionId != null) return;
    _sessionId = sessionId;
    await _enter();
  }

  Future<void> retry() async {
    if (_sessionId == null || state.isBusy) return;
    if (state.status == StudentLiveRoomStatus.connected ||
        state.status == StudentLiveRoomStatus.reconnecting) {
      return;
    }
    await _enter();
  }

  Future<void> _enter() async {
    final sessionId = _sessionId!;
    final attempt = ++_attempt;
    emit(
      state.copyWith(
        status: StudentLiveRoomStatus.loading,
        clearFailure: true,
        videos: const [],
        remoteCount: 0,
        hasRemoteAudio: false,
      ),
    );
    // Dọn kết nối cũ trước khi lấy token mới
    await _connector.disconnect();
    if (_isStale(attempt)) return;

    final sessionResult = await _repository.getSession(sessionId);
    if (_isStale(attempt)) return;
    final session = sessionResult.valueOrNull;
    if (session == null) {
      return _fail(sessionResult.errorOrNull ?? const UnknownFailure());
    }
    // Buổi đã kết thúc thì không gọi join (backend vẫn cấp token nếu quá giờ)
    if (session.isFinished) {
      return _fail(const ServerFailure(code: StudentLiveErrorCodes.ended));
    }
    emit(state.copyWith(title: session.title.isEmpty ? null : session.title));

    final joinResult = await _repository.join(sessionId);
    if (_isStale(attempt)) {
      // Join về muộn sau khi đóng màn: backend đã tạo participant → leave bù
      if (isClosed && joinResult.isSuccess) {
        unawaited(_repository.leave(sessionId));
      }
      return;
    }
    final join = joinResult.valueOrNull;
    if (join == null) {
      return _fail(joinResult.errorOrNull ?? const UnknownFailure());
    }
    _joined = true;

    emit(state.copyWith(status: StudentLiveRoomStatus.connecting));
    _subscription ??= _connector.snapshots.listen(_onSnapshot);
    try {
      await _connector.connect(url: join.serverUrl, token: join.token);
    } catch (_) {
      if (_isStale(attempt)) return;
      await _connector.disconnect();
      if (_isStale(attempt)) return;
      return _fail(
        const ServerFailure(code: StudentLiveErrorCodes.connectFailed),
      );
    }
    if (_isStale(attempt)) return;
    if (state.status == StudentLiveRoomStatus.connecting) {
      emit(state.copyWith(status: StudentLiveRoomStatus.connected));
    }
  }

  void _onSnapshot(StudentLiveRoomSnapshot snapshot) {
    if (isClosed) return;
    // Snapshot khi đang loading/failure là của kết nối cũ
    if (state.status == StudentLiveRoomStatus.loading ||
        state.status == StudentLiveRoomStatus.failure ||
        state.status == StudentLiveRoomStatus.initial) {
      return;
    }
    switch (snapshot.linkState) {
      case StudentLiveLinkState.connecting:
        return;
      case StudentLiveLinkState.connected:
      case StudentLiveLinkState.reconnecting:
        emit(
          state.copyWith(
            status: snapshot.linkState == StudentLiveLinkState.connected
                ? StudentLiveRoomStatus.connected
                : StudentLiveRoomStatus.reconnecting,
            videos: snapshot.videos,
            remoteCount: snapshot.remoteCount,
            hasRemoteAudio: snapshot.hasRemoteAudio,
          ),
        );
      case StudentLiveLinkState.disconnected:
        _onDisconnected(snapshot.cause ?? StudentLiveDisconnectCause.network);
    }
  }

  void _onDisconnected(StudentLiveDisconnectCause cause) {
    final code = switch (cause) {
      StudentLiveDisconnectCause.client => null,
      StudentLiveDisconnectCause.roomEnded => StudentLiveErrorCodes.ended,
      StudentLiveDisconnectCause.removed => StudentLiveErrorCodes.kicked,
      StudentLiveDisconnectCause.duplicateIdentity =>
        StudentLiveErrorCodes.duplicateIdentity,
      StudentLiveDisconnectCause.network => '',
    };
    if (code == null) return;
    if (code.isEmpty) {
      emit(
        state.copyWith(
          status: StudentLiveRoomStatus.disconnected,
          videos: const [],
          remoteCount: 0,
          hasRemoteAudio: false,
        ),
      );
      return;
    }
    _fail(ServerFailure(code: code));
  }

  void _fail(Failure failure) {
    emit(
      state.copyWith(
        status: StudentLiveRoomStatus.failure,
        failure: failure,
        videos: const [],
        remoteCount: 0,
        hasRemoteAudio: false,
      ),
    );
  }

  bool _isStale(int attempt) => isClosed || attempt != _attempt;

  @override
  Future<void> close() async {
    _attempt++;
    await _subscription?.cancel();
    _subscription = null;
    await _connector.dispose();
    final sessionId = _sessionId;
    if (_joined && sessionId != null) {
      _joined = false;
      // Báo backend rời phòng, best effort
      unawaited(_repository.leave(sessionId));
    }
    return super.close();
  }
}
