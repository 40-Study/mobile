import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';

/// Thông báo về quyền phát cho UI hiện SnackBar.
enum StudentLivePublishNotice { granted, revoked, osDenied, failed }

enum StudentLiveRoomStatus {
  initial,
  loading,
  connecting,
  connected,
  reconnecting,
  disconnected,
  failure,
}

@immutable
class StudentLiveRoomState extends Equatable {
  const StudentLiveRoomState({
    this.status = StudentLiveRoomStatus.initial,
    this.title,
    this.failure,
    this.videos = const [],
    this.remoteCount = 0,
    this.hasRemoteAudio = false,
    this.hostId,
    this.whiteboardLocked = false,
    this.speakerMuted = false,
    this.canPublishMicrophone = false,
    this.canPublishCamera = false,
    this.microphoneOn = false,
    this.cameraOn = false,
    this.localVideo,
    this.publishBusy = false,
    this.publishNotice,
    this.publishNoticeId = 0,
  });

  final StudentLiveRoomStatus status;
  final String? title;
  final Failure? failure;
  final List<StudentLiveVideo> videos;
  final int remoteCount;
  final bool hasRemoteAudio;

  /// Giáo viên chủ buổi (để lọc sự kiện bảng trắng + gắn nhãn)
  final String? hostId;
  final bool whiteboardLocked;

  /// Loa đang tắt cục bộ
  final bool speakerMuted;

  /// Giáo viên cấp quyền phát nguồn tương ứng
  final bool canPublishMicrophone;
  final bool canPublishCamera;
  final bool microphoneOn;
  final bool cameraOn;

  /// Camera của mình (xem trước)
  final StudentLiveVideo? localVideo;

  /// Đang bật/tắt thiết bị
  final bool publishBusy;
  final StudentLivePublishNotice? publishNotice;

  /// Tăng mỗi thông báo để UI báo lại kể cả trùng loại
  final int publishNoticeId;

  bool get inRoom =>
      status == StudentLiveRoomStatus.connected ||
      status == StudentLiveRoomStatus.reconnecting;

  bool get isBusy =>
      status == StudentLiveRoomStatus.loading ||
      status == StudentLiveRoomStatus.connecting;

  StudentLiveRoomState copyWith({
    StudentLiveRoomStatus? status,
    String? title,
    Failure? failure,
    bool clearFailure = false,
    List<StudentLiveVideo>? videos,
    int? remoteCount,
    bool? hasRemoteAudio,
    String? hostId,
    bool? whiteboardLocked,
    bool? speakerMuted,
    bool? canPublishMicrophone,
    bool? canPublishCamera,
    bool? microphoneOn,
    bool? cameraOn,
    StudentLiveVideo? localVideo,
    bool clearLocalVideo = false,
    bool? publishBusy,
    StudentLivePublishNotice? publishNotice,
    int? publishNoticeId,
  }) {
    return StudentLiveRoomState(
      status: status ?? this.status,
      title: title ?? this.title,
      failure: clearFailure ? null : (failure ?? this.failure),
      videos: videos != null ? List.unmodifiable(videos) : this.videos,
      remoteCount: remoteCount ?? this.remoteCount,
      hasRemoteAudio: hasRemoteAudio ?? this.hasRemoteAudio,
      hostId: hostId ?? this.hostId,
      whiteboardLocked: whiteboardLocked ?? this.whiteboardLocked,
      speakerMuted: speakerMuted ?? this.speakerMuted,
      canPublishMicrophone: canPublishMicrophone ?? this.canPublishMicrophone,
      canPublishCamera: canPublishCamera ?? this.canPublishCamera,
      microphoneOn: microphoneOn ?? this.microphoneOn,
      cameraOn: cameraOn ?? this.cameraOn,
      localVideo: clearLocalVideo ? null : (localVideo ?? this.localVideo),
      publishBusy: publishBusy ?? this.publishBusy,
      publishNotice: publishNotice ?? this.publishNotice,
      publishNoticeId: publishNoticeId ?? this.publishNoticeId,
    );
  }

  @override
  List<Object?> get props => [
    status,
    title,
    failure,
    videos,
    remoteCount,
    hasRemoteAudio,
    hostId,
    whiteboardLocked,
    speakerMuted,
    canPublishMicrophone,
    canPublishCamera,
    microphoneOn,
    cameraOn,
    localVideo,
    publishBusy,
    publishNotice,
    publishNoticeId,
  ];
}
