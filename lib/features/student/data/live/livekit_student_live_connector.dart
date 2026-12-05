import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show PlatformException;
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:study/features/student/data/live/student_live_connector.dart';

/// Phân loại lỗi bật mic/camera: ưu tiên kiểu lỗi (LiveKit/Platform), rồi
/// mới dò chuỗi (Android `NotAllowedError`/`Permission denied`, iOS
/// `... permission is not granted`).
StudentLivePublishError studentLivePublishErrorOf(Object error) {
  final String text;
  if (error is lk.TrackCreateException) {
    text = error.message;
  } else if (error is PlatformException) {
    text = '${error.code} ${error.message ?? ''}';
  } else {
    text = error.toString();
  }
  final lower = text.toLowerCase();
  const markers = ['permission', 'notallowed', 'not allowed', 'denied'];
  return markers.any(lower.contains)
      ? StudentLivePublishError.permissionDenied
      : StudentLivePublishError.failed;
}

/// LiveKit cho học sinh: tự bật cam/mic theo quyền nguồn do backend cấp.
class LiveKitStudentLiveConnector implements StudentLiveConnector {
  LiveKitStudentLiveConnector({lk.Room Function()? roomFactory})
    : _roomFactory = roomFactory ?? _createRoom;

  static lk.Room _createRoom() => lk.Room(
    roomOptions: const lk.RoomOptions(adaptiveStream: true, dynacast: true),
  );

  final lk.Room Function() _roomFactory;
  Future<void>? _pendingConnect;
  final _controller = StreamController<StudentLiveRoomSnapshot>.broadcast();
  final _data = StreamController<StudentLiveDataPacket>.broadcast();
  lk.Room? _room;
  lk.EventsListener<lk.RoomEvent>? _listener;
  bool _disposed = false;
  bool _speakerMuted = false;

  // Bỏ gói quá lớn để tránh decode/parse nặng trên UI isolate
  static const _maxPacketBytes = 512 * 1024;

  @override
  Stream<StudentLiveRoomSnapshot> get snapshots => _controller.stream;

  @override
  Stream<StudentLiveDataPacket> get dataPackets => _data.stream;

  @override
  Future<void> setSpeakerMuted(bool muted) async {
    _speakerMuted = muted;
    await _applySpeaker();
  }

  Future<void> _applySpeaker() async {
    final room = _room;
    if (room == null) return;
    for (final participant in room.remoteParticipants.values) {
      for (final pub in participant.audioTrackPublications) {
        final track = pub.track;
        if (track == null) continue;
        try {
          _speakerMuted ? await track.disable() : await track.enable();
        } catch (_) {
          // Track đã dừng: bỏ qua, track mới sẽ được áp lại khi subscribe
        }
      }
    }
  }

  static const _cameraSource = StudentLiveSources.camera;
  static const _microphoneSource = StudentLiveSources.microphone;

  static bool _allows(lk.ParticipantPermissions perms, int source) =>
      studentLiveAllowsSource(
        canPublish: perms.canPublish,
        sources: perms.canPublishSources.map((s) => s.value),
        source: source,
      );

  @override
  Future<void> setMicrophoneEnabled(bool enabled) =>
      _publish(enabled, _microphoneSource);

  @override
  Future<void> setCameraEnabled(bool enabled) =>
      _publish(enabled, _cameraSource);

  Future<void> _publish(bool enabled, int source) async {
    final local = _room?.localParticipant;
    if (local == null) {
      if (!enabled) return;
      throw const StudentLivePublishException(StudentLivePublishError.failed);
    }
    if (enabled && !_allows(local.permissions, source)) {
      throw const StudentLivePublishException(
        StudentLivePublishError.notAllowed,
      );
    }
    try {
      source == _microphoneSource
          ? await local.setMicrophoneEnabled(enabled)
          : await local.setCameraEnabled(enabled);
    } catch (e) {
      if (!enabled) return;
      throw StudentLivePublishException(studentLivePublishErrorOf(e));
    } finally {
      final room = _room;
      if (room != null) _onRoomChanged();
    }
  }

  @override
  Future<void> stopLocalTracks() async {
    final local = _room?.localParticipant;
    if (local == null) return;
    for (final off in [
      () => local.setMicrophoneEnabled(false),
      () => local.setCameraEnabled(false),
    ]) {
      try {
        await off();
      } catch (_) {
        // Track đã dừng sẵn
      }
    }
  }

  void _onData(lk.Room room, lk.DataReceivedEvent event) {
    if (_data.isClosed || _room != room) return;
    if (event.data.length > _maxPacketBytes) return;
    final String text;
    try {
      text = utf8.decode(event.data);
    } on FormatException {
      return;
    }
    _data.add(
      StudentLiveDataPacket(
        topic: event.topic,
        payload: text,
        senderIdentity: event.participant?.identity,
      ),
    );
  }

  @override
  Future<void> connect({required String url, required String token}) async {
    await disconnect();
    if (_disposed) return;
    final room = _roomFactory();
    _room = room;
    room.addListener(_onRoomChanged);
    _listener = room.createListener()
      ..on<lk.RoomReconnectingEvent>(
        (_) => _emit(room, StudentLiveLinkState.reconnecting),
      )
      ..on<lk.RoomReconnectedEvent>(
        (_) => _emit(room, StudentLiveLinkState.connected),
      )
      ..on<lk.RoomDisconnectedEvent>(
        (event) => _emit(
          room,
          StudentLiveLinkState.disconnected,
          cause: _causeOf(event.reason),
        ),
      )
      ..on<lk.TrackSubscribedEvent>((_) {
        // Track audio mới cũng phải theo trạng thái loa hiện tại
        if (_speakerMuted) unawaited(_applySpeaker());
        _onRoomChanged();
      })
      ..on<lk.DataReceivedEvent>((event) => _onData(room, event))
      ..on<lk.RoomMetadataChangedEvent>((_) => _onRoomChanged())
      // Giáo viên cấp/thu quyền phát, server mute, track local đổi
      ..on<lk.ParticipantPermissionsUpdatedEvent>((_) => _onRoomChanged())
      ..on<lk.LocalTrackPublishedEvent>((_) => _onRoomChanged())
      ..on<lk.LocalTrackUnpublishedEvent>((_) => _onRoomChanged())
      ..on<lk.ParticipantNameUpdatedEvent>((_) => _onRoomChanged())
      ..on<lk.TrackUnsubscribedEvent>((_) => _onRoomChanged())
      ..on<lk.TrackMutedEvent>((_) => _onRoomChanged())
      ..on<lk.TrackUnmutedEvent>((_) => _onRoomChanged())
      ..on<lk.ParticipantConnectedEvent>((_) => _onRoomChanged())
      ..on<lk.ParticipantDisconnectedEvent>((_) => _onRoomChanged());
    _emit(room, StudentLiveLinkState.connecting);
    try {
      final connecting = room.connect(
        url,
        token,
        connectOptions: const lk.ConnectOptions(autoSubscribe: true),
      );
      _pendingConnect = connecting;
      await connecting;
    } catch (_) {
      // Dọn room dở dang rồi báo lỗi cho cubit
      if (_room == room) await disconnect();
      rethrow;
    } finally {
      if (_room == room) _pendingConnect = null;
    }
    if (_room == room) _emit(room, StudentLiveLinkState.connected);
  }

  void _onRoomChanged() {
    final room = _room;
    if (room == null) return;
    final link = switch (room.connectionState) {
      lk.ConnectionState.connected => StudentLiveLinkState.connected,
      lk.ConnectionState.reconnecting => StudentLiveLinkState.reconnecting,
      lk.ConnectionState.connecting => StudentLiveLinkState.connecting,
      // Disconnected được báo qua RoomDisconnectedEvent kèm lý do
      lk.ConnectionState.disconnected => null,
    };
    if (link != null) _emit(room, link);
  }

  void _emit(
    lk.Room room,
    StudentLiveLinkState link, {
    StudentLiveDisconnectCause? cause,
  }) {
    if (_controller.isClosed || _room != room) return;
    final videos = <StudentLiveVideo>[];
    final peers = <StudentLivePeer>[];
    var hasAudio = false;
    for (final participant in room.remoteParticipants.values) {
      final name = participant.name.isNotEmpty
          ? participant.name
          : participant.identity;
      peers.add(StudentLivePeer(identity: participant.identity, name: name));
      for (final pub in participant.videoTrackPublications) {
        final track = pub.track;
        if (track == null || pub.muted) continue;
        videos.add(
          StudentLiveVideo(
            id: pub.sid,
            participantName: name,
            isScreenShare: pub.source == lk.TrackSource.screenShareVideo,
            track: track,
          ),
        );
      }
      hasAudio =
          hasAudio ||
          participant.audioTrackPublications.any(
            (pub) => pub.track != null && !pub.muted,
          );
    }
    final local = room.localParticipant;
    // Màn hình chia sẻ lên trước camera
    videos.sort(
      (a, b) => (b.isScreenShare ? 1 : 0) - (a.isScreenShare ? 1 : 0),
    );
    _controller.add(
      StudentLiveRoomSnapshot(
        linkState: link,
        cause: cause,
        videos: List.unmodifiable(videos),
        remoteCount: room.remoteParticipants.length,
        hasRemoteAudio: hasAudio,
        peers: List.unmodifiable(peers),
        localIdentity: local?.identity,
        localName: local?.name,
        metadata: room.metadata,
        canPublishMicrophone:
            local != null && _allows(local.permissions, _microphoneSource),
        canPublishCamera:
            local != null && _allows(local.permissions, _cameraSource),
        microphoneOn: local?.isMicrophoneEnabled() ?? false,
        cameraOn: local?.isCameraEnabled() ?? false,
        localVideo: _localVideo(local),
      ),
    );
  }

  static StudentLiveVideo? _localVideo(lk.LocalParticipant? local) {
    if (local == null) return null;
    for (final pub in local.videoTrackPublications) {
      final track = pub.track;
      if (track == null || pub.muted) continue;
      if (pub.source != lk.TrackSource.camera) continue;
      return StudentLiveVideo(
        id: pub.sid,
        participantName: local.name,
        isScreenShare: false,
        track: track,
      );
    }
    return null;
  }

  static StudentLiveDisconnectCause _causeOf(lk.DisconnectReason? reason) =>
      switch (reason) {
        lk.DisconnectReason.clientInitiated =>
          StudentLiveDisconnectCause.client,
        lk.DisconnectReason.roomDeleted => StudentLiveDisconnectCause.roomEnded,
        lk.DisconnectReason.participantRemoved =>
          StudentLiveDisconnectCause.removed,
        lk.DisconnectReason.duplicateIdentity =>
          StudentLiveDisconnectCause.duplicateIdentity,
        _ => StudentLiveDisconnectCause.network,
      };

  @override
  Future<void> disconnect() async {
    final room = _room;
    final listener = _listener;
    final connecting = _pendingConnect;
    _room = null;
    _listener = null;
    _pendingConnect = null;
    if (room == null) return;
    room.removeListener(_onRoomChanged);
    // Transport shutdown must not wait for a listener's active callback.
    unawaited(listener?.dispose().catchError((Object _) => false));
    try {
      try {
        await room.disconnect();
      } finally {
        // SDK connect can resume after disconnect. Dispose only after it settles.
        try {
          await connecting;
        } catch (_) {
          // A cancelled connection is expected during teardown.
        }
        if (connecting != null) {
          try {
            await room.disconnect();
          } catch (_) {
            // Still release tracks and transport below.
          }
        }
        // Dispose room giải phóng track/renderer, chống rò rỉ
        await room.dispose();
      }
    } catch (_) {
      // Lỗi khi dọn dẹp không có gì để báo lại cho người dùng
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await disconnect();
    await _controller.close();
    await _data.close();
  }
}
