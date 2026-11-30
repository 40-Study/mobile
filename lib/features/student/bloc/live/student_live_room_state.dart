import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';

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
  });

  final StudentLiveRoomStatus status;
  final String? title;
  final Failure? failure;
  final List<StudentLiveVideo> videos;
  final int remoteCount;
  final bool hasRemoteAudio;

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
  }) {
    return StudentLiveRoomState(
      status: status ?? this.status,
      title: title ?? this.title,
      failure: clearFailure ? null : (failure ?? this.failure),
      videos: videos != null ? List.unmodifiable(videos) : this.videos,
      remoteCount: remoteCount ?? this.remoteCount,
      hasRemoteAudio: hasRemoteAudio ?? this.hasRemoteAudio,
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
  ];
}
