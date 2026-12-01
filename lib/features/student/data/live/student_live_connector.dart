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

/// Người trong phòng theo LiveKit: chỉ identity (user id) + tên hiển thị.
class StudentLivePeer extends Equatable {
  const StudentLivePeer({required this.identity, required this.name});

  final String identity;
  final String name;

  @override
  List<Object?> get props => [identity, name];
}

class StudentLiveRoomSnapshot extends Equatable {
  const StudentLiveRoomSnapshot({
    required this.linkState,
    this.cause,
    this.videos = const [],
    this.remoteCount = 0,
    this.hasRemoteAudio = false,
    this.peers = const [],
    this.localIdentity,
    this.localName,
    this.metadata,
    this.canPublishMicrophone = false,
    this.canPublishCamera = false,
    this.microphoneOn = false,
    this.cameraOn = false,
    this.localVideo,
  });

  final StudentLiveLinkState linkState;
  final StudentLiveDisconnectCause? cause;
  final List<StudentLiveVideo> videos;
  final int remoteCount;
  final bool hasRemoteAudio;

  /// Người khác trong phòng (không gồm mình)
  final List<StudentLivePeer> peers;
  final String? localIdentity;
  final String? localName;

  /// Room metadata = JSON settings của buổi (`whiteboard_locked`...)
  final String? metadata;

  /// Quyền phát do server cấp (`CanPublish` + `CanPublishSources`)
  final bool canPublishMicrophone;
  final bool canPublishCamera;

  /// Trạng thái track local (server mute → false)
  final bool microphoneOn;
  final bool cameraOn;

  /// Camera của chính mình để xem trước
  final StudentLiveVideo? localVideo;

  @override
  List<Object?> get props => [
    linkState,
    cause,
    videos,
    remoteCount,
    hasRemoteAudio,
    peers,
    localIdentity,
    localName,
    metadata,
    canPublishMicrophone,
    canPublishCamera,
    microphoneOn,
    cameraOn,
    localVideo,
  ];
}

enum StudentLivePublishError { permissionDenied, notAllowed, failed }

/// TrackSource của LiveKit (proto): CAMERA = 1, MICROPHONE = 2, SCREEN_SHARE = 3.
abstract final class StudentLiveSources {
  static const camera = 1;
  static const microphone = 2;
  static const screenShare = 3;
}

/// Server cấp nguồn [source] khi `canPublish` và danh sách nguồn rỗng (= mọi
/// nguồn) hoặc chứa nguồn đó. Vd học sinh được duyệt chia sẻ màn hình chỉ có
/// `[screen_share, screen_share_audio]` → không được mic/camera.
bool studentLiveAllowsSource({
  required bool canPublish,
  required Iterable<int> sources,
  required int source,
}) => canPublish && (sources.isEmpty || sources.contains(source));

/// Lỗi bật mic/camera: hệ điều hành từ chối / server chưa cấp / lỗi khác.
class StudentLivePublishException implements Exception {
  const StudentLivePublishException(this.error);

  final StudentLivePublishError error;

  @override
  String toString() => 'StudentLivePublishException($error)';
}

/// Gói data LiveKit đã decode UTF-8.
class StudentLiveDataPacket extends Equatable {
  const StudentLiveDataPacket({
    required this.topic,
    required this.payload,
    this.senderIdentity,
  });

  final String? topic;
  final String payload;

  /// null = gửi từ server API (backend), không phải participant
  final String? senderIdentity;

  @override
  List<Object?> get props => [topic, payload, senderIdentity];

  // Không in payload (có thể chứa nội dung chat) ra log
  @override
  String toString() =>
      'StudentLiveDataPacket(topic: $topic, sender: $senderIdentity)';
}

/// Topic data channel dùng trong phòng (khớp backend + web).
abstract final class StudentLiveTopics {
  static const chat = 'lk-chat-message';

  /// Server phát khi ghim / bỏ ghim / xoá tin chat
  static const chatEvent = 'lk-chat-event';
  static const whiteboard = 'whiteboard';
}

/// Tách kết nối LiveKit sau interface để cubit test được bằng fake.
abstract interface class StudentLiveConnector {
  Stream<StudentLiveRoomSnapshot> get snapshots;

  /// Gói data nhận được (mọi topic) — chat, bảng trắng, điều khiển.
  Stream<StudentLiveDataPacket> get dataPackets;

  /// Tắt/bật loa: chỉ tắt phát cục bộ, không ảnh hưởng người khác.
  Future<void> setSpeakerMuted(bool muted);

  /// Throw [StudentLivePublishException] khi không bật được.
  Future<void> setMicrophoneEnabled(bool enabled);

  Future<void> setCameraEnabled(bool enabled);

  /// Tắt mọi track local (rời phòng / bị thu quyền / kết thúc); không throw.
  Future<void> stopLocalTracks();

  /// Throw khi không kết nối được; tự dọn room đang dở.
  Future<void> connect({required String url, required String token});

  /// Idempotent — giải phóng room, listener, track.
  Future<void> disconnect();

  Future<void> dispose();
}
