import 'dart:async';

import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:study/features/student/data/live/student_live_connector.dart';

/// LiveKit thật cho học sinh: chỉ subscribe (backend không cấp publish).
class LiveKitStudentLiveConnector implements StudentLiveConnector {
  final _controller = StreamController<StudentLiveRoomSnapshot>.broadcast();
  lk.Room? _room;
  lk.EventsListener<lk.RoomEvent>? _listener;
  bool _disposed = false;

  @override
  Stream<StudentLiveRoomSnapshot> get snapshots => _controller.stream;

  @override
  Future<void> connect({required String url, required String token}) async {
    await disconnect();
    if (_disposed) return;
    final room = lk.Room(
      roomOptions: const lk.RoomOptions(adaptiveStream: true, dynacast: true),
    );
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
      ..on<lk.TrackSubscribedEvent>((_) => _onRoomChanged())
      ..on<lk.TrackUnsubscribedEvent>((_) => _onRoomChanged())
      ..on<lk.TrackMutedEvent>((_) => _onRoomChanged())
      ..on<lk.TrackUnmutedEvent>((_) => _onRoomChanged())
      ..on<lk.ParticipantConnectedEvent>((_) => _onRoomChanged())
      ..on<lk.ParticipantDisconnectedEvent>((_) => _onRoomChanged());
    _emit(room, StudentLiveLinkState.connecting);
    try {
      await room.connect(
        url,
        token,
        connectOptions: const lk.ConnectOptions(autoSubscribe: true),
      );
    } catch (_) {
      // Dọn room dở dang rồi báo lỗi cho cubit
      await disconnect();
      rethrow;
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
    var hasAudio = false;
    for (final participant in room.remoteParticipants.values) {
      final name = participant.name.isNotEmpty
          ? participant.name
          : participant.identity;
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
      ),
    );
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
    _room = null;
    _listener = null;
    if (room == null) return;
    room.removeListener(_onRoomChanged);
    try {
      await listener?.dispose();
      try {
        await room.disconnect();
      } finally {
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
  }
}
