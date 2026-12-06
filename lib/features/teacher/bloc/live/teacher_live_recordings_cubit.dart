import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/live_api.dart';
import 'package:study/features/teacher/repository/teacher_live_repository.dart';

export '../common/teacher_load_state.dart';

/// Dữ liệu màn bản ghi: buổi, bản ghi, thống kê (null khi lỗi/không quyền).
class TeacherLiveRecordingData {
  const TeacherLiveRecordingData(this.session, this.recordings, this.analytics);
  final Map<String, dynamic> session;
  final TeacherLiveRecordings recordings;
  final TeacherLiveAnalytics? analytics;
}

@immutable
class TeacherLiveRecordingsState extends Equatable {
  const TeacherLiveRecordingsState({
    this.load = const TeacherLoadState(),
    this.evaluations,
    this.evaluating = false,
    this.evalFailure,
    this.busyIds = const {},
  });

  final TeacherLoadState<TeacherLiveRecordingData> load;

  /// Đánh giá AI (null = chưa chạy); giữ qua các lần tải lại bản ghi.
  final List<TeacherSessionEvaluation>? evaluations;
  final bool evaluating;
  final Failure? evalFailure;

  /// Bản ghi đang chạy lệnh (nhập kho / xoá) — chặn bấm trùng theo dòng.
  final Set<String> busyIds;

  TeacherLiveRecordingsState copyWith({
    TeacherLoadState<TeacherLiveRecordingData>? load,
    List<TeacherSessionEvaluation>? evaluations,
    bool? evaluating,
    Failure? Function()? evalFailure,
    Set<String>? busyIds,
  }) => TeacherLiveRecordingsState(
    load: load ?? this.load,
    evaluations: evaluations ?? this.evaluations,
    evaluating: evaluating ?? this.evaluating,
    evalFailure: evalFailure == null ? this.evalFailure : evalFailure(),
    busyIds: busyIds ?? this.busyIds,
  );

  @override
  List<Object?> get props => [
    load,
    evaluations,
    evaluating,
    evalFailure,
    busyIds,
  ];
}

/// Bản ghi + thông tin + thống kê một buổi live; đánh giá AI; nhập kho /
/// xoá bản ghi link ngoài.
class TeacherLiveRecordingsCubit extends Cubit<TeacherLiveRecordingsState> {
  TeacherLiveRecordingsCubit({
    required TeacherLiveRepository live,
    required this.sessionId,
    this.session,
  }) : _repo = live,
       super(const TeacherLiveRecordingsState());

  final TeacherLiveRepository _repo;
  final String sessionId;

  /// Dòng buổi có sẵn (tránh gọi lại GET /livestream/:id).
  final Map<String, dynamic>? session;
  int _seq = 0;

  /// Tải (lại), giữ dữ liệu đang hiện.
  Future<void> load() async {
    if (isClosed) return;
    final seq = ++_seq;
    emit(state.copyWith(load: state.load.loading(keepData: true)));
    final detail = session == null
        ? _repo.session(sessionId)
        : Future.value(Result<Map<String, dynamic>, Failure>.success(session!));
    final recordings = _repo.recordings(sessionId);
    final analytics = _repo.analytics(sessionId);
    final s = await detail, r = await recordings, a = await analytics;
    // Bỏ response cũ khi đã có request mới hơn
    if (isClosed || seq != _seq) return;
    final failure = s.errorOrNull ?? r.errorOrNull;
    emit(
      state.copyWith(
        load: state.load.loaded(
          failure != null
              ? Result.failure(failure)
              // Thống kê lỗi/không có quyền không chặn việc xem bản ghi
              : Result.success(
                  TeacherLiveRecordingData(
                    s.valueOrNull!,
                    r.valueOrNull!,
                    a.valueOrNull,
                  ),
                ),
        ),
      ),
    );
  }

  /// Chạy đánh giá AI (đồng bộ); đang chạy thì bỏ qua.
  Future<void> evaluate() async {
    if (isClosed || state.evaluating) return;
    emit(state.copyWith(evaluating: true, evalFailure: () => null));
    final result = await _repo.evaluate(sessionId);
    if (isClosed) return;
    emit(
      result.when(
        success: (rows) => state.copyWith(evaluating: false, evaluations: rows),
        failure: (failure) =>
            state.copyWith(evaluating: false, evalFailure: () => failure),
      ),
    );
  }

  /// Nhập bản ghi link ngoài vào kho; trả import_status. Null = đang bận.
  Future<ApiResult<String>?> importRecording(String recordingId) => _recAction(
    recordingId,
    () => _repo.importRecording(sessionId, recordingId),
  );

  /// Xoá bản ghi link ngoài. Null = đang bận.
  Future<ApiResult<void>?> deleteRecording(String recordingId) => _recAction(
    recordingId,
    () => _repo.deleteRecording(sessionId, recordingId),
  );

  // Chặn bấm trùng theo từng dòng; thành công thì tải lại danh sách
  Future<ApiResult<R>?> _recAction<R>(
    String id,
    Future<ApiResult<R>> Function() action,
  ) async {
    if (isClosed || state.busyIds.contains(id)) return null;
    emit(state.copyWith(busyIds: {...state.busyIds, id}));
    final result = await action();
    if (isClosed) return result;
    emit(state.copyWith(busyIds: {...state.busyIds}..remove(id)));
    if (result.isSuccess) await load();

    return result;
  }
}
