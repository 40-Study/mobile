import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';

enum StudentLiveRecordingsStatus { initial, loading, success, failure }

@immutable
class StudentLiveRecordingsState extends Equatable {
  const StudentLiveRecordingsState({
    this.status = StudentLiveRecordingsStatus.initial,
    this.recordings = const [],
    this.failure,
  });

  final StudentLiveRecordingsStatus status;

  /// Mới nhất trước (theo backend)
  final List<StudentLiveRecording> recordings;
  final Failure? failure;

  StudentLiveRecording? byId(String id) {
    for (final r in recordings) {
      if (r.id == id) return r;
    }
    return null;
  }

  StudentLiveRecordingsState copyWith({
    StudentLiveRecordingsStatus? status,
    List<StudentLiveRecording>? recordings,
    Failure? failure,
  }) => StudentLiveRecordingsState(
    status: status ?? this.status,
    recordings: recordings != null
        ? List.unmodifiable(recordings)
        : this.recordings,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, recordings, failure];

  // Recording.toString đã che URL ký
  @override
  String toString() =>
      'StudentLiveRecordingsState(${status.name}, ${recordings.length})';
}

/// Xem lại buổi đã kết thúc: danh sách bản ghi + lấy lại link khi hết hạn.
class StudentLiveRecordingsCubit extends Cubit<StudentLiveRecordingsState> {
  StudentLiveRecordingsCubit(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const StudentLiveRecordingsState());

  final StudentLiveRepository _repository;
  final DateTime Function() _clock;
  String? _sessionId;
  int _token = 0;

  /// Link presigned sống 1 giờ; trong khoảng này mỗi bản ghi chỉ làm mới một
  /// lần → file hỏng không gây vòng lặp lỗi → làm mới → lỗi
  static const refreshCooldown = Duration(minutes: 10);
  final _lastRefresh = <String, DateTime>{};

  Future<void> load(String sessionId) async {
    _sessionId = sessionId;
    if (state.status == StudentLiveRecordingsStatus.loading) return;
    final token = ++_token;
    emit(state.copyWith(status: StudentLiveRecordingsStatus.loading));
    final result = await _repository.getRecordings(sessionId);
    if (isClosed || token != _token) return;
    result.when(
      success: (items) => emit(
        state.copyWith(
          status: StudentLiveRecordingsStatus.success,
          recordings: items,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: StudentLiveRecordingsStatus.failure,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> retry() async {
    final sessionId = _sessionId;
    if (sessionId != null) await load(sessionId);
  }

  /// Phát lỗi (link presigned hết hạn) → lấy danh sách mới (theo cooldown).
  Future<void> refreshPlayback(String recordingId) async {
    final sessionId = _sessionId;
    if (sessionId == null || state.byId(recordingId)?.playbackUrl == null) {
      return;
    }
    final now = _clock();
    final last = _lastRefresh[recordingId];
    if (last != null && now.difference(last) < refreshCooldown) return;
    _lastRefresh[recordingId] = now;
    final token = ++_token;
    final result = await _repository.getRecordings(sessionId);
    if (isClosed || token != _token) return;
    // Lỗi khi làm mới: giữ danh sách cũ, player hiện lỗi + nút thử lại
    final items = result.valueOrNull;
    if (items == null) return;
    emit(
      state.copyWith(
        status: StudentLiveRecordingsStatus.success,
        recordings: items,
      ),
    );
  }
}
