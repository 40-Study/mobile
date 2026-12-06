import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/realtime/live_session_events.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';

/// Vòng đời phòng live: check buổi → lấy token → kết nối LiveKit → rời.
class StudentLiveRoomCubit extends Cubit<StudentLiveRoomState> {
  StudentLiveRoomCubit(
    this._repository,
    this._connector, {
    RealtimeClient? realtime,
  }) : super(const StudentLiveRoomState()) {
    _dataSubscription = _connector.dataPackets.listen((packet) {
      _ended(
        liveEndedSessionId(
          topic: packet.topic,
          payload: packet.payload,
          senderIdentity: packet.senderIdentity,
        ),
      );
    });
    _realtimeSubscription = realtime
        ?.on(LiveSessionEvents.socketEnded)
        .listen((event) => _ended(liveEndedSessionIdFromRealtime(event)));
    realtime?.connect();
  }

  final StudentLiveRepository _repository;
  final StudentLiveConnector _connector;
  StreamSubscription<StudentLiveRoomSnapshot>? _subscription;
  late final StreamSubscription<StudentLiveDataPacket> _dataSubscription;
  StreamSubscription<dynamic>? _realtimeSubscription;
  Future<void>? _endCleanup;
  bool _terminal = false;
  bool _closing = false;
  String? _sessionId;

  /// UUID buổi live đang vào (null trước [start]); dùng cho tab Hỏi AI.
  String? get sessionId => _sessionId;
  bool _joined = false;

  // Request token: bỏ kết quả của lần vào phòng cũ về muộn
  int _attempt = 0;

  Future<void> start(String sessionId) async {
    if (isClosed || _closing || _sessionId != null) return;
    _sessionId = sessionId;
    await _enter();
  }

  Future<void> retry() async {
    if (isClosed ||
        _closing ||
        _terminal ||
        _sessionId == null ||
        state.isBusy) {
      return;
    }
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
        canPublishMicrophone: false,
        canPublishCamera: false,
        microphoneOn: false,
        cameraOn: false,
        clearLocalVideo: true,
        publishBusy: false,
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
    emit(
      state.copyWith(
        title: session.title.isEmpty ? null : session.title,
        hostId: session.hostId,
        whiteboardLocked: session.whiteboardLocked,
      ),
    );

    final joinResult = await _repository.join(sessionId);
    if (_isStale(attempt)) {
      // Join về muộn sau khi đóng màn: backend đã tạo participant → leave bù
      if (joinResult.isSuccess) {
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
    // Kết nối mới: áp lại trạng thái loa người dùng đã chọn
    if (state.speakerMuted) await _connector.setSpeakerMuted(true);
    if (_isStale(attempt)) return;
    if (state.status == StudentLiveRoomStatus.connecting) {
      emit(state.copyWith(status: StudentLiveRoomStatus.connected));
    }
  }

  /// Tắt/bật loa cục bộ; giữ khi kết nối lại.
  Future<void> toggleSpeaker() async {
    final muted = !state.speakerMuted;
    emit(state.copyWith(speakerMuted: muted));
    await _connector.setSpeakerMuted(muted);
  }

  void _onSnapshot(StudentLiveRoomSnapshot snapshot) {
    if (isClosed || _closing || _terminal) return;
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
        // Chỉ xét cấp/thu quyền khi còn trong phòng (kick đã có thông báo riêng)
        _notePublishGrant(snapshot);
        emit(
          state.copyWith(
            status: snapshot.linkState == StudentLiveLinkState.connected
                ? StudentLiveRoomStatus.connected
                : StudentLiveRoomStatus.reconnecting,
            videos: snapshot.videos,
            remoteCount: snapshot.remoteCount,
            hasRemoteAudio: snapshot.hasRemoteAudio,
            canPublishMicrophone: snapshot.canPublishMicrophone,
            canPublishCamera: snapshot.canPublishCamera,
            microphoneOn: snapshot.microphoneOn,
            cameraOn: snapshot.cameraOn,
            localVideo: snapshot.localVideo,
            clearLocalVideo: snapshot.localVideo == null,
            // Metadata phòng = settings mới nhất khi GV khoá/mở bảng
            whiteboardLocked: (snapshot.metadata ?? '').isEmpty
                ? null
                : StudentLiveSession.whiteboardLockedOf(snapshot.metadata),
          ),
        );
      case StudentLiveLinkState.disconnected:
        _onDisconnected(snapshot.cause ?? StudentLiveDisconnectCause.network);
    }
  }

  // Thu quyền theo từng nguồn → tắt đúng track đó; toast theo quyền gộp
  void _notePublishGrant(StudentLiveRoomSnapshot snapshot) {
    if (snapshot.microphoneOn && !snapshot.canPublishMicrophone) {
      unawaited(_connector.setMicrophoneEnabled(false).catchError((_) {}));
    }
    if (snapshot.cameraOn && !snapshot.canPublishCamera) {
      unawaited(_connector.setCameraEnabled(false).catchError((_) {}));
    }
    final before = state.canPublishMicrophone || state.canPublishCamera;
    final after = snapshot.canPublishMicrophone || snapshot.canPublishCamera;
    if (before == after) return;
    _notice(
      after
          ? StudentLivePublishNotice.granted
          : StudentLivePublishNotice.revoked,
    );
  }

  void _notice(StudentLivePublishNotice notice) {
    if (isClosed) return;
    emit(
      state.copyWith(
        publishNotice: notice,
        publishNoticeId: state.publishNoticeId + 1,
      ),
    );
  }

  /// Bật/tắt mic khi được cấp quyền (không tự bật khi vừa được cấp).
  Future<void> toggleMicrophone() => _toggle(microphone: true);

  Future<void> toggleCamera() => _toggle(microphone: false);

  Future<void> _toggle({required bool microphone}) async {
    if (!state.inRoom || state.publishBusy) return;
    final allowed = microphone
        ? state.canPublishMicrophone
        : state.canPublishCamera;
    final on = microphone ? state.microphoneOn : state.cameraOn;
    if (!allowed && !on) return;
    final attempt = _attempt;
    emit(state.copyWith(publishBusy: true));
    StudentLivePublishNotice? notice;
    try {
      microphone
          ? await _connector.setMicrophoneEnabled(!on)
          : await _connector.setCameraEnabled(!on);
    } on StudentLivePublishException catch (e) {
      notice = switch (e.error) {
        StudentLivePublishError.permissionDenied =>
          StudentLivePublishNotice.osDenied,
        StudentLivePublishError.notAllowed => StudentLivePublishNotice.revoked,
        StudentLivePublishError.failed => StudentLivePublishNotice.failed,
      };
    } finally {
      // Bật thiết bị về muộn sau kết thúc/đóng màn vẫn phải tắt lại.
      if ((_terminal || _closing || isClosed) && !on && notice == null) {
        await (microphone
                ? _connector.setMicrophoneEnabled(false)
                : _connector.setCameraEnabled(false))
            .catchError((_) {});
      }
      // Chỉ cập nhật khi vẫn ở cùng lần vào phòng
      if (!_isStale(attempt) && state.inRoom) {
        final stillAllowed = microphone
            ? state.canPublishMicrophone
            : state.canPublishCamera;
        // Bị thu quyền trong lúc chờ → không báo đang bật, tắt lại track
        final nowOn = notice == null ? !on && stillAllowed : on;
        if (notice == null && !on && !stillAllowed) {
          unawaited(
            (microphone
                    ? _connector.setMicrophoneEnabled(false)
                    : _connector.setCameraEnabled(false))
                .catchError((_) {}),
          );
        }
        emit(
          microphone
              ? state.copyWith(publishBusy: false, microphoneOn: nowOn)
              : state.copyWith(publishBusy: false, cameraOn: nowOn),
        );
        if (notice != null) _notice(notice);
      }
      // Ngược lại _enter/_fail/mất mạng đã reset publishBusy
    }
  }

  void _onDisconnected(StudentLiveDisconnectCause cause) {
    if (cause == StudentLiveDisconnectCause.roomEnded) {
      _ended(_sessionId);
      return;
    }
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
          canPublishMicrophone: false,
          canPublishCamera: false,
          microphoneOn: false,
          cameraOn: false,
          clearLocalVideo: true,
          publishBusy: false,
        ),
      );
      return;
    }
    _fail(ServerFailure(code: code));
  }

  void _fail(Failure failure) {
    // Kết thúc / bị kick → không còn phát gì lên phòng
    unawaited(_connector.stopLocalTracks());
    emit(
      state.copyWith(
        status: StudentLiveRoomStatus.failure,
        failure: failure,
        videos: const [],
        remoteCount: 0,
        hasRemoteAudio: false,
        canPublishMicrophone: false,
        canPublishCamera: false,
        microphoneOn: false,
        cameraOn: false,
        clearLocalVideo: true,
        publishBusy: false,
      ),
    );
  }

  void _ended(String? sessionId) {
    if (isClosed ||
        _closing ||
        _terminal ||
        sessionId == null ||
        sessionId.toLowerCase() != _sessionId?.toLowerCase()) {
      return;
    }
    _terminal = true;
    _attempt++;
    _fail(const ServerFailure(code: StudentLiveErrorCodes.ended));
    _endCleanup = _disconnectEnded();
    if (_joined) {
      _joined = false;
      unawaited(_repository.leave(_sessionId!));
    }
  }

  Future<void> _disconnectEnded() async {
    try {
      await _connector.disconnect();
    } catch (_) {
      // Trạng thái ended không phụ thuộc việc SDK dọn socket thành công.
    }
  }

  bool _isStale(int attempt) =>
      isClosed || _closing || _terminal || attempt != _attempt;

  @override
  Future<void> close() async {
    _closing = true;
    _attempt++;
    await _dataSubscription.cancel();
    await _realtimeSubscription?.cancel();
    await _endCleanup;
    await _connector.stopLocalTracks();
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
