import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/video_upload_rules.dart';
import 'package:study/features/teacher/repository/teacher_video_upload_repository.dart';

@immutable
class VideoUploadState extends Equatable {
  const VideoUploadState({
    this.session,
    this.result,
    this.busy = false,
    this.progress = 0,
    this.failure,
    this.resumeId,
  });

  /// Phiên upload hiện tại (init/resume) — để tiếp hoặc huỷ.
  final Map<String, dynamic>? session;

  /// Video đã tải xong (status uploaded/processing/ready/failed).
  final Map<String, dynamic>? result;
  final bool busy;

  /// 0..1.
  final double progress;
  final Failure? failure;

  /// Phiên dở được chọn từ danh sách để tải tiếp.
  final String? resumeId;

  /// Id dùng để tiếp phiên: phiên chọn từ danh sách, hoặc phiên đang có.
  String? get effectiveResumeId => resumeId ?? teacherVideoUploadId(session);

  VideoUploadState copyWith({
    Map<String, dynamic>? Function()? session,
    Map<String, dynamic>? Function()? result,
    bool? busy,
    double? progress,
    Failure? Function()? failure,
    String? Function()? resumeId,
  }) => VideoUploadState(
    session: session == null ? this.session : session(),
    result: result == null ? this.result : result(),
    busy: busy ?? this.busy,
    progress: progress ?? this.progress,
    failure: failure == null ? this.failure : failure(),
    resumeId: resumeId == null ? this.resumeId : resumeId(),
  );

  @override
  List<Object?> get props => [
    session,
    result,
    busy,
    progress,
    failure,
    resumeId,
  ];
}

/// Upload video bài học nhiều phần: tiến độ, tạm dừng (huỷ thật request
/// đang chạy qua CancelToken), tiếp phiên dở, huỷ phiên, kiểm trạng thái xử
/// lý, xử lý lại. Đóng cubit khi đang tải thì dừng request còn chạy.
class VideoUploadCubit extends Cubit<VideoUploadState> {
  VideoUploadCubit({required TeacherVideoUploadRepository uploads})
    : _repo = uploads,
      super(const VideoUploadState());

  final TeacherVideoUploadRepository _repo;
  CancelToken? _cancel;

  Future<void> upload({
    required File file,
    required String fileName,
    required String resourceId,
  }) async {
    if (isClosed || state.busy) return;
    final cancel = _cancel = CancelToken();
    final resumeId = state.effectiveResumeId;
    emit(state.copyWith(busy: true, failure: () => null, result: () => null));
    final result = await _repo.upload(
      file: file,
      fileName: fileName,
      resourceId: resourceId,
      resumeId: resumeId,
      cancelToken: cancel,
      onSession: (session) {
        if (!isClosed) emit(state.copyWith(session: () => session));
      },
      onProgress: (progress) {
        if (!isClosed) emit(state.copyWith(progress: progress));
      },
    );
    if (identical(_cancel, cancel)) _cancel = null;
    if (isClosed) return;
    emit(
      result.when(
        success: (done) => state.copyWith(busy: false, result: () => done),
        failure: (failure) =>
            state.copyWith(busy: false, failure: () => failure),
      ),
    );
  }

  /// Tạm dừng: huỷ request đang chạy (phiên giữ lại để tải tiếp).
  void pause() => _cancel?.cancel('paused');

  /// Huỷ phiên dở trên BE. Đang tải thì chỉ tạm dừng (trả null).
  Future<Failure?> abort() async {
    pause();
    if (isClosed || state.busy) return null;
    final id = teacherVideoUploadId(state.session);
    if (id == null) return null;
    final result = await _repo.abort(id);
    if (isClosed || result.isFailure) return result.errorOrNull;
    emit(
      state.copyWith(
        session: () => null,
        result: () => null,
        progress: 0,
        resumeId: () => null,
      ),
    );

    return null;
  }

  /// Chọn một dòng trong danh sách phiên dở: đã tải xong → hiện kết quả;
  /// còn dở → nhớ id để tải tiếp (màn chọn lại file).
  void selectIncomplete(Map<String, dynamic> upload) {
    if (isClosed || state.busy) return;
    const finished = ['uploaded', 'processing', 'ready', 'failed'];
    emit(
      finished.contains(upload['status'])
          ? state.copyWith(result: () => upload, resumeId: () => null)
          : state.copyWith(
              result: () => null,
              resumeId: () => teacherVideoUploadId(upload),
            ),
    );
  }

  /// Bắt đầu lại với file mới (sau khi đã có kết quả).
  void reset() {
    if (isClosed || state.busy) return;
    emit(
      state.copyWith(
        result: () => null,
        session: () => null,
        resumeId: () => null,
      ),
    );
  }

  /// Hỏi lại trạng thái xử lý của video vừa tải; lỗi trả về để báo.
  Future<Failure?> checkStatus() async {
    final id = teacherVideoUploadId(state.result);
    final result = await _repo.status('$id');
    if (isClosed) return result.errorOrNull;
    final status = result.valueOrNull;
    final current = state.result;
    if (status != null && current != null) {
      emit(state.copyWith(result: () => {...current, ...status}));
    }

    return result.errorOrNull;
  }

  /// Xử lý lại video lỗi; thành công thì chuyển sang "đang xử lý".
  Future<Failure?> reprocess() async {
    final id = teacherVideoUploadId(state.result);
    final result = await _repo.reprocess('$id');
    if (isClosed) return result.errorOrNull;
    final current = state.result;
    if (result.isSuccess && current != null) {
      emit(state.copyWith(result: () => {...current, 'status': 'processing'}));
    }

    return result.errorOrNull;
  }

  @override
  Future<void> close() {
    pause();
    _cancel = null;

    return super.close();
  }
}
