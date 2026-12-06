import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/teacher_start_now_api.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';

/// Loại lỗi Dạy ngay (chọn tiêu đề/ câu hiện trong sheet).
enum TeacherStartNowError { overlap, roomNotOpen, gone, other }

@immutable
class TeacherStartNowState extends Equatable {
  const TeacherStartNowState({
    this.busy = false,
    this.retrySessionId,
    this.error,
    this.failure,
    this.result,
  });

  final bool busy;

  /// Buổi BE giữ lại khi phòng chưa mở (thử lại gửi kèm id này).
  final String? retrySessionId;
  final TeacherStartNowError? error;

  /// Failure gốc của [error] (câu server cho trùng lịch / lỗi khác).
  final Failure? failure;

  /// Buổi đã mở → sheet đóng và trả về.
  final TeacherStartNowResult? result;

  bool get retry => error == TeacherStartNowError.roomNotOpen;

  /// Còn trùng lịch / buổi đã mất / phòng lỗi không có id → chưa cho bấm lại.
  bool get blocked =>
      error == TeacherStartNowError.overlap ||
      error == TeacherStartNowError.gone ||
      (retry && retrySessionId == null);

  @override
  List<Object?> get props => [busy, retrySessionId, error, failure, result];
}

/// Sheet "Dạy ngay": POST start-now, phân loại lỗi, giữ id buổi để thử lại.
class TeacherStartNowCubit extends Cubit<TeacherStartNowState> {
  TeacherStartNowCubit({
    required TeacherClassRepository classes,
    required this.classId,
  }) : _classes = classes,
       super(const TeacherStartNowState());

  final TeacherClassRepository _classes;
  final String classId;

  /// Đổi thời lượng là cách gỡ trùng lịch → bỏ lỗi trùng lịch cũ.
  void durationChanged() {
    if (isClosed || state.error != TeacherStartNowError.overlap) return;
    emit(TeacherStartNowState(retrySessionId: state.retrySessionId));
  }

  Future<void> submit({required int minutes, required String topic}) async {
    if (isClosed || state.busy) return;
    emit(
      TeacherStartNowState(
        busy: true,
        retrySessionId: state.retrySessionId,
        error: state.error,
        failure: state.failure,
      ),
    );
    final attempt = await _classes.startNow(
      classId,
      durationMinutes: minutes,
      topic: topic,
      sessionId: state.retrySessionId,
    );
    if (isClosed) return;
    final retry = attempt.retrySessionId ?? state.retrySessionId;
    attempt.result.when(
      success: (result) =>
          emit(TeacherStartNowState(retrySessionId: retry, result: result)),
      failure: (failure) => emit(
        TeacherStartNowState(
          retrySessionId: retry,
          error: switch (failure.code) {
            'ERR_START_NOW_CLASS_OVERLAP' ||
            'ERR_START_NOW_TEACHER_OVERLAP' => TeacherStartNowError.overlap,
            'ERR_ROOM_NOT_OPEN' => TeacherStartNowError.roomNotOpen,
            'ERR_START_NOW_SESSION_GONE' => TeacherStartNowError.gone,
            _ => TeacherStartNowError.other,
          },
          failure: failure,
        ),
      ),
    );
  }
}
