import 'package:equatable/equatable.dart';

enum StudentLiveLinkState { connecting, connected, reconnecting, disconnected }

/// Lý do mất kết nối, quyết định UI: rời chủ động / buổi kết thúc / bị mời ra / mạng.
enum StudentLiveDisconnectCause {
  client,
  roomEnded,
  removed,
  duplicateIdentity,
  network,
}

/// Một video track từ xa (camera hoặc chia sẻ màn hình của giáo viên).
class StudentLiveVideo extends Equatable {
  const StudentLiveVideo({
    required this.id,
    required this.participantName,
    required this.isScreenShare,
    required this.track,
  });

  final String id;
  final String participantName;
  final bool isScreenShare;

  /// Track gốc của SDK (opaque để cubit/test không phụ thuộc LiveKit)
  final Object track;

  @override
  List<Object?> get props => [id, participantName, isScreenShare, track];
}

class StudentLiveRoomSnapshot extends Equatable {
  const StudentLiveRoomSnapshot({
    required this.linkState,
    this.cause,
    this.videos = const [],
    this.remoteCount = 0,
    this.hasRemoteAudio = false,
  });

  final StudentLiveLinkState linkState;
  final StudentLiveDisconnectCause? cause;
  final List<StudentLiveVideo> videos;
  final int remoteCount;
  final bool hasRemoteAudio;

  @override
  List<Object?> get props => [
    linkState,
    cause,
    videos,
    remoteCount,
    hasRemoteAudio,
  ];
}

/// Tách kết nối LiveKit sau interface để cubit test được bằng fake.
abstract interface class StudentLiveConnector {
  Stream<StudentLiveRoomSnapshot> get snapshots;

  /// Throw khi không kết nối được; tự dọn room đang dở.
  Future<void> connect({required String url, required String token});

  /// Idempotent — giải phóng room, listener, track.
  Future<void> disconnect();

  Future<void> dispose();
}
