import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';
import 'package:study/features/teacher/repository/teacher_live_repository.dart';

export '../common/teacher_command_cubit.dart';

/// BE trả mã này khi buổi đã kết thúc (vd học viên/đồng dạy kết thúc trước).
const teacherLiveAlreadyEndedCode = 'ERR_LIVE_ALREADY_ENDED';

/// Phần REST của phòng live: thông tin buổi, ghi hình, kết thúc. Không chứa
/// `lk.Room`/listener (màn tự giữ và dọn).
@immutable
class TeacherLiveRoomState extends Equatable {
  const TeacherLiveRoomState({
    this.session = const <String, dynamic>{},
    this.recording = false,
    this.recordingSince,
    this.recordingBusy = false,
    this.ending = false,
    this.terminal = false,
  });

  /// Thông tin buổi (tiêu đề, giờ bắt đầu, host_id); lỗi tải → rỗng.
  final Map<String, dynamic> session;
  final bool recording;
  final DateTime? recordingSince;
  final bool recordingBusy;

  /// Đang gửi lệnh kết thúc của chính mình.
  final bool ending;

  /// Buổi đã kết thúc (tự kết thúc hoặc từ xa): bỏ mọi kết quả REST về muộn.
  final bool terminal;

  TeacherLiveRoomState copyWith({
    Map<String, dynamic>? session,
    bool? recording,
    DateTime? Function()? recordingSince,
    bool? recordingBusy,
    bool? ending,
    bool? terminal,
  }) => TeacherLiveRoomState(
    session: session ?? this.session,
    recording: recording ?? this.recording,
    recordingSince: recordingSince == null
        ? this.recordingSince
        : recordingSince(),
    recordingBusy: recordingBusy ?? this.recordingBusy,
    ending: ending ?? this.ending,
    terminal: terminal ?? this.terminal,
  );

  @override
  List<Object?> get props => [
    session,
    recording,
    recordingSince,
    recordingBusy,
    ending,
    terminal,
  ];
}

/// Vòng đời REST của phòng live (sau khi đã join): tải buổi + bản ghi đang
/// chạy, bật/tắt ghi hình (chặn bấm trùng), kết thúc buổi, rời phòng.
class TeacherLiveRoomCubit extends Cubit<TeacherLiveRoomState> {
  TeacherLiveRoomCubit({
    required TeacherLiveRepository live,
    required this.sessionId,
    DateTime Function()? now,
  }) : _repo = live,
       _now = now ?? DateTime.now,
       super(const TeacherLiveRoomState());

  final TeacherLiveRepository _repo;
  final String sessionId;
  final DateTime Function() _now;
  bool _left = false;

  bool get _stale => isClosed || state.terminal;

  /// Tải thông tin buổi; [moderator] thì xem có bản ghi đang chạy không.
  /// Lỗi không chặn phòng live (tiêu đề rơi về mặc định).
  Future<void> loadSession({required bool moderator}) async {
    final detail = await _repo.session(sessionId);
    final session = detail.valueOrNull;
    if (_stale || session == null) return;
    emit(state.copyWith(session: session));
    if (!moderator) return;
    final active = (await _repo.recordings(sessionId)).valueOrNull?.active;
    if (_stale || active == null) return;
    emit(
      state.copyWith(
        recording: true,
        recordingSince: () => active.startedAt?.toLocal(),
      ),
    );
  }

  /// Bật/tắt ghi hình; null khi đang chạy lệnh khác hoặc buổi đã kết thúc.
  Future<ApiResult<void>?> toggleRecording() async {
    if (_stale || state.recordingBusy) return null;
    final start = !state.recording;
    emit(state.copyWith(recordingBusy: true));
    final result = await _repo.toggleRecording(sessionId, start: start);
    if (isClosed) return result;
    emit(
      result.isSuccess && !state.terminal
          ? state.copyWith(
              recordingBusy: false,
              recording: start,
              recordingSince: () => start ? _now() : null,
            )
          : state.copyWith(recordingBusy: false),
    );

    return result;
  }

  /// Kết thúc buổi (người điều hành). Thành công trả body (có thể kèm
  /// `warning`); buổi đã kết thúc sẵn (hoặc kết thúc từ xa trong lúc chờ)
  /// coi như thành công với body rỗng. Null khi đang kết thúc.
  Future<ApiResult<dynamic>?> end() async {
    if (_stale || state.ending) return null;
    emit(state.copyWith(ending: true));
    final result = await _repo.end(sessionId);
    final failure = result.errorOrNull;
    if (failure == null) return result;
    if ((failure is ServerFailure &&
            failure.code == teacherLiveAlreadyEndedCode) ||
        state.terminal) {
      return const Result<dynamic, Failure>.success(<String, dynamic>{});
    }
    if (!isClosed) emit(state.copyWith(ending: false));

    return result;
  }

  /// Buổi đã kết thúc: từ đây bỏ mọi kết quả REST về muộn.
  void markTerminal() {
    if (!isClosed && !state.terminal) emit(state.copyWith(terminal: true));
  }

  /// POST leave (một lần, bỏ qua lỗi) khi rời màn.
  Future<void> leave() async {
    if (_left) return;
    _left = true;
    await _repo.leave(sessionId);
  }
}

typedef TeacherLiveParticipantsState =
    TeacherCommandState<List<Map<String, dynamic>>>;

/// Người trong phòng (đủ mọi trang) + tắt mic/cam học sinh, mời ra.
class TeacherLiveParticipantsCubit
    extends TeacherCommandCubit<List<Map<String, dynamic>>> {
  TeacherLiveParticipantsCubit({
    required TeacherLiveRepository live,
    required this.sessionId,
  }) : _repo = live,
       super(() => live.participants(sessionId));

  final TeacherLiveRepository _repo;
  final String sessionId;

  /// [action]: mute | mute_camera | kick; thành công thì tải lại.
  Future<ApiResult<void>?> moderate(
    Map<String, dynamic> person,
    String action,
  ) => run(() => _repo.moderate(sessionId, person, action));
}
